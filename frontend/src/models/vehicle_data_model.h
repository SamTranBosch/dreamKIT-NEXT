#pragma once
#include <QObject>
namespace dreamkit { namespace models { 
class Vehicle_dataModel : public QObject {
    Q_OBJECT
public:
    explicit Vehicle_dataModel(QObject *parent = nullptr) : QObject(parent) {}
};
} }
