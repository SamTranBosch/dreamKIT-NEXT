#pragma once
#include <QObject>
namespace dreamkit { namespace utils {
class Theme_managerManager : public QObject {
    Q_OBJECT
public:
    explicit Theme_managerManager(QObject *parent = nullptr) : QObject(parent) {}
};
} }
