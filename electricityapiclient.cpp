
#include "electricityapiclient.h"

#include <QNetworkRequest>
#include <QUrl>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QVariantMap>
#include <QDateTime>
#include <QDate>
#include <QDebug>

ElectricityApiClient::ElectricityApiClient(QObject *parent)
    : QObject(parent)
{
}

void ElectricityApiClient::setModel(ElectricityModel *model)
{
    m_model = model;
}

bool ElectricityApiClient::tomorrowSelected() const
{
    return m_tomorrowSelected;
}

QString ElectricityApiClient::selectedDate() const
{
    return m_tomorrowSelected
               ? m_tomorrowDate
               : m_todayDate;
}

QString ElectricityApiClient::lastUpdated() const
{
    return m_lastUpdated;
}

void ElectricityApiClient::selectDay(bool tomorrow)
{
    m_tomorrowSelected = tomorrow;

    emit dayChanged();

    updateSelectedDay();
}

void ElectricityApiClient::updateSelectedDay()
{
    if (!m_model)
        return;

    QVariantList prices = m_tomorrowSelected
                              ? m_tomorrowPrices
                              : m_todayPrices;

    m_model->setPrices(prices);
}

void ElectricityApiClient::fetchPrices(const QString &region)
{
    // Unngå identiske forespørsler under lasting
    if (m_activeReply && m_activeRegion == region)
        return;

    // Avbryt tidligere forespørsel
    if (m_activeReply) {
        QNetworkReply *oldReply = m_activeReply;
        m_activeReply = nullptr;
        oldReply->abort();
    }

    // Nullstill oppdateringstid ved regionbytte
    if (m_activeRegion != region) {
        m_lastUpdated.clear();
        emit lastUpdatedChanged();
    }

    m_activeRegion = region;

    // Fjern gamle prisdata
    m_todayPrices.clear();
    m_tomorrowPrices.clear();

    m_todayDate = QDate::currentDate()
                      .toString(Qt::ISODate);

    m_tomorrowDate = QDate::currentDate()
                         .addDays(1).toString(Qt::ISODate);

    emit dayChanged();

    if (m_model)
        m_model->clear();

    emit loadingChanged(true);

    QUrl url("https://api.strompriseridag.no/v1/" + region);
    QNetworkRequest request(url);

    request.setTransferTimeout(15000);

    QNetworkReply *reply = m_networkManager.get(request);
    m_activeReply = reply;

    connect(reply, &QNetworkReply::finished, this,
            [this, reply, region]() {

                if (reply != m_activeReply) {
                    reply->deleteLater();
                    return;
                }

                m_activeReply = nullptr;

                if (reply->error() != QNetworkReply::NoError) {
                    emit errorOccurred("Kunne ikke hente strømpriser.");
                    emit loadingChanged(false);
                    reply->deleteLater();
                    return;
                }

                QJsonDocument document =
                    QJsonDocument::fromJson(reply->readAll());

                if (document.isObject()) {

                    QJsonObject root = document.object();

                    if (root.value("zone").toString() == region) {

                        QJsonObject today =
                            root.value("today").toObject();

                        QJsonObject tomorrow =
                            root.value("tomorrow").toObject();

                        QString todayDate =
                            today.value("date").toString();

                        QString tomorrowDate =
                            tomorrow.value("date").toString();

                        QDate date =
                            QDate::fromString(todayDate, Qt::ISODate);

                        if (date.isValid()) {
                            m_todayDate = todayDate;
                            m_tomorrowDate = date.addDays(1)
                                                 .toString(Qt::ISODate);
                        }

                        if (QDate::fromString(tomorrowDate,
                                              Qt::ISODate).isValid()) {
                            m_tomorrowDate = tomorrowDate;
                        }

                        QJsonArray series =
                            root.value("series").toArray();

                        for (const QJsonValue &value : series) {

                            QJsonObject entry = value.toObject();

                            if (!entry.value("tomorrow").isBool())
                                continue;

                            QString start =
                                entry.value("start").toString();

                            QDateTime timestamp =
                                QDateTime::fromString(start, Qt::ISODate);

                            if (!timestamp.isValid()
                                || !entry.value("price_ore").isDouble())
                                continue;

                            bool isTomorrow =
                                entry.value("tomorrow").toBool();

                            QString expectedDate = isTomorrow
                                                       ? m_tomorrowDate
                                                       : m_todayDate;

                            if (start.left(10) != expectedDate)
                                continue;

                            QVariantMap priceEntry;

                            priceEntry["time"] =
                                timestamp.toString("HH:mm");

                            priceEntry["price"] =
                                entry.value("price_ore").toDouble();

                            if (isTomorrow)
                                m_tomorrowPrices.append(priceEntry);
                            else
                                m_todayPrices.append(priceEntry);
                        }
                    }
                }

                if (m_todayPrices.isEmpty()
                    && m_tomorrowPrices.isEmpty()) {

                    emit errorOccurred(
                        "Ingen gyldige strømpriser tilgjengelig.");

                } else {

                    m_lastUpdated = QDateTime::currentDateTime()
                    .toString("dd.MM.yyyy HH:mm:ss");

                    emit lastUpdatedChanged();
                }

                emit dayChanged();

                updateSelectedDay();

                qDebug() << "Region:" << region;
                qDebug() << "Dagens priser:" << m_todayPrices.size();
                qDebug() << "Morgendagens priser:" << m_tomorrowPrices.size();
                qDebug() << "Valgt dato:" << selectedDate();
                qDebug() << "Sist oppdatert:" << m_lastUpdated;

                emit loadingChanged(false);
                reply->deleteLater();
            });
}


//get()	Sender HTTP GET-forespørselen.
//abort()	Avbryter en tidligere aktiv forespørsel.
//finished	Signal som sendes når forespørselen er avsluttet.
//readAll()	Leser mottatte data.
//fromJson()	Konverterer JSON-tekst til et JSON-dokument.
//deleteLater()	Sørger for opprydding av nettverkssvaret.

//setModel()	Kobler API-klassen til datamodellen.
//m_model->clear()	Hindrer visning av gamle strømpriser.
//QDateTime	Behandler og validerer tidspunkt fra API-et.
//isDouble()	Kontrollerer at strømprisen er numerisk.
//QVariantMap	Samler tidspunkt og strømpris.
//QVariantList	Samler alle gyldige prisregistreringer.
//m_model->setPrices()	Overfører data til modellen og starter beregningene.

//Mellomlagring	Lagrer prisene for begge dagene.
//selectDay()	Bytter dag uten ny API-forespørsel.
//selectedDate()	Returnerer valgt dato.
//lastUpdated()	Returnerer siste vellykkede oppdatering.
//Datovalidering	Hindrer at priser knyttes til feil dato.
//Duplikatkontroll	Unngår identiske samtidige forespørsler.
//Timeout	Hindrer at applikasjonen venter ubegrenset på nettverksdata.

