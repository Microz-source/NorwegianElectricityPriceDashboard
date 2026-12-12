
#ifndef ELECTRICITYCALCULATOR_H
#define ELECTRICITYCALCULATOR_H

#include <QObject>

class ElectricityCalculator : public QObject
{
    Q_OBJECT

public:
    explicit ElectricityCalculator(QObject *parent = nullptr);

    Q_INVOKABLE bool validInput(double watts,
                                double hours) const;

    Q_INVOKABLE double calculateEnergy(double watts,
                                       double hours) const;

    Q_INVOKABLE double calculateCost(double watts,
                                     double hours,
                                     double averagePrice) const;
};

#endif // ELECTRICITYCALCULATOR_H

//validInput()	Kontrollerer at effekt og brukstid er gyldige og ikke negative.
//calculateEnergy()	Beregner energiforbruk i kWh.
//calculateCost()	Beregner estimert strømkostnad i NOK.
//Q_INVOKABLE	Gjør funksjonene tilgjengelige fra QML.