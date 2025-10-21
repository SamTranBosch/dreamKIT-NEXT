#pragma once
#include <QObject>
namespace dreamkit { namespace models { 
class ProjectionModel : public QObject {
    Q_OBJECT
public:
    explicit ProjectionModel(QObject *parent = nullptr) : QObject(parent) {}
};
} }
