
#ifndef ELECTRICITYMODEL_H
#define ELECTRICITYMODEL_H

#include <QObject>
#include <QString>
#include <QVariantList>

class ElectricityModel : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QVariantList prices READ prices NOTIFY dataChanged)
    Q_PROPERTY(double minPrice READ minPrice NOTIFY dataChanged)
    Q_PROPERTY(double maxPrice READ maxPrice NOTIFY dataChanged)
    Q_PROPERTY(double averagePrice READ averagePrice NOTIFY dataChanged)
    Q_PROPERTY(QString minTime READ minTime NOTIFY dataChanged)
    Q_PROPERTY(QString maxTime READ maxTime NOTIFY dataChanged)
    Q_PROPERTY(bool hasData READ hasData NOTIFY dataChanged)

public:
    explicit ElectricityModel(QObject *parent = nullptr);

    QVariantList prices() const;
    double minPrice() const;
    double maxPrice() const;
    double averagePrice() const;
    QString minTime() const;
    QString maxTime() const;
    bool hasData() const;

    void setPrices(const QVariantList &prices);
    void clear();

signals:
    void dataChanged();

private:
    QVariantList m_prices;

    double m_minPrice = 0.0;
    double m_maxPrice = 0.0;
    double m_averagePrice = 0.0;

    QString m_minTime;
    QString m_maxTime;
};

#endif // ELECTRICITYMODEL_H