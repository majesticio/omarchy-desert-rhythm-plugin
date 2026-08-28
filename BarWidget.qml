import QtQuick
import Quickshell
import qs.Commons
import qs.Ui

// A quiet, time-aware companion for the Santa Fe theme.
//
// Left click:   open the existing Omarchy weather panel
// Middle click: toggle Omarchy night light
// Right click:  cycle the active theme wallpaper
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
    if (hour >= 5 && hour < 8) return "◐"
    if (hour >= 8 && hour < 17) return "☀"
    if (hour >= 17 && hour < 20) return "◑"
    return "☾"
  }

  readonly property string hint: "Open weather · middle: night light · right: wallpaper"

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  SystemClock {
    id: clock
    precision: SystemClock.Minutes
    onDateChanged: root.now = date
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.glyph + "  " + root.phase
    active: root.phase === "Golden hour"
    horizontalMargin: 9
    tooltipText: root.hint

    onPressed: function(b) {
      if (!root.bar) return
      if (b === Qt.LeftButton)
        root.bar.run("omarchy-shell shell toggle omarchy.weather")
      else if (b === Qt.MiddleButton)
        root.bar.run("omarchy toggle nightlight")
      else if (b === Qt.RightButton)
        root.bar.run("omarchy theme bg next")
    }
  }
}
