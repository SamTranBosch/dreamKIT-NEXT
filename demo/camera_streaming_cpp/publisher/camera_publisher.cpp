#include <iostream>
#include <chrono>
#include <thread>
#include <opencv2/opencv.hpp>
#include <dds/dds.hpp>
#include "CameraImage.hpp"

using namespace org::eclipse::cyclonedds;

int main(int argc, char* argv[]) {
    int camera_id = 0;
    int duration = 0;  // 0 means run indefinitely
    std::string video_file = "";

    // Parse command line arguments
    for (int i = 1; i < argc; i++) {
        if (std::string(argv[i]) == "--camera" && i + 1 < argc) {
            camera_id = std::stoi(argv[++i]);
        } else if (std::string(argv[i]) == "--duration" && i + 1 < argc) {
            duration = std::stoi(argv[++i]);
        } else if (std::string(argv[i]) == "--file" && i + 1 < argc) {
            video_file = argv[++i];
        }
    }

    // Initialize camera or video file
    cv::VideoCapture cap;
    if (!video_file.empty()) {
        cap.open(video_file);
        if (!cap.isOpened()) {
            std::cerr << "Error: Could not open video file " << video_file << std::endl;
            return 1;
        }
        std::cout << "Opened video file: " << video_file << std::endl;
    } else {
        cap.open(camera_id);
        if (!cap.isOpened()) {
            std::cerr << "Error: Could not open camera " << camera_id << std::endl;
            return 1;
        }
    }

    // Set camera resolution
    cap.set(cv::CAP_PROP_FRAME_WIDTH, 640);
    cap.set(cv::CAP_PROP_FRAME_HEIGHT, 480);

    std::cout << "Camera opened successfully. Resolution: "
              << cap.get(cv::CAP_PROP_FRAME_WIDTH) << "x"
              << cap.get(cv::CAP_PROP_FRAME_HEIGHT) << std::endl;

    try {
        // Create DDS domain participant
        dds::domain::DomainParticipant participant(0);

        // Create topic
        dds::topic::Topic<CameraStreaming::CameraImage> topic(participant, "CameraImageTopic");

        // Create publisher and data writer
        dds::pub::Publisher publisher(participant);
        dds::pub::DataWriter<CameraStreaming::CameraImage> writer(publisher, topic);

        std::cout << "DDS Publisher initialized. Publishing on topic: CameraImageTopic" << std::endl;

        auto start_time = std::chrono::steady_clock::now();
        int frame_count = 0;

        while (true) {
            // Check duration
            if (duration > 0) {
                auto elapsed = std::chrono::duration_cast<std::chrono::seconds>(
                    std::chrono::steady_clock::now() - start_time).count();
                if (elapsed >= duration) {
                    std::cout << "Duration reached. Stopping publisher." << std::endl;
                    break;
                }
            }

            // Capture frame
            cv::Mat frame;
            if (!cap.read(frame)) {
                std::cerr << "Error: Could not read frame" << std::endl;
                break;
            }

            // Prepare DDS message
            CameraStreaming::CameraImage msg;
            msg.timestamp(std::chrono::duration_cast<std::chrono::milliseconds>(
                std::chrono::system_clock::now().time_since_epoch()).count());
            msg.width(frame.cols);
            msg.height(frame.rows);
            msg.channels(frame.channels());

            // Copy image data
            std::vector<uint8_t> data(frame.data, frame.data + frame.total() * frame.elemSize());
            msg.data(data);

            // Publish
            writer.write(msg);

            frame_count++;
            if (frame_count % 30 == 0) {
                std::cout << "Published " << frame_count << " frames" << std::endl;
            }

            // Control frame rate (~30 FPS)
            std::this_thread::sleep_for(std::chrono::milliseconds(33));
        }

        std::cout << "Total frames published: " << frame_count << std::endl;

    } catch (const dds::core::Exception& e) {
        std::cerr << "DDS Exception: " << e.what() << std::endl;
        return 1;
    }

    cap.release();
    return 0;
}
