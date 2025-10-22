#pragma once

#include <QQuickImageProvider>
#include <QImage>
#include <QMutex>

namespace dreamkit {
namespace utils {

/**
 * @brief Image provider for displaying camera frames in QML
 */
class CameraImageProvider : public QQuickImageProvider {
public:
    CameraImageProvider();

    QImage requestImage(const QString& id, QSize* size, const QSize& requestedSize) override;

    void setFrame(const QImage& frame);

private:
    QImage current_frame_;
    QMutex mutex_;
};

} // namespace utils
} // namespace dreamkit
