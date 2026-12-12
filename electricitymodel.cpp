
#include "electricitymodel.h"
#include <QVariantMap>

ElectricityModel::ElectricityModel(QObject *parent)
    : QObject(parent)
{
}

QVariantList ElectricityModel::prices() const
{
    return m_prices;
}

double ElectricityModel::minPrice() const
{
    return m_minPrice;
}

double ElectricityModel::maxPrice() const
{
    return m_maxPrice;
}

double ElectricityModel::averagePrice() const
{
    return m_averagePrice;
}

QString ElectricityModel::minTime() const
{
    return m_minTime;
}

QString ElectricityModel::maxTime() const
{
    return m_maxTime;
}

bool ElectricityModel::hasData() const
{
    return !m_prices.isEmpty();
}

void ElectricityModel::setPrices(const QVariantList &prices)
{
    if (prices.isEmpty()) {
        clear();
        return;
    }

    m_prices = prices;

    // Bruk første registrering som utgangspunkt
    QVariantMap first = m_prices.first().toMap();

    m_minPrice = first.value("price").toDouble();
    m_maxPrice = m_minPrice;

    m_minTime = first.value("time").toString();
    m_maxTime = m_minTime;

    double sum = 0.0;

    // Beregn prisstatistikk
    for (const QVariant &item : m_prices) {
        QVariantMap entry = item.toMap();

        double price = entry.value("price").toDouble();
        QString time = entry.value("time").toString();

        sum += price;

        if (price < m_minPrice) {
            m_minPrice = price;
            m_minTime = time;
        }

        if (price > m_maxPrice) {
            m_maxPrice = price;
            m_maxTime = time;
        }
    }

    m_averagePrice = sum / m_prices.size();

    emit dataChanged();
}

void ElectricityModel::clear()
{
    m_prices.clear();

    m_minPrice = 0.0;
    m_maxPrice = 0.0;
    m_averagePrice = 0.0;

    m_minTime.clear();
    m_maxTime.clear();

    emit dataChanged();
}

