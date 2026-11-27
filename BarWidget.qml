import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui
import "Model.js" as Model

// Dimland's bar icon: the display glyph, brighter or dimmer with the screen
// count — and the host for the details panel that carries the brightness and
// extra-dimming sliders.
//
// Left click opens the panel; the wheel adjusts brightness, and past the
// backlight floor keeps darkening through dimland.
BarWidget {
  id: root
  moduleName: "nazk2.dimland"

  // ---- Panel lifecycle. Shape contract for shell summon/hide/toggle
  //      routing: Bar.findPanelWidget requires open/close/opened on the
  //      bar-widget root.
  readonly property bool opened: panelLoader.item ? panelLoader.item.opened === true : false
  readonly property bool popoutSwitchClosing: panelLoader.item ? panelLoader.item.popoutSwitchClosing === true : false

  function open() {
    if (panelLoader.item) panelLoader.item.open()
  }

  function close() {
    if (panelLoader.item) panelLoader.item.close()
  }

  function togglePanel() {
    if (panelLoader.item) panelLoader.item.toggle()
  }

  function closeForPopoutSwitch() {
    if (panelLoader.item) panelLoader.item.closeForPopoutSwitch()
  }

  function injectPanel() {
    var target = panelLoader.item
    if (!target) return
    if ("bar" in target) target.bar = root.bar
    if ("settings" in target) target.settings = root.settings
    if ("anchorItem" in target) target.anchorItem = button
    if ("hostWidget" in target) target.hostWidget = root
  }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  onBarChanged: injectPanel()
  onSettingsChanged: injectPanel()

  Loader {
    id: panelLoader
    active: true
    source: Qt.resolvedUrl("Panel.qml")
    visible: false
    onLoaded: {
      root.injectPanel()
      Qt.callLater(root.injectPanel)
    }
  }

  ShellIpc {
    target: "nazk2.dimland"

    function brightness(percent: string): string {
      var item = panelLoader.item
      return item && item.brightnessIpc ? item.brightnessIpc(percent) : "unavailable"
    }
    function dim(percent: string): string {
      var item = panelLoader.item
      if (!item || !item.setDim) return "unavailable"
      item.setDim(Number(percent))
      return "dim " + Math.round(item.dimPercent)
    }
    function state(): string {
      var item = panelLoader.item
      return item && item.stateIpc ? item.stateIpc() : "{}"
    }
    function open(): void { root.open() }
    function close(): void { root.close() }
    function show(): void { root.open() }
    function hide(): void { root.close() }
    function toggle(): void { root.togglePanel() }
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: Quickshell.screens.length > 1 ? "󰍺" : "󰍹"
    onPressed: function(b) { root.togglePanel() }
    onWheelMoved: function(delta) {
      var item = panelLoader.item
      if (!item || !item.brightnessAvailable) return
      var wheel = Util.wheelSteps(item.wheelAccumulator, delta)
      item.wheelAccumulator = wheel.remainder
      if (wheel.steps === 0) return
      // Past the backlight floor, scrolling down keeps darkening through
      // dimland; scrolling up un-dims first, then brightness resumes.
      if (item.dimAvailable && delta < 0
          && Model.clampBrightness(item.brightnessPercent + wheel.steps * 5) <= 1) {
        item.setDim(item.dimPercent + 10)
        return
      }
      if (item.dimAvailable && delta > 0 && item.dimPercent > 0) {
        item.setDim(item.dimPercent - 10)
        return
      }
      item.setBrightness(item.brightnessPercent + wheel.steps * 5)
      item.showBrightnessOsd(item.brightnessPercent)
    }
  }
}
