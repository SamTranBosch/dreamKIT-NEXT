#pragma once
#include <QObject>
namespace dreamkit { 
namespace grpc { class GrpcClient; }
namespace controllers {
class MultimediaController : public QObject {
    Q_OBJECT
public:
    explicit MultimediaController(grpc::GrpcClient* client, QObject *parent = nullptr) : QObject(parent) {}
};
} }
