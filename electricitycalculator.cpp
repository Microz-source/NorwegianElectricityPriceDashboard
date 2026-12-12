
#include "electricitycalculator.h"

#include <cmath>
#include <limits>

ElectricityCalculator::ElectricityCalculator(QObject *parent)
    : QObject(parent)
{
}

bool ElectricityCalculator::validInput(double watts,
                                       double hours) const
{
    return std::isfinite(watts)
    && std::isfinite(hours)
        && watts >= 0.0
        && hours >= 0.0;
}

double ElectricityCalculator::calculateEnergy(double watts,
                                              double hours) const
{
    if (!validInput(watts, hours))
        return std::numeric_limits<double>::quiet_NaN();

    // Beregn energiforbruk i kWh
    return (watts / 1000.0) * hours;
}

double ElectricityCalculator::calculateCost(double watts,
                                            double hours,
                                            double averagePrice) const
{
    if (!validInput(watts, hours)
        || !std::isfinite(averagePrice))
        return std::numeric_limits<double>::quiet_NaN();

    double energy = calculateEnergy(watts, hours);

    // Konverter øre/kWh til NOK/kWh
    return energy * (averagePrice / 100.0);
}

//std::isfinite()	Kontrollerer at verdien er et endelig tall.
//validInput()	Avviser negative og ugyldige inndataverdier.
//quiet_NaN()	Returnerer en ugyldig tallverdi fremfor et misvisende nullresultat.
//watts / 1000.0	Konverterer watt til kilowatt.
//averagePrice / 100.0	Konverterer øre til kroner.
