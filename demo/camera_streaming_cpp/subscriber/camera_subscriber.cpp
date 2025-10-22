#include <QApplication>
#include <QMainWindow>
#include <QLabel>
#include <QTimer>
#include <QImage>
#include <QPixmap>
#include <QVBoxLayout>
#include <QWidget>
#include <iostream>
#include <chrono>
#include <opencv2/opencv.hpp>
#include <dds/dds.hpp>
#include "CameraImage.hpp"

using namespace org::eclipse::cyclonedds;

class CameraSubscriberWindow : public QMainWindow {
    Q_OBJECT

public:
    CameraSubscriberWindow(int duration, bool no_display, QWidget *parent = nullptr)
        : QMainWindow(parent), duration_(duration), no_display_(no_display), frame_count_(0) {

        setWindowTitle("Camera Subscriber - DDS");
        resize(800, 600);

        // Setup UI
        if (!no_display_) {
            centralWidget_ = new QWidget(this);
            setCentralWidget(centralWidget_);

            QVBoxLayout *layout = new QVBoxLayout(centralWidget_);

            imageLabel_ = new QLabel(this);
            imageLabel_->setAlignment(Qt::AlignCenter);
            imageLabel_->setText("Waiting for frames...");
            layout->addWidget(imageLabel_);

            infoLabel_ = new QLabel(this);
            infoLabel_->setAlignment(Qt::AlignCenter);
            layout->addWidget(infoLabel_);
        }

        // Initialize DDS
        try {
            participant_ = new dds::domain::DomainParticipant(0);
            topic_ = new dds::topic::Topic<CameraStreaming::CameraImage>(*participant_, "CameraImageTopic");
            subscriber_ = new dds::sub::Subscriber(*participant_);
            reader_ = new dds::sub::DataReader<CameraStreaming::CameraImage>(*subscriber_, *topic_);

            std::cout << "DDS Subscriber initialized. Subscribed to topic: CameraImageTopic" << std::endl;
        } catch (const dds::core::Exception& e) {
            std::cerr << "DDS Exception: " << e.what() << std::endl;
            QTimer::singleShot(0, qApp, &QApplication::quit);
            return;
        }

        // Setup timer for reading data
        readTimer_ = new QTimer(this);
        connect(readTimer_, &QTimer::timeout, this, &CameraSubscriberWindow::readData);
        readTimer_->start(30);  // Check for new data every 30ms

        // Setup duration timer
        if (duration_ > 0) {
            durationTimer_ = new QTimer(this);
            connect(durationTimer_, &QTimer::timeout, this, &CameraSubscriberWindow::onDurationTimeout);
            durationTimer_->start(duration_ * 1000);
        }

        start_time_ = std::chrono::steady_clock::now();
    }

    ~CameraSubscriberWindow() {
        delete reader_;
        delete subscriber_;
        delete topic_;
        delete participant_;
    }

private slots:
    void readData() {
        try {
            dds::sub::LoanedSamples<CameraStreaming::CameraImage> samples = reader_->take();

            for (const auto& sample : samples) {
                if (sample.info().valid()) {
                    const CameraStreaming::CameraImage& msg = sample.data();

                    // Convert DDS data to OpenCV Mat
                    std::vector<uint8_t> data = msg.data();
                    cv::Mat frame(msg.height(), msg.width(),
                                  msg.channels() == 3 ? CV_8UC3 : CV_8UC1,
                                  data.data());

                    frame_count_++;

                    if (!no_display_) {
                        // Convert BGR to RGB for Qt display
                        cv::Mat rgb_frame;
                        if (frame.channels() == 3) {
                            cv::cvtColor(frame, rgb_frame, cv::COLOR_BGR2RGB);
                        } else {
                            rgb_frame = frame;
                        }

                        // Convert to QImage and display
                        QImage qimg(rgb_frame.data, rgb_frame.cols, rgb_frame.rows,
                                    rgb_frame.step,
                                    frame.channels() == 3 ? QImage::Format_RGB888 : QImage::Format_Grayscale8);

                        imageLabel_->setPixmap(QPixmap::fromImage(qimg).scaled(
                            imageLabel_->size(), Qt::KeepAspectRatio, Qt::SmoothTransformation));

                        // Update info
                        auto now = std::chrono::steady_clock::now();
                        auto elapsed = std::chrono::duration_cast<std::chrono::seconds>(now - start_time_).count();
                        double fps = elapsed > 0 ? frame_count_ / static_cast<double>(elapsed) : 0.0;

                        QString info = QString("Frames: %1 | FPS: %2 | Resolution: %3x%4 | Timestamp: %5")
                            .arg(frame_count_)
                            .arg(fps, 0, 'f', 2)
                            .arg(msg.width())
                            .arg(msg.height())
                            .arg(msg.timestamp());
                        infoLabel_->setText(info);
                    } else {
                        if (frame_count_ % 30 == 0) {
                            std::cout << "Received " << frame_count_ << " frames" << std::endl;
                        }
                    }
                }
            }
        } catch (const dds::core::Exception& e) {
            std::cerr << "DDS Exception: " << e.what() << std::endl;
        }
    }

    void onDurationTimeout() {
        std::cout << "Duration reached. Total frames received: " << frame_count_ << std::endl;
        qApp->quit();
    }

private:
    QWidget *centralWidget_;
    QLabel *imageLabel_;
    QLabel *infoLabel_;
    QTimer *readTimer_;
    QTimer *durationTimer_;

    dds::domain::DomainParticipant *participant_;
    dds::topic::Topic<CameraStreaming::CameraImage> *topic_;
    dds::sub::Subscriber *subscriber_;
    dds::sub::DataReader<CameraStreaming::CameraImage> *reader_;

    int duration_;
    bool no_display_;
    int frame_count_;
    std::chrono::steady_clock::time_point start_time_;
};

int main(int argc, char *argv[]) {
    QApplication app(argc, argv);

    int duration = 0;  // 0 means run indefinitely
    bool no_display = false;

    // Parse command line arguments
    for (int i = 1; i < argc; i++) {
        if (std::string(argv[i]) == "--duration" && i + 1 < argc) {
            duration = std::stoi(argv[++i]);
        } else if (std::string(argv[i]) == "--no-display") {
            no_display = true;
        }
    }

    CameraSubscriberWindow window(duration, no_display);

    if (!no_display) {
        window.show();
    }

    return app.exec();
}

#include "camera_subscriber.moc"
