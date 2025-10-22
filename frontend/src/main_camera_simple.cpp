/**
 * @file main_camera_simple.cpp
 * @brief Simplified main entry point for dreamKIT Camera Test Frontend
 * @version 1.0.0
 * @date 2025-10-21
 */

#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <iostream>
#include "grpc/service_clients/camera_client.h"
#include "utils/camera_image_provider.h"

int main(int argc, char *argv[])
{
    // Enable high DPI scaling
    QGuiApplication::setAttribute(Qt::AA_EnableHighDpiScaling);
    QGuiApplication::setAttribute(Qt::AA_UseHighDpiPixmaps);

    QGuiApplication app(argc, argv);

    // Application metadata
    app.setOrganizationName("DreamKIT");
    app.setOrganizationDomain("dreamkit.automotive");
    app.setApplicationName("DreamKIT Camera Test");
    app.setApplicationVersion("1.0.0");

    // Set Qt Quick style to Material
    QQuickStyle::setStyle("Material");

    // Parse backend address from command line or use default
    std::string backend_address = (argc > 1) ? argv[1] : "localhost:50051";

    std::cout << "==================================================" << std::endl;
    std::cout << "   dreamKIT Camera Test Frontend v1.0.0" << std::endl;
    std::cout << "   Connecting to backend: " << backend_address << std::endl;
    std::cout << "==================================================" << std::endl;

    // Create camera client
    auto cameraClient = new dreamkit::grpc::CameraClient(backend_address);

    // Create camera image provider
    auto imageProvider = new dreamkit::utils::CameraImageProvider();

    // Create QML engine
    QQmlApplicationEngine engine;

    // Register image provider
    engine.addImageProvider(QStringLiteral("camera"), imageProvider);

    // Register camera client with QML
    engine.rootContext()->setContextProperty("cameraClient", cameraClient);

    // Connect camera client signals to image provider
    // This must be done after QML engine is created to ensure proper thread context
    QObject::connect(cameraClient, &dreamkit::grpc::CameraClient::frameReceived,
                     &app, [imageProvider, &engine](const QImage& frame) {
        imageProvider->setFrame(frame);
        // Force QML to refresh the image by emitting a signal
        // We'll trigger a property change in the root QML object
    });

    // Load main QML file
    const QUrl url(QStringLiteral("qrc:/qml/SimpleCameraView.qml"));
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated,
                     &app, [url](QObject *obj, const QUrl &objUrl) {
        if (!obj && url == objUrl) {
            std::cerr << "Failed to load QML" << std::endl;
            QCoreApplication::exit(-1);
        }
    }, Qt::QueuedConnection);

    engine.load(url);

    if (engine.rootObjects().isEmpty()) {
        std::cerr << "No QML objects loaded" << std::endl;
        return -1;
    }

    std::cout << "UI loaded successfully" << std::endl;

    // Run application
    int result = app.exec();

    // Cleanup
    delete cameraClient;

    return result;
}
