import QtQuick

Item {
  id: root

  property string sunrise: "—"
  property string sunset: "—"
  property string moonrise: "—"
  property string moonset: "—"
  property string moonPhase: "Moon"
  property string moonIllumination: "—"
  property date now: new Date()

  property color sand: "#f2dfc8"
  property color mutedSand: "#ad9d8f"
  property color turquoise: "#55aaa6"
  property color adobe: "#c8784f"
  property color sky: "#17191f"

  readonly property int nowMinutes: now.getHours() * 60 + now.getMinutes()
  readonly property int sunriseMinutes: parseTime(sunrise)
  readonly property int sunsetMinutes: parseTime(sunset)
  readonly property int moonriseMinutes: parseTime(moonrise)
  readonly property int moonsetMinutes: parseTime(moonset)
  readonly property bool solarTimesValid: sunriseMinutes >= 0 && sunsetMinutes > sunriseMinutes
  readonly property bool moonTimesValid: moonriseMinutes >= 0 && moonsetMinutes >= 0
  readonly property bool daylight: solarTimesValid
    ? nowMinutes >= sunriseMinutes && nowMinutes < sunsetMinutes
    : now.getHours() >= 6 && now.getHours() < 20
  readonly property bool moonAbove: moonTimesValid
    ? withinWindow(nowMinutes, moonriseMinutes, moonsetMinutes) : !daylight
  readonly property bool orbVisible: daylight || moonAbove
  readonly property real journey: {
    if (!solarTimesValid) return Math.max(0, Math.min(1, (nowMinutes - 360) / 840))
    if (daylight)
      return Math.max(0, Math.min(1, (nowMinutes - sunriseMinutes) / (sunsetMinutes - sunriseMinutes)))
    if (moonTimesValid && moonAbove)
      return windowProgress(nowMinutes, moonriseMinutes, moonsetMinutes)
    var nightLength = (1440 - sunsetMinutes) + sunriseMinutes
    var elapsed = nowMinutes >= sunsetMinutes
      ? nowMinutes - sunsetMinutes
      : (1440 - sunsetMinutes) + nowMinutes
    return Math.max(0, Math.min(1, elapsed / nightLength))
  }

  implicitHeight: 138

  function parseTime(value) {
    var match = String(value || "").match(/(\d{1,2}):(\d{2})\s*(AM|PM)/i)
    if (!match) return -1
    var hour = parseInt(match[1], 10) % 12
    if (match[3].toUpperCase() === "PM") hour += 12
    return hour * 60 + parseInt(match[2], 10)
  }

  function withAlpha(colorValue, opacityValue) {
    return Qt.rgba(colorValue.r, colorValue.g, colorValue.b, opacityValue)
  }

  function withinWindow(value, start, end) {
    if (start === end) return false
    return end > start ? value >= start && value < end : value >= start || value < end
  }

  function windowProgress(value, start, end) {
    var length = end > start ? end - start : (1440 - start) + end
    var elapsed = value >= start ? value - start : (1440 - start) + value
    return Math.max(0, Math.min(1, elapsed / Math.max(1, length)))
  }

  onSunriseChanged: canvas.requestPaint()
  onSunsetChanged: canvas.requestPaint()
  onMoonriseChanged: canvas.requestPaint()
  onMoonsetChanged: canvas.requestPaint()
  onNowChanged: canvas.requestPaint()
  onDaylightChanged: canvas.requestPaint()
  onJourneyChanged: canvas.requestPaint()
  onMoonAboveChanged: canvas.requestPaint()
  onWidthChanged: canvas.requestPaint()

  Canvas {
    id: canvas
    width: parent.width
    height: 104

    onPaint: {
      var ctx = getContext("2d")
      var w = width
      var h = height
      var horizonY = h - 18
      var radius = Math.min(w * 0.42, 210)
      var centerX = w / 2
      var angle = Math.PI + root.journey * Math.PI
      var orbX = centerX + Math.cos(angle) * radius
      var orbY = horizonY + Math.sin(angle) * (radius * 0.38)

      ctx.clearRect(0, 0, w, h)

      var skyGradient = ctx.createLinearGradient(0, 0, w, 0)
      if (root.daylight) {
        skyGradient.addColorStop(0, root.withAlpha(root.turquoise, 0.05))
        skyGradient.addColorStop(0.55, root.withAlpha(root.sand, 0.025))
        skyGradient.addColorStop(1, root.withAlpha(root.adobe, 0.08))
      } else {
        skyGradient.addColorStop(0, root.withAlpha(root.turquoise, 0.035))
        skyGradient.addColorStop(1, root.withAlpha(root.sky, 0.02))
      }
      ctx.fillStyle = skyGradient
      ctx.fillRect(0, 0, w, h)

      if (!root.daylight) {
        var stars = [[0.08, 0.22, 1.2], [0.17, 0.48, 0.8], [0.28, 0.17, 1.0],
          [0.41, 0.36, 0.7], [0.61, 0.18, 1.1], [0.74, 0.43, 0.8],
          [0.86, 0.20, 1.0], [0.93, 0.52, 0.7]]
        ctx.fillStyle = root.withAlpha(root.sand, 0.72)
        for (var i = 0; i < stars.length; i++) {
          ctx.beginPath()
          ctx.arc(stars[i][0] * w, stars[i][1] * h, stars[i][2], 0, Math.PI * 2)
          ctx.fill()
        }
      }

      ctx.beginPath()
      ctx.strokeStyle = root.withAlpha(root.daylight ? root.adobe : root.turquoise, 0.42)
      ctx.lineWidth = 1.5
      ctx.arc(centerX, horizonY, radius, Math.PI, Math.PI * 2)
      ctx.stroke()

      ctx.beginPath()
      ctx.moveTo(0, horizonY)
      ctx.lineTo(w * 0.12, horizonY - 5)
      ctx.lineTo(w * 0.22, horizonY - 2)
      ctx.lineTo(w * 0.34, horizonY - 12)
      ctx.lineTo(w * 0.47, horizonY - 3)
      ctx.lineTo(w * 0.62, horizonY - 8)
      ctx.lineTo(w * 0.76, horizonY - 1)
      ctx.lineTo(w * 0.88, horizonY - 6)
      ctx.lineTo(w, horizonY)
      ctx.lineTo(w, h)
      ctx.lineTo(0, h)
      ctx.closePath()
      ctx.fillStyle = root.withAlpha(root.adobe, root.daylight ? 0.22 : 0.12)
      ctx.fill()

      if (root.orbVisible) {
        ctx.save()
        ctx.shadowColor = root.daylight ? root.adobe : root.turquoise
        ctx.shadowBlur = 16
        ctx.beginPath()
        ctx.arc(orbX, orbY, root.daylight ? 8 : 9, 0, Math.PI * 2)
        ctx.fillStyle = root.daylight ? root.sand : root.mutedSand
        ctx.fill()
        ctx.restore()

        if (!root.daylight) {
          ctx.beginPath()
          ctx.arc(orbX + 4, orbY - 2, 8, 0, Math.PI * 2)
          ctx.fillStyle = root.sky
          ctx.fill()
        } else {
          ctx.strokeStyle = root.withAlpha(root.adobe, 0.78)
          ctx.lineWidth = 1
          for (var ray = 0; ray < 8; ray++) {
            var rayAngle = ray * Math.PI / 4
            ctx.beginPath()
            ctx.moveTo(orbX + Math.cos(rayAngle) * 11, orbY + Math.sin(rayAngle) * 11)
            ctx.lineTo(orbX + Math.cos(rayAngle) * 15, orbY + Math.sin(rayAngle) * 15)
            ctx.stroke()
          }
        }
      }
    }
  }

  Row {
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.bottom: parent.bottom

    Text {
      width: parent.width / 3
      text: "☀  " + root.sunrise
      textFormat: Text.PlainText
      color: root.mutedSand
      font.pixelSize: 11
      horizontalAlignment: Text.AlignLeft
    }
    Text {
      width: parent.width / 3
      text: root.daylight
        ? "SUN ABOVE THE MESA"
        : (root.moonAbove
          ? "☾  " + root.moonPhase.toUpperCase() + "  ·  " + root.moonIllumination + "%"
          : "MOON BELOW THE HORIZON")
      textFormat: Text.PlainText
      color: root.daylight ? root.adobe : root.turquoise
      font.pixelSize: 10
      font.bold: true
      font.letterSpacing: 1.1
      horizontalAlignment: Text.AlignHCenter
    }
    Text {
      width: parent.width / 3
      text: root.sunset + "  ☀"
      textFormat: Text.PlainText
      color: root.mutedSand
      font.pixelSize: 11
      horizontalAlignment: Text.AlignRight
    }
  }
}
