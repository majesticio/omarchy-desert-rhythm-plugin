import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

Panel {
  id: root
  moduleName: "io.github.majesticio.desert-weather"
  ipcTarget: "io.github.majesticio.desert-weather"
  manageIpc: false

  property var anchorItem: null
  property var hostWidget: null
  readonly property var barIdentity: hostWidget || root

  readonly property color sand: "#f2dfc8"
  readonly property color mutedSand: "#ad9d8f"
  readonly property color turquoise: "#55aaa6"
  readonly property color adobe: "#c8784f"
  readonly property color cardFill: "#20232b"

  property var report: null
  property string errorText: ""
  property date now: new Date()

  readonly property var current: report && report.current_condition
    && report.current_condition.length ? report.current_condition[0] : null
  readonly property var area: report && report.nearest_area
    && report.nearest_area.length ? report.nearest_area[0] : null
  readonly property var days: report && report.weather ? report.weather.slice(0, 3) : []
  readonly property bool imperial: /^en[_-]US/.test(Qt.locale().name)
  readonly property int hour: now.getHours()
  readonly property int currentMinutes: hour * 60 + now.getMinutes()
  readonly property bool solarTimesValid: sunriseMinutes >= 0 && sunsetMinutes > sunriseMinutes
  readonly property bool sunUp: solarTimesValid
    ? currentMinutes >= sunriseMinutes && currentMinutes < sunsetMinutes
    : hour >= 6 && hour < 20
  readonly property bool night: !sunUp
  readonly property string phase: solarPhase(false)
  readonly property string phaseShort: solarPhase(true)

  readonly property string temperature: current
    ? String(imperial ? current.temp_F : current.temp_C) : ""
  readonly property string feelsLike: current
    ? String(imperial ? current.FeelsLikeF : current.FeelsLikeC) + "°" : "—"
  readonly property string humidity: current ? String(current.humidity) + "%" : "—"
  readonly property string wind: current
    ? String(imperial ? current.windspeedMiles + " mph" : current.windspeedKmph + " km/h") : "—"
  readonly property string condition: current && current.weatherDesc
    && current.weatherDesc.length ? current.weatherDesc[0].value : "Weather unavailable"
  readonly property string location: area && area.areaName && area.areaName.length
    ? area.areaName[0].value : "Local desert"
  readonly property string icon: current ? iconForCode(current.weatherCode, night) : "◌"
  readonly property string barLabel: current
    ? icon + "  " + temperature + "°  ·  " + phaseShort : "◌  Weather"
  readonly property string tooltipLabel: current
    ? condition + " in " + location + " · left: details · middle: refresh · right: night light"
    : "Fetching desert conditions…"

  readonly property var astronomy: days.length && days[0].astronomy
    && days[0].astronomy.length ? days[0].astronomy[0] : null
  readonly property string sunrise: astronomy ? astronomy.sunrise : "—"
  readonly property string sunset: astronomy ? astronomy.sunset : "—"
  readonly property string moonrise: astronomy ? astronomy.moonrise : "—"
  readonly property string moonset: astronomy ? astronomy.moonset : "—"
  readonly property string moonPhase: astronomy && astronomy.moon_phase
    ? astronomy.moon_phase : "Moon"
  readonly property string moonIllumination: astronomy && astronomy.moon_illumination
    ? astronomy.moon_illumination : "—"
  readonly property int sunriseMinutes: parseTime(sunrise)
  readonly property int sunsetMinutes: parseTime(sunset)

  function withAlpha(colorValue, opacityValue) {
    return Qt.rgba(colorValue.r, colorValue.g, colorValue.b, opacityValue)
  }

  function parseTime(value) {
    var match = String(value || "").match(/(\d{1,2}):(\d{2})\s*(AM|PM)/i)
    if (!match) return -1
    var parsedHour = parseInt(match[1], 10) % 12
    if (match[3].toUpperCase() === "PM") parsedHour += 12
    return parsedHour * 60 + parseInt(match[2], 10)
  }

  function solarPhase(shortLabel) {
    if (!solarTimesValid) {
      if (hour >= 5 && hour < 8) return shortLabel ? "Dawn" : "Dawn over the mesa"
      if (hour >= 8 && hour < 17) return "High desert day"
      if (hour >= 17 && hour < 20) return "Golden hour"
      return "Desert night"
    }
    if (currentMinutes >= sunriseMinutes - 60 && currentMinutes < sunriseMinutes)
      return "Blue hour"
    if (currentMinutes >= sunriseMinutes && currentMinutes < sunriseMinutes + 90)
      return shortLabel ? "Desert dawn" : "Sunrise over the mesa"
    if (currentMinutes >= sunsetMinutes - 90 && currentMinutes < sunsetMinutes)
      return "Golden hour"
    if (currentMinutes >= sunsetMinutes && currentMinutes < sunsetMinutes + 60)
      return "Adobe afterglow"
    if (sunUp) return "High desert day"
    return "Desert night"
  }

  function iconForCode(code, isNight) {
    var c = parseInt(String(code || "0"), 10)
    if (c === 113) return isNight ? "" : ""
    if (c === 116) return isNight ? "" : ""
    if (c === 119 || c === 122) return ""
    if (c === 143 || c === 248 || c === 260) return isNight ? "" : ""
    if ([176, 263, 353].indexOf(c) >= 0) return isNight ? "" : ""
    if ([179, 227, 230, 323, 326, 368].indexOf(c) >= 0) return isNight ? "" : ""
    if ([200, 386, 389, 392, 395].indexOf(c) >= 0) return ""
    if ([266, 293, 296, 299, 302, 305, 308, 356, 359].indexOf(c) >= 0) return ""
    if ([329, 332, 335, 338, 371].indexOf(c) >= 0) return ""
    return ""
  }

  function dayIcon(day) {
    if (!day || !day.hourly || !day.hourly.length) return "◌"
    return iconForCode(day.hourly[Math.floor(day.hourly.length / 2)].weatherCode, false)
  }
  function dayName(dateString, index) {
    if (index === 0) return "TODAY"
    return Qt.formatDate(new Date(dateString + "T12:00:00"), "ddd").toUpperCase()
  }
  function highFor(day) {
    if (!day) return "—"
    return String(imperial ? day.maxtempF : day.maxtempC) + "°"
  }
  function lowFor(day) {
    if (!day) return "—"
    return String(imperial ? day.mintempF : day.mintempC) + "°"
  }

  function refresh() {
    if (!forecastProc.running) {
      errorText = ""
      forecastProc.running = true
    }
  }
  function open() { controller.show(); refresh() }
  function openFromHotkey() { open() }
  function close() { controller.hide() }
  function toggle() { opened ? close() : open() }
  function switchPanel(direction) {
    if (bar && typeof bar.switchPanelFrom === "function")
      return bar.switchPanelFrom(barIdentity, direction)
    return false
  }

  Component.onDestruction: {
    if (forecastProc.running) forecastProc.running = false
  }

  Process {
    id: forecastProc
    command: ["/usr/bin/curl", "-fsS", "--max-time", "10", "--max-filesize", "200000",
      "https://wttr.in/?format=j1"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var raw = String(text || "").trim()
        if (!raw) {
          root.errorText = "The desert wind swallowed the forecast. Try refresh."
          return
        }
        try {
          root.report = JSON.parse(raw)
          root.errorText = ""
        } catch (e) {
          root.errorText = "Forecast data arrived in an unreadable form."
        }
      }
    }
  }

  Timer {
    interval: 15 * 60 * 1000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: root.refresh()
  }
  Timer {
    interval: 60 * 1000
    running: true
    repeat: true
    onTriggered: root.now = new Date()
  }

  KeyboardPanel {
    id: panel
    anchorItem: root.anchorItem
    owner: root.barIdentity
    bar: root.bar
    open: root.opened
    centerOnBar: true
    focusTarget: keyCatcher
    contentWidth: panel.fittedContentWidth(Style.space(540))
    contentHeight: panel.fittedContentHeight(contentColumn.implicitHeight)

    PanelKeyCatcher {
      id: keyCatcher
      anchors.fill: parent
      onCloseRequested: root.close()
      onTabRequested: function(direction) { root.switchPanel(direction) }

      Flickable {
        anchors.fill: parent
        contentWidth: width
        contentHeight: contentColumn.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
          id: contentColumn
          width: parent.width
          spacing: Style.space(16)

          Rectangle {
            width: parent.width
            height: Style.space(3)
            radius: height / 2
            gradient: Gradient {
              orientation: Gradient.Horizontal
              GradientStop { position: 0; color: root.turquoise }
              GradientStop { position: 0.52; color: root.sand }
              GradientStop { position: 1; color: root.adobe }
            }
          }

          Row {
            width: parent.width
            Column {
              width: parent.width - phaseBadge.width
              spacing: Style.space(3)
              Text {
                text: "DESERT RHYTHM"
                textFormat: Text.PlainText
                color: root.turquoise
                font.family: root.bar.fontFamily
                font.pixelSize: Style.font.caption
                font.bold: true
                font.letterSpacing: 2.2
              }
              Text {
                text: root.location.toUpperCase()
                textFormat: Text.PlainText
                color: root.mutedSand
                font.family: root.bar.fontFamily
                font.pixelSize: Style.font.bodySmall
                font.letterSpacing: 1
              }
            }
            Rectangle {
              id: phaseBadge
              width: phaseText.implicitWidth + Style.space(18)
              height: phaseText.implicitHeight + Style.space(8)
              radius: height / 2
              color: root.withAlpha(root.adobe, 0.18)
              border.width: 1
              border.color: root.withAlpha(root.adobe, 0.55)
              Text {
                id: phaseText
                anchors.centerIn: parent
                text: root.phase
                textFormat: Text.PlainText
                color: root.sand
                font.family: root.bar.fontFamily
                font.pixelSize: Style.font.caption
              }
            }
          }

          Row {
            width: parent.width
            spacing: Style.space(18)
            Text {
              width: Style.space(88)
              anchors.verticalCenter: parent.verticalCenter
              text: root.icon
              textFormat: Text.PlainText
              color: root.adobe
              font.family: root.bar.fontFamily
              font.pixelSize: 68
              horizontalAlignment: Text.AlignHCenter
            }
            Column {
              anchors.verticalCenter: parent.verticalCenter
              spacing: Style.space(2)
              Row {
                Text {
                  text: root.temperature || "—"
                  textFormat: Text.PlainText
                  color: root.sand
                  font.family: root.bar.fontFamily
                  font.pixelSize: 60
                  font.bold: true
                }
                Text {
                  text: root.temperature ? "°" + (root.imperial ? "F" : "C") : ""
                  textFormat: Text.PlainText
                  color: root.mutedSand
                  font.family: root.bar.fontFamily
                  font.pixelSize: Style.font.display
                  anchors.top: parent.top
                  anchors.topMargin: Style.space(8)
                }
              }
              Text {
                text: root.condition.toUpperCase()
                textFormat: Text.PlainText
                color: root.turquoise
                font.family: root.bar.fontFamily
                font.pixelSize: Style.font.body
                font.letterSpacing: 1.2
              }
            }
            Item { width: Style.space(8); height: 1 }
            Column {
              anchors.verticalCenter: parent.verticalCenter
              spacing: Style.space(8)
              Text {
                text: "MOON  " + root.moonPhase.toUpperCase()
                textFormat: Text.PlainText
                color: root.mutedSand
                font.family: root.bar.fontFamily
                font.pixelSize: Style.font.bodySmall
              }
              Text {
                text: "RISE  " + root.moonrise + "  ·  SET  " + root.moonset
                textFormat: Text.PlainText
                color: root.mutedSand
                font.family: root.bar.fontFamily
                font.pixelSize: Style.font.bodySmall
              }
            }
          }

          SolarArc {
            width: parent.width
            sunrise: root.sunrise
            sunset: root.sunset
            moonrise: root.moonrise
            moonset: root.moonset
            moonPhase: root.moonPhase
            moonIllumination: root.moonIllumination
            now: root.now
            sand: root.sand
            mutedSand: root.mutedSand
            turquoise: root.turquoise
            adobe: root.adobe
            sky: root.cardFill
          }

          Row {
            width: parent.width
            spacing: Style.space(10)
            Repeater {
              model: [
                { title: "FEELS", value: root.feelsLike, accent: root.adobe },
                { title: "WIND", value: root.wind, accent: root.turquoise },
                { title: "HUMIDITY", value: root.humidity, accent: root.sand }
              ]
              Rectangle {
                required property var modelData
                width: (contentColumn.width - Style.space(20)) / 3
                height: Style.space(62)
                radius: Style.cornerRadius
                color: root.withAlpha(root.cardFill, 0.82)
                border.width: 1
                border.color: root.withAlpha(modelData.accent, 0.32)
                Column {
                  anchors.centerIn: parent
                  spacing: Style.space(4)
                  Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: modelData.title
                    textFormat: Text.PlainText
                    color: root.mutedSand
                    font.family: root.bar.fontFamily
                    font.pixelSize: Style.font.caption
                    font.letterSpacing: 1.4
                  }
                  Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: modelData.value
                    textFormat: Text.PlainText
                    color: root.sand
                    font.family: root.bar.fontFamily
                    font.pixelSize: Style.font.title
                    font.bold: true
                  }
                }
              }
            }
          }

          Rectangle {
            width: parent.width
            height: 1
            color: root.turquoise
            opacity: 0.22
          }

          Row {
            width: parent.width
            spacing: Style.space(10)
            Repeater {
              model: root.days
              Rectangle {
                required property var modelData
                required property int index
                width: (contentColumn.width - Style.space(20)) / 3
                height: Style.space(92)
                radius: Style.cornerRadius
                color: index === 0 ? root.withAlpha(root.adobe, 0.12) : "transparent"
                Row {
                  anchors.centerIn: parent
                  spacing: Style.space(10)
                  Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.dayIcon(modelData)
                    textFormat: Text.PlainText
                    color: index === 0 ? root.adobe : root.turquoise
                    font.family: root.bar.fontFamily
                    font.pixelSize: Style.font.display
                  }
                  Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Style.space(4)
                    Text {
                      text: root.dayName(modelData.date, index)
                      textFormat: Text.PlainText
                      color: root.mutedSand
                      font.family: root.bar.fontFamily
                      font.pixelSize: Style.font.caption
                      font.letterSpacing: 1.2
                    }
                    Row {
                      spacing: Style.space(7)
                      Text {
                        text: root.highFor(modelData)
                        textFormat: Text.PlainText
                        color: root.sand
                        font.family: root.bar.fontFamily
                        font.pixelSize: Style.font.body
                        font.bold: true
                      }
                      Text {
                        text: root.lowFor(modelData)
                        textFormat: Text.PlainText
                        color: root.mutedSand
                        font.family: root.bar.fontFamily
                        font.pixelSize: Style.font.body
                      }
                    }
                  }
                }
              }
            }
          }

          Text {
            visible: root.errorText !== ""
            width: parent.width
            text: root.errorText
            textFormat: Text.PlainText
            color: root.adobe
            font.family: root.bar.fontFamily
            font.pixelSize: Style.font.bodySmall
            font.italic: true
            horizontalAlignment: Text.AlignHCenter
          }
          Text {
            width: parent.width
            text: "LEFT: DETAILS   ·   MIDDLE: REFRESH   ·   RIGHT: NIGHT LIGHT"
            textFormat: Text.PlainText
            color: root.mutedSand
            opacity: 0.65
            font.family: root.bar.fontFamily
            font.pixelSize: Style.font.caption
            font.letterSpacing: 1
            horizontalAlignment: Text.AlignHCenter
          }
        }
      }
    }
  }
}
