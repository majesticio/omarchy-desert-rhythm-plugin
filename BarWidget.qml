import QtQuick
import Quickshell
import qs.Commons
import qs.Ui

// A quiet, time-aware companion for the Santa Fe theme.
//
// Left click:   cycle the active theme wallpaper
// Middle click: toggle Omarchy night light
// Right click:  show the current Omarchy weather status
BarWidget {
  id: root
  moduleName: "majesticio.desert-rhythm"

  property date now: new Date()
  readonly property int hour: now.getHours()

  readonly property string phase: {
    if (hour >= 5 && hour < 8) return "Dawn"
    if (hour >= 8 && hour < 17) return "High desert day"
    if (hour >= 17 && hour < 20) return "Golden hour"
    return "Desert night"
  }

  readonly property string glyph: {
    if (hour >= 5 && hour < 8) return ""
    if (hour >= 8 && hour < 17) return ""
    if (hour >= 17 && hour < 20) return ""
    return ""
  }

  readonly property string hint: phase
    + " · left: wallpaper · middle: night light · right: weather"

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  SystemClock {
    id: clock
    precision: SystemClock.Minutes
    onDateChanged: root.now = date
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.glyph
    active: root.phase === "Golden hour"
    slotSize: Style.bar.statusSlot
    tooltipText: root.hint

    onPressed: function(b) {
      if (!root.bar) return
      if (b === Qt.LeftButton)
        root.bar.run("omarchy theme bg next")
      else if (b === Qt.MiddleButton)
        root.bar.run("omarchy toggle nightlight")
      else if (b === Qt.RightButton)
        root.bar.run("omarchy-notification-send \"$(omarchy-weather-status)\"")
    }
  }
}
