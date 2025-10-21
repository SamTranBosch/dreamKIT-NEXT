#pragma once
#include <QObject>
namespace dreamkit { 
namespace grpc { class GrpcClient; }
namespace controllers {
class HvacController : public QObject {
    Q_OBJECT
public:
    explicit HvacController(grpc::GrpcClient* client, QObject *parent = nullptr) : QObject(parent) {}
};
} }
