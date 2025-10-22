#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QTimer>
#include <QImage>
#include <QPixmap>
#include <QQuickImageProvider>
#include <iostream>
#include <chrono>
#include <opencv2/opencv.hpp>
#include <dds/dds.hpp>
#include "CameraImage.hpp"

using namespace org::eclipse::cyclonedds;

class VideoBackend : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString currentFrame READ currentFrame NOTIFY currentFrameChanged)
    Q_PROPERTY(int frameCount READ frameCount NOTIFY frameCountChanged)
    Q_PROPERTY(double fps READ fps NOTIFY fpsChanged)
    Q_PROPERTY(int width READ width NOTIFY sizeChanged)
    Q_PROPERTY(int height READ height NOTIFY sizeChanged)
    Q_PROPERTY(QString timestamp READ timestamp NOTIFY timestampChanged)
    Q_PROPERTY(bool isConnected READ isConnected NOTIFY isConnectedChanged)

public:
    VideoBackend(int duration, QObject *parent = nullptr)
        : QObject(parent), duration_(duration), frame_count_(0), fps_(0.0),
          width_(0), height_(0), is_connected_(false) {

        // Initialize DDS
        try {
            participant_ = new dds::domain::DomainParticipant(0);
            topic_ = new dds::topic::Topic<CameraStreaming::CameraImage>(*participant_, "CameraImageTopic");
            subscriber_ = new dds::sub::Subscriber(*participant_);
            reader_ = new dds::sub::DataReader<CameraStreaming::CameraImage>(*subscriber_, *topic_);

            std::cout << "DDS Subscriber initialized. Subscribed to topic: CameraImageTopic" << std::endl;
        } catch (const dds::core::Exception& e) {
            std::cerr << "DDS Exception: " << e.what() << std::endl;
            QTimer::singleShot(0, qApp, &QGuiApplication::quit);
            return;
        }

        // Setup timer for reading data
        readTimer_ = new QTimer(this);
        connect(readTimer_, &QTimer::timeout, this, &VideoBackend::readData);
        readTimer_->start(30);  // Check for new data every 30ms

        // Setup FPS calculation timer
        fpsTimer_ = new QTimer(this);
        connect(fpsTimer_, &QTimer::timeout, this, &VideoBackend::updateFPS);
        fpsTimer_->start(1000);  // Update FPS every second

        // Setup duration timer
        if (duration_ > 0) {
            durationTimer_ = new QTimer(this);
            connect(durationTimer_, &QTimer::timeout, this, &VideoBackend::onDurationTimeout);
            durationTimer_->start(duration_ * 1000);
        }

        start_time_ = std::chrono::steady_clock::now();
        last_fps_time_ = start_time_;
        frames_since_last_fps_ = 0;
    }

    ~VideoBackend() {
        delete reader_;
        delete subscriber_;
        delete topic_;
        delete participant_;
    }

    QString currentFrame() const { return current_frame_; }
    int frameCount() const { return frame_count_; }
    double fps() const { return fps_; }
    int width() const { return width_; }
    int height() const { return height_; }
    QString timestamp() const { return timestamp_; }
    bool isConnected() const { return is_connected_; }

signals:
    void currentFrameChanged();
    void frameCountChanged();
    void fpsChanged();
    void sizeChanged();
    void timestampChanged();
    void isConnectedChanged();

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

                    // Convert BGR to RGB
                    cv::Mat rgb_frame;
                    if (frame.channels() == 3) {
                        cv::cvtColor(frame, rgb_frame, cv::COLOR_BGR2RGB);
                    } else {
                        rgb_frame = frame.clone();
                    }

                    // Convert to QImage
                    QImage qimg(rgb_frame.data, rgb_frame.cols, rgb_frame.rows,
                                rgb_frame.step,
                                frame.channels() == 3 ? QImage::Format_RGB888 : QImage::Format_Grayscale8);

                    // Convert to base64 for QML
                    QByteArray ba;
                    QBuffer buffer(&ba);
                    buffer.open(QIODevice::WriteOnly);
                    qimg.save(&buffer, "PNG");
                    current_frame_ = QString("data:image/png;base64,") + ba.toBase64();

                    // Update metadata
                    frame_count_++;
                    frames_since_last_fps_++;
                    width_ = msg.width();
                    height_ = msg.height();
                    timestamp_ = QString::number(msg.timestamp());

                    if (!is_connected_) {
                        is_connected_ = true;
                        emit isConnectedChanged();
                    }

                    emit currentFrameChanged();
                    emit frameCountChanged();
                    emit sizeChanged();
                    emit timestampChanged();
                }
            }
        } catch (const dds::core::Exception& e) {
            std::cerr << "DDS Exception: " << e.what() << std::endl;
        }
    }

    void updateFPS() {
        auto now = std::chrono::steady_clock::now();
        auto elapsed = std::chrono::duration_cast<std::chrono::milliseconds>(
            now - last_fps_time_).count() / 1000.0;

        if (elapsed > 0) {
            fps_ = frames_since_last_fps_ / elapsed;
            emit fpsChanged();
        }

        last_fps_time_ = now;
        frames_since_last_fps_ = 0;
    }

    void onDurationTimeout() {
        std::cout << "Duration reached. Total frames received: " << frame_count_ << std::endl;
        qApp->quit();
    }

private:
    dds::domain::DomainParticipant *participant_;
    dds::topic::Topic<CameraStreaming::CameraImage> *topic_;
    dds::sub::Subscriber *subscriber_;
    dds::sub::DataReader<CameraStreaming::CameraImage> *reader_;

    QTimer *readTimer_;
    QTimer *fpsTimer_;
    QTimer *durationTimer_;

    QString current_frame_;
    int frame_count_;
    double fps_;
    int width_;
    int height_;
    QString timestamp_;
    bool is_connected_;

    int duration_;
    std::chrono::steady_clock::time_point start_time_;
    std::chrono::steady_clock::time_point last_fps_time_;
    int frames_since_last_fps_;
};

int main(int argc, char *argv[]) {
    QGuiApplication app(argc, argv);

    int duration = 0;  // 0 means run indefinitely

    // Parse command line arguments
    for (int i = 1; i < argc; i++) {
        if (std::string(argv[i]) == "--duration" && i + 1 < argc) {
            duration = std::stoi(argv[++i]);
        }
    }

    VideoBackend backend(duration);

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("videoBackend", &backend);

    const QUrl url(QStringLiteral("qrc:/main.qml"));
    engine.load(url);

    if (engine.rootObjects().isEmpty())
        return -1;

    return app.exec();
}

#include "camera_subscriber_qml.moc"
