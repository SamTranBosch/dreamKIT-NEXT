/**
 * @file application.h
 * @brief Main application class coordinating all components
 */

#pragma once

#include <QObject>
#include <memory>
#include <string>

// Forward declarations
namespace dreamkit {
    namespace grpc {
        class GrpcClient;
    }
    namespace models {
        class VehicleDataModel;
        class MediaSourceModel;
        class ProjectionModel;
    }
    namespace controllers {
        class HvacController;
        class MultimediaController;
        class ProjectionController;
    }
}

namespace dreamkit {

/**
 * @brief Main application class
 * Manages lifecycle and coordinates all components
 */
class Application : public QObject
{
    Q_OBJECT

public:
    explicit Application(QObject *parent = nullptr);
    ~Application();

    /**
     * @brief Initialize the application
     * @param backend_address Backend gRPC server address (host:port)
     * @return true if initialization successful
     */
    bool initialize(const std::string& backend_address);

    /**
     * @brief Shutdown the application gracefully
     */
    void shutdown();

    // Getters for QML integration
    models::VehicleDataModel* getVehicleDataModel() const;
    controllers::HvacController* getHvacController() const;
    controllers::MultimediaController* getMultimediaController() const;
    controllers::ProjectionController* getProjectionController() const;

signals:
    void initialized();
    void connectionStateChanged(bool connected);
    void errorOccurred(const QString& error);

private:
    std::unique_ptr<grpc::GrpcClient> grpc_client_;

    // Models
    std::unique_ptr<models::VehicleDataModel> vehicle_data_model_;
    std::unique_ptr<models::MediaSourceModel> media_source_model_;
    std::unique_ptr<models::ProjectionModel> projection_model_;

    // Controllers
    std::unique_ptr<controllers::HvacController> hvac_controller_;
    std::unique_ptr<controllers::MultimediaController> multimedia_controller_;
    std::unique_ptr<controllers::ProjectionController> projection_controller_;

    bool is_initialized_ = false;
};

} // namespace dreamkit
