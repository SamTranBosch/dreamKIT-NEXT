#pragma once
#include <QObject>
namespace dreamkit { 
namespace grpc { class GrpcClient; }
namespace controllers {
class FeatureController : public QObject {
    Q_OBJECT
public:
    explicit FeatureController(grpc::GrpcClient* client, QObject *parent = nullptr) : QObject(parent) {}
};
} }
