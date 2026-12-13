# Norwegian Electricity Price Dashboard (NEPD)

## Om prosjektet

NEPD er en applikasjon utviklet i C++ og QML for
visning av norske strømpriser og beregning av
estimert strømkostnad.

## Funksjonalitet

- Visning av strømpriser for NO1–NO5.
- Valg mellom dagens og morgendagens priser.
- Minimumspris, maksimumspris og gjennomsnittspris.
- Grafisk visualisering av strømpriser.
- Strømkalkulator for energiforbruk og kostnad.
- Manuell oppdatering av prisdata.
- Lasteindikator og tidspunkt for siste oppdatering.
- Feilhåndtering og validering av inndata.
- Støtte for negative strømpriser.

## Teknologier

- C++
- QML
- Qt 6
- CMake
- REST API
- JSON

## Systemkrav

- Qt 6.10 eller nyere.
- Qt Creator.
- CMake 3.16 eller nyere.
- Kompatibel C++-kompilator.
- Internettforbindelse for innhenting av prisdata.

Nødvendige Qt-moduler:

- Qt Quick
- Qt Network
- Qt Quick Controls 2

## Bygging og kjøring

1. Last ned eller klon GitHub-repositoriet.
2. Åpne CMakeLists.txt i Qt Creator.
3. Velg et kompatibelt Desktop Kit.
4. Konfigurer prosjektet med CMake.
5. Bygg prosjektet.
6. Start applikasjonen med Run.

## Prosjektstruktur

| Fil eller klasse | Ansvarsområde |
|---|---|
| main.cpp | Oppstart og kobling mellom C++ og QML |
| ElectricityApiClient | API-kommunikasjon og JSON-behandling |
| ElectricityModel | Prisdata og prisstatistikk |
| ElectricityCalculator | Energi- og kostnadsberegning |
| Main.qml | Brukergrensesnitt og visualisering |
| CMakeLists.txt | Byggekonfigurasjon |

## Datakilde

Strømprisdata hentes fra:

https://strompriseridag.no/api/

Prisene vises i øre/kWh med eventuell merverdiavgift,
før strømstøtte og uten nettleie og andre tillegg.

## Begrensninger

Strømkalkulatoren benytter gjennomsnittsprisen for
valgt prisområde og dag. Beregningen forutsetter
konstant effekt og gir en estimert kostnad.

Applikasjonen er avhengig av en ekstern API-tjeneste.

## Gjenbruk og KI

Prosjektet bygger på erfaringer og løsninger fra
mitt tidligere prosjekt Nordic Stock Dashboard.

ChatGPT ble benyttet som støtteverktøy under
planlegging, utvikling, testing og dokumentasjon.

## Prosjektinformasjon

Skoleprosjekt i prosjektering og programmering.

Gjennomført 12.–13. desember 2026.
