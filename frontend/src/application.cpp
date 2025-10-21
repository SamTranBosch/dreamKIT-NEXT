/**
 * @file application.cpp
 * @brief Implementation of main application class
 */

#include "application.h"
#include "grpc/grpc_client.h"
#include "models/vehicle_data_model.h"
#include "models/media_source_model.h"
#include "models/projection_model.h"
#include "controllers/hvac_controller.h"
#include "controllers/multimedia_controller.h"
#include "controllers/projection_controller.h"
#include <iostream>

namespace dreamkit {

Application::Application(QObject *parent)
    : QObject(parent)
{
}

Application::~Application()
{
    shutdown();
}

bool Application::initialize(const std::string& backend_address)
{
    if (is_initialized_) {
        std::cerr << "Application already initialized" << std::endl;
        return false;
    }

    try {
        std::cout << "Initializing application..." << std::endl;

        // Create gRPC client
        std::cout << "Connecting to backend: " << backend_address << std::endl;
        grpc_client_ = std::make_unique<grpc::GrpcClient>();
        if (!grpc_client_->connect(backend_address)) {
            std::cerr << "Failed to connect to backend" << std::endl;
            return false;
        }

        std::cout << "Connected to backend successfully" << std::endl;

        // Initialize models
        vehicle_data_model_ = std::make_unique<models::VehicleDataModel>();
        media_source_model_ = std::make_unique<models::MediaSourceModel>();
        projection_model_ = std::make_unique<models::ProjectionModel>();

        // Initialize controllers
        hvac_controller_ = std::make_unique<controllers::HvacController>(
            grpc_client_.get()
        );
        multimedia_controller_ = std::make_unique<controllers::MultimediaController>(
            grpc_client_.get(),
            media_source_model_.get()
        );
        projection_controller_ = std::make_unique<controllers::ProjectionController>(
            grpc_client_.get(),
            projection_model_.get()
        );

        // Start subscribing to vehicle data
        // (Implementation will be in VehicleDataModel)

        is_initialized_ = true;
        emit initialized();
        emit connectionStateChanged(true);

        std::cout << "Application initialized successfully" << std::endl;
        return true;

    } catch (const std::exception& e) {
        std::cerr << "Exception during initialization: " << e.what() << std::endl;
        emit errorOccurred(QString::fromStdString(e.what()));
        return false;
    }
}

void Application::shutdown()
{
    if (!is_initialized_) {
        return;
    }

    std::cout << "Shutting down application..." << std::endl;

    // Clean up resources
    projection_controller_.reset();
    multimedia_controller_.reset();
    hvac_controller_.reset();

    projection_model_.reset();
    media_source_model_.reset();
    vehicle_data_model_.reset();

    if (grpc_client_) {
        grpc_client_->disconnect();
        grpc_client_.reset();
    }

    is_initialized_ = false;
    emit connectionStateChanged(false);

    std::cout << "Application shutdown complete" << std::endl;
}

// Getters
models::VehicleDataModel* Application::getVehicleDataModel() const
{
    return vehicle_data_model_.get();
}

controllers::HvacController* Application::getHvacController() const
{
    return hvac_controller_.get();
}

controllers::MultimediaController* Application::getMultimediaController() const
{
    return multimedia_controller_.get();
}

controllers::ProjectionController* Application::getProjectionController() const
{
    return projection_controller_.get();
}

} // namespace dreamkit
