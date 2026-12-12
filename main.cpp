
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>

#include "electricityapiclient.h"
#include "electricitymodel.h"
#include "electricitycalculator.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QQuickStyle::setStyle("Basic");

    // Opprett C++-objekter
    ElectricityModel electricityModel;
    ElectricityApiClient apiClient;
    ElectricityCalculator electricityCalculator;

    // Koble API-klienten til datamodellen
    apiClient.setModel(&electricityModel);

    QQmlApplicationEngine engine;

    // Gjør C++-objektene tilgjengelige i QML
    engine.rootContext()->setContextProperty(
        "apiClient", &apiClient);

    engine.rootContext()->setContextProperty(
        "electricityModel", &electricityModel);

    engine.rootContext()->setContextProperty(
        "electricityCalculator", &electricityCalculator);

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    engine.loadFromModule("NEPD", "Main");

    // Hent strømpriser for Østlandet
 apiClient.fetchPrices("NO1");

    QTimer::singleShot(3000, &apiClient, [&apiClient]() {
        apiClient.fetchPrices("NO1");
    });

    return app.exec();
}


//ElectricityApiClient apiClient;	Oppretter et objekt av API-klassen.
//QQmlContext	Gjør det mulig å eksponere C++-objekter til QML.
//setContextProperty()	Gjør objektet tilgjengelig i QML under navnet apiClient.
//"fetchPrices(""NO1"")"	Henter strømpriser for Østlandet ved oppstart.

//ElectricityModel electricityModel;	Oppretter datamodellen.
//apiClient.setModel(&electricityModel);	Kobler API-klienten til datamodellen.
//setContextProperty()	Gjør datamodellen tilgjengelig i QML.