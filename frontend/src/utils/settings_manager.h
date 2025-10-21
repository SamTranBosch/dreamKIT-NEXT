#pragma once
#include <QObject>
namespace dreamkit { namespace utils {
class Settings_managerManager : public QObject {
    Q_OBJECT
public:
    explicit Settings_managerManager(QObject *parent = nullptr) : QObject(parent) {}
};
} }
