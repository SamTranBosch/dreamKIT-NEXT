#pragma once
#include <QObject>
namespace dreamkit { 
namespace grpc { class GrpcClient; }
namespace controllers {
class ProjectionController : public QObject {
    Q_OBJECT
public:
    explicit ProjectionController(grpc::GrpcClient* client, QObject *parent = nullptr) : QObject(parent) {}
};
} }
