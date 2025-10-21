#pragma once
#include <QObject>
namespace dreamkit { namespace models { 
class Media_sourceModel : public QObject {
    Q_OBJECT
public:
    explicit Media_sourceModel(QObject *parent = nullptr) : QObject(parent) {}
};
} }
