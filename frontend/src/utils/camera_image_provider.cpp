#include "camera_image_provider.h"
#include <QMutexLocker>

namespace dreamkit {
namespace utils {

CameraImageProvider::CameraImageProvider()
    : QQuickImageProvider(QQuickImageProvider::Image)
{
    // Create a placeholder image
    current_frame_ = QImage(640, 480, QImage::Format_RGB888);
    current_frame_.fill(QColor(50, 50, 50));
}

QImage CameraImageProvider::requestImage(const QString& id, QSize* size, const QSize& requestedSize) {
    QMutexLocker locker(&mutex_);

    Q_UNUSED(id);
    Q_UNUSED(requestedSize);

    if (size) {
        *size = current_frame_.size();
    }

    return current_frame_;
}

void CameraImageProvider::setFrame(const QImage& frame) {
    QMutexLocker locker(&mutex_);
    current_frame_ = frame;
}

} // namespace utils
} // namespace dreamkit
