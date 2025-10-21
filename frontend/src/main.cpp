/**
 * @file main.cpp
 * @brief Main entry point for dreamKIT Frontend
 * @version 1.0.0
 * @date 2025-10-20
 */

#include "application.h"
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <QIcon>
#include <iostream>

int main(int argc, char *argv[])
{
    // Enable high DPI scaling
    QGuiApplication::setAttribute(Qt::AA_EnableHighDpiScaling);
    QGuiApplication::setAttribute(Qt::AA_UseHighDpiPixmaps);

    QGuiApplication app(argc, argv);

    // Application metadata
    app.setOrganizationName("DreamKIT");
    app.setOrganizationDomain("dreamkit.automotive");
    app.setApplicationName("DreamKIT IVI");
    app.setApplicationVersion("1.0.0");

    // Set Qt Quick style to Material
    QQuickStyle::setStyle("Material");

    // Create application instance
    dreamkit::Application dreamkitApp;

    // Initialize application
    std::string backend_address = (argc > 1) ? argv[1] : "localhost:50051";
    if (!dreamkitApp.initialize(backend_address)) {
        std::cerr << "Failed to initialize application" << std::endl;
        return 1;
    }

    std::cout << "==================================================" << std::endl;
    std::cout << "   dreamKIT Frontend v1.0.0" << std::endl;
    std::cout << "   Connected to backend: " << backend_address << std::endl;
    std::cout << "==================================================" << std::endl;

    // Create QML engine
    QQmlApplicationEngine engine;

    // Register application instance with QML
    engine.rootContext()->setContextProperty("application", &dreamkitApp);

    // Register controllers
    engine.rootContext()->setContextProperty("vehicleDataModel",
        dreamkitApp.getVehicleDataModel());
    engine.rootContext()->setContextProperty("hvacController",
        dreamkitApp.getHvacController());
    engine.rootContext()->setContextProperty("multimediaController",
        dreamkitApp.getMultimediaController());
    engine.rootContext()->setContextProperty("projectionController",
        dreamkitApp.getProjectionController());

    // Load main QML file
    const QUrl url(QStringLiteral("qrc:/qml/main.qml"));
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated,
                     &app, [url](QObject *obj, const QUrl &objUrl) {
        if (!obj && url == objUrl)
            QCoreApplication::exit(-1);
    }, Qt::QueuedConnection);

    engine.load(url);

    if (engine.rootObjects().isEmpty())
        return -1;

    std::cout << "UI loaded successfully" << std::endl;

    return app.exec();
}
