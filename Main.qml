
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: window

    width: 1100
    height: 750
    minimumWidth: 650
    minimumHeight: 500
    visible: true

    title: "Norwegian Electricity Price Dashboard"
    color: "#0f172a"

    property bool loading: false
    property string errorMessage: ""

    Connections {
        target: apiClient

        function onLoadingChanged(value) {
            window.loading = value

            if (value)
                window.errorMessage = ""
        }

        function onErrorOccurred(message) {
            window.errorMessage = message
        }
    }

    ScrollView {
        anchors.fill: parent
        anchors.margins: 25
        contentWidth: availableWidth

        ColumnLayout {
            width: parent.width
            spacing: 20

            Label {
                text: "Norwegian Electricity Price Dashboard"
                font.pixelSize: 26
                font.bold: true
                color: "white"
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            Label {
                text: "Strømpriser i Norge"
                font.pixelSize: 16
                color: "#94a3b8"
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 15

                Label {
                    text: "Prisområde:"
                    color: "white"
                }

                ComboBox {
                    id: regionBox

                    Layout.fillWidth: true

                    model: [
                        "NO1 - Østlandet",
                        "NO2 - Sørlandet",
                        "NO3 - Midt-Norge",
                        "NO4 - Nord-Norge",
                        "NO5 - Vestlandet"
                    ]

                    onActivated: {
                        apiClient.fetchPrices(
                            currentText.substring(0, 3))
                    }
                }

                Button {
                    id: refreshButton

                    text: "Oppdater"
                    enabled: !window.loading

                    Layout.preferredWidth: 120
                    Layout.preferredHeight: 36

                    background: Rectangle {
                        radius: 6

                        color: !refreshButton.enabled ? "#475569"
                               : refreshButton.down ? "#1d4ed8"
                               : refreshButton.hovered ? "#3b82f6"
                               : "#2563eb"
                    }

                    contentItem: Text {
                        text: refreshButton.text
                        color: "white"
                        font.pixelSize: 14
                        font.bold: true

                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    onClicked: {
                        apiClient.fetchPrices(
                            regionBox.currentText.substring(0, 3))
                    }
                }

            }

            BusyIndicator {
                running: window.loading
                visible: window.loading
                Layout.alignment: Qt.AlignHCenter
            }

            Label {
                text: window.errorMessage
                visible: window.errorMessage !== ""
                color: "#f87171"
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 15

                Label {
                    text: "Velg dag:"
                    color: "white"
                }

                ComboBox {
                    id: dayBox

                    Layout.preferredWidth: 180

                    model: ["I dag", "I morgen"]

                    onActivated: {
                        apiClient.selectDay(currentIndex === 1)
                    }
                }

                Item {
                    Layout.fillWidth: true
                }
            }

            Label {
                text: "Sist oppdatert: " +
                      (apiClient.lastUpdated !== ""
                       ? apiClient.lastUpdated : "—")

                color: "#94a3b8"
                font.pixelSize: 13
            }

            Label {
                text: (apiClient.tomorrowSelected
                       ? "Morgendagens strømpriser"
                       : "Dagens strømpriser")
                      + " – " + apiClient.selectedDate

                color: "white"
                font.pixelSize: 20
                font.bold: true

                Layout.fillWidth: true
                wrapMode: Text.WordWrap
            }

            Label {
                visible: !window.loading
                         && !electricityModel.hasData
                         && window.errorMessage === ""

                text: apiClient.tomorrowSelected
                      ? "Morgendagens strømpriser er ikke tilgjengelige ennå."
                      : "Ingen strømpriser tilgjengelig for valgt dag."

                color: "#fbbf24"
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 15

                Repeater {
                    model: [
                        {
                            name: "Laveste pris",
                            value: electricityModel.minPrice,
                            time: electricityModel.minTime,
                            accent: "#4ade80"
                        },
                        {
                            name: "Gjennomsnitt",
                            value: electricityModel.averagePrice,
                            time: "",
                            accent: "#60a5fa"
                        },
                        {
                            name: "Høyeste pris",
                            value: electricityModel.maxPrice,
                            time: electricityModel.maxTime,
                            accent: "#f87171"
                        }
                    ]

                    delegate: Rectangle {
                        required property var modelData

                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 145

                        radius: 12
                        color: "#1e293b"

                        Column {
                            anchors.centerIn: parent
                            spacing: 10

                            Label {
                                anchors.horizontalCenter:
                                    parent.horizontalCenter

                                text: modelData.name
                                color: "#cbd5e1"
                                font.pixelSize: 15
                            }

                            Label {
                                anchors.horizontalCenter:
                                    parent.horizontalCenter

                                text: electricityModel.hasData
                                      ? modelData.value.toFixed(2)
                                      : "—"

                                color: modelData.accent
                                font.pixelSize: 28
                                font.bold: true
                            }

                            Label {
                                anchors.horizontalCenter:
                                    parent.horizontalCenter

                                text: "øre/kWh"
                                color: "#94a3b8"
                            }

                            Label {
                                anchors.horizontalCenter:
                                    parent.horizontalCenter

                                text: electricityModel.hasData
                                      && modelData.time !== ""
                                      ? "Kl. " + modelData.time
                                      : ""

                                color: "#cbd5e1"
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 340

                color: "#1e293b"
                radius: 12

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 10

                    Label {
                        text: "Strømpris gjennom døgnet"
                        color: "white"
                        font.pixelSize: 20
                        font.bold: true
                    }

                    Canvas {
                        id: priceChart

                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        property var prices: electricityModel.prices

                        onPricesChanged: requestPaint()
                        onWidthChanged: requestPaint()
                        onHeightChanged: requestPaint()

                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)

                            // Håndter manglende prisdata
                            if (!prices || prices.length === 0) {
                                ctx.fillStyle = "#94a3b8"
                                ctx.font = "14px sans-serif"
                                ctx.textAlign = "center"

                                ctx.fillText(
                                    "Ingen prisdata tilgjengelig",
                                    width / 2, height / 2)

                                return
                            }

                            // Marger rundt grafen
                            var left = 65
                            var right = 25
                            var top = 25
                            var bottom = 35

                            var chartWidth = width - left - right
                            var chartHeight = height - top - bottom

                            if (chartWidth <= 0 || chartHeight <= 0)
                                return

                            // Inkluder null og negative priser
                            var minValue = Math.min(
                                0, electricityModel.minPrice)

                            var maxValue = Math.max(
                                0, electricityModel.maxPrice)

                            if (maxValue === minValue)
                                maxValue = minValue + 1

                            var range = maxValue - minValue

                            function yPosition(value) {
                                return top + chartHeight -
                                       ((value - minValue) / range)
                                       * chartHeight
                            }

                            // Enhet
                            ctx.fillStyle = "#94a3b8"
                            ctx.font = "12px sans-serif"
                            ctx.textAlign = "left"
                            ctx.fillText("øre/kWh", 0, 12)

                            // Horisontale hjelpelinjer og Y-akse
                            for (var i = 0; i <= 4; i++) {

                                var value = minValue + range * i / 4
                                var y = yPosition(value)

                                ctx.strokeStyle = "#334155"
                                ctx.lineWidth = 1

                                ctx.beginPath()
                                ctx.moveTo(left, y)
                                ctx.lineTo(width - right, y)
                                ctx.stroke()

                                ctx.fillStyle = "#94a3b8"
                                ctx.textAlign = "right"

                                ctx.fillText(
                                    value.toFixed(1), left - 8, y + 4)
                            }

                            // Nullinje
                            var zeroY = yPosition(0)

                            ctx.strokeStyle = "#94a3b8"
                            ctx.beginPath()
                            ctx.moveTo(left, zeroY)
                            ctx.lineTo(width - right, zeroY)
                            ctx.stroke()

                            // Beregn stolpebredde
                            var step = chartWidth / prices.length
                            var barWidth = step * 0.75

                            // Tegn strømprisene
                            for (var j = 0; j < prices.length; j++) {

                                var entry = prices[j]
                                var price = Number(entry.price)

                                var x = left + j * step +
                                        (step - barWidth) / 2

                                var priceY = yPosition(price)

                                if (price === electricityModel.minPrice)
                                    ctx.fillStyle = "#4ade80"
                                else if (price === electricityModel.maxPrice)
                                    ctx.fillStyle = "#f87171"
                                else
                                    ctx.fillStyle = "#60a5fa"

                                ctx.fillRect(
                                    x,
                                    Math.min(zeroY, priceY),
                                    barWidth,
                                    Math.max(1, Math.abs(zeroY - priceY))
                                )
                            }

                            // Klokkeslett langs X-aksen
                            var labelStep = Math.max(
                                1, Math.ceil(55 / step))

                            ctx.fillStyle = "#94a3b8"
                            ctx.textAlign = "center"

                            for (var k = 0;
                                 k < prices.length;
                                 k += labelStep) {

                                var labelX = left + k * step + step / 2

                                ctx.fillText(
                                    prices[k].time,
                                    labelX,
                                    height - 10)
                            }
                        }
                    }

                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 15

                        Rectangle {
                            width: 12
                            height: 12
                            radius: 2
                            color: "#4ade80"
                        }

                        Label {
                            text: "Laveste pris"
                            color: "#cbd5e1"
                        }

                        Rectangle {
                            width: 12
                            height: 12
                            radius: 2
                            color: "#60a5fa"
                        }

                        Label {
                            text: "Timepris"
                            color: "#cbd5e1"
                        }

                        Rectangle {
                            width: 12
                            height: 12
                            radius: 2
                            color: "#f87171"
                        }

                        Label {
                            text: "Høyeste pris"
                            color: "#cbd5e1"
                        }
                    }
                }
            }

            Rectangle {
                id: calculatorPanel

                Layout.fillWidth: true
                Layout.preferredHeight: calculatorLayout.implicitHeight + 40

                radius: 12
                color: "#1e293b"

                property double watts: Number(
                    powerField.text.replace(",", "."))

                property double hours: Number(
                    hoursField.text.replace(",", "."))

                property bool validInput:
                    powerField.text.trim() !== ""
                    && hoursField.text.trim() !== ""
                    && powerField.acceptableInput
                    && hoursField.acceptableInput
                    && electricityCalculator.validInput(watts, hours)

                property double energy: validInput
                    ? electricityCalculator.calculateEnergy(watts, hours)
                    : NaN

                property double cost:
                    validInput && electricityModel.hasData
                    ? electricityCalculator.calculateCost(
                          watts, hours, electricityModel.averagePrice)
                    : NaN

                ColumnLayout {
                    id: calculatorLayout

                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 15

                    Label {
                        text: "Strømkalkulator"
                        color: "white"
                        font.pixelSize: 20
                        font.bold: true
                    }

                    Label {
                        text: "Beregn estimert strømkostnad for et apparat."
                        color: "#94a3b8"
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        text: "Velg apparat:"
                        color: "white"
                    }

                    ComboBox {
                        id: applianceBox

                        Layout.fillWidth: true

                        model: [
                            "Ovn - 1200 W",
                            "Vannkoker - 2000 W",
                            "Kjøleskap - 100 W"
                        ]

                        onActivated: {
                            var powers = [1200, 2000, 100]
                            powerField.text = powers[currentIndex].toString()
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 15

                        ColumnLayout {
                            Layout.fillWidth: true

                            Label {
                                text: "Effekt (W)"
                                color: "white"
                            }

                            TextField {
                                id: powerField

                                Layout.fillWidth: true
                                text: "1200"
                                placeholderText: "Effekt i watt"

                                validator: RegularExpressionValidator {
                                    regularExpression: /[0-9]+([.,][0-9]+)?/
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true

                            Label {
                                text: "Brukstid (timer)"
                                color: "white"
                            }

                            TextField {
                                id: hoursField

                                Layout.fillWidth: true
                                text: "1"
                                placeholderText: "Antall timer"

                                validator: RegularExpressionValidator {
                                    regularExpression: /[0-9]+([.,][0-9]+)?/
                                }
                            }
                        }
                    }

                    Label {
                        text: "Gjennomsnittspris: " +
                              (electricityModel.hasData
                               ? electricityModel.averagePrice.toFixed(2)
                                 + " øre/kWh"
                               : "Ikke tilgjengelig")

                        color: "#94a3b8"
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 15

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.preferredHeight: 110

                            radius: 8
                            color: "#0f172a"

                            Column {
                                anchors.centerIn: parent
                                spacing: 8

                                Label {
                                    anchors.horizontalCenter:
                                        parent.horizontalCenter

                                    text: "Energiforbruk"
                                    color: "#cbd5e1"
                                }

                                Label {
                                    anchors.horizontalCenter:
                                        parent.horizontalCenter

                                    text: isFinite(calculatorPanel.energy)
                                          ? calculatorPanel.energy.toFixed(2)
                                            + " kWh"
                                          : "—"

                                    color: "#60a5fa"
                                    font.pixelSize: 26
                                    font.bold: true
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.preferredHeight: 110

                            radius: 8
                            color: "#0f172a"

                            Column {
                                anchors.centerIn: parent
                                spacing: 8

                                Label {
                                    anchors.horizontalCenter:
                                        parent.horizontalCenter

                                    text: "Estimert kostnad"
                                    color: "#cbd5e1"
                                }

                                Label {
                                    anchors.horizontalCenter:
                                        parent.horizontalCenter

                                    text: isFinite(calculatorPanel.cost)
                                          ? calculatorPanel.cost.toFixed(2)
                                            + " kr"
                                          : "—"

                                    color: "#4ade80"
                                    font.pixelSize: 26
                                    font.bold: true
                                }
                            }
                        }
                    }

                    Label {
                        visible: !calculatorPanel.validInput

                        text: "Oppgi gyldig, ikke-negativ effekt og brukstid."

                        color: "#f87171"
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        visible: !electricityModel.hasData

                        text: "Kostnaden kan ikke beregnes uten strømpriser."

                        color: "#fbbf24"
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        text: "Effektverdiene er illustrative. " +
                              "Beregningen forutsetter konstant effekt " +
                              "og bruker gjennomsnittsprisen for valgt " +
                              "prisområde og dag. Nettleie og andre " +
                              "kostnader er ikke inkludert."

                        color: "#94a3b8"
                        font.pixelSize: 12
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                    }
                }
            }

            Label {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap

                text: "Prisene inkluderer mva. der det gjelder, " +
                      "før strømstøtte og uten nettleie " +
                      "og andre kostnader."

                color: "#94a3b8"
            }

            Label {
                text: 'Datakilde: <a href="https://strompriseridag.no/api/">Strømpriser i dag</a>'
                textFormat: Text.RichText
                color: "#94a3b8"
                linkColor: "#60a5fa"

                onLinkActivated: function(link) {
                    Qt.openUrlExternally(link)
                }
            }
        }
    }
}

//Canvas	Tegner grafen i QML.
//requestPaint()	Tegner grafen på nytt ved endringer.
//yPosition()	Konverterer strømpris til pikselposisjon.
//zeroY	Gjør det mulig å tegne negative priser under nullinjen.
//prices.length	Tilpasser grafen til antall prisregistreringer.
//labelStep	Hindrer at klokkeslettene overlapper.
//fillRect()	Tegner hver enkelt stolpe.