
#ifndef ELECTRICITYAPICLIENT_H
#define ELECTRICITYAPICLIENT_H

#include <QObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QString>
#include <QVariantList>

#include "electricitymodel.h"

class ElectricityApiClient : public QObject
{
    Q_OBJECT

    Q_PROPERTY(bool tomorrowSelected READ tomorrowSelected NOTIFY dayChanged)
    Q_PROPERTY(QString selectedDate READ selectedDate NOTIFY dayChanged)
    Q_PROPERTY(QString lastUpdated READ lastUpdated NOTIFY lastUpdatedChanged)

public:
    explicit ElectricityApiClient(QObject *parent = nullptr);

    void setModel(ElectricityModel *model);

    Q_INVOKABLE void fetchPrices(const QString &region);
    Q_INVOKABLE void selectDay(bool tomorrow);

    bool tomorrowSelected() const;
    QString selectedDate() const;
    QString lastUpdated() const;

signals:
    void loadingChanged(bool loading);
    void errorOccurred(const QString &message);
    void dayChanged();
    void lastUpdatedChanged();

private:
    QNetworkAccessManager m_networkManager;
    QNetworkReply *m_activeReply = nullptr;

    ElectricityModel *m_model = nullptr;

    QVariantList m_todayPrices;
    QVariantList m_tomorrowPrices;

    bool m_tomorrowSelected = false;

    QString m_todayDate;
    QString m_tomorrowDate;
    QString m_lastUpdated;
    QString m_activeRegion;

    void updateSelectedDay();
};

#endif // ELECTRICITYAPICLIENT_H