import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Commons

// Dimland's extra-dimming overlay: a click-through black layer-shell surface
// on every screen, darkening whatever the backlight shows below its floor.
// Replaces the external dimland binary — the plugin is self-contained QML.
//
// level is the black opacity as a fraction (0 = off, 0.05–0.90 from the
// panel's percent slider). The windows stay mapped across level changes and
// only unmap when dimming is fully off, so a slider drag never churns
// surfaces; within the Overlay layer, freshly opened panels and popups map
// above this layer and stay undimmed and usable.
Item {
  id: root

  property real level: 0
  readonly property bool active: level > 0

  Variants {
    model: Quickshell.screens

    delegate: Component {
      PanelWindow {
        required property var modelData

        screen: modelData
        visible: root.active
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "nazk2-dimland-dim"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        // No input region at all: pointer and keyboard pass through to the
        // windows below, dimming never blocks a click or keystroke.
        mask: Region {}

        Rectangle {
          anchors.fill: parent
          color: "black"
          opacity: root.level
          Behavior on opacity {
            NumberAnimation {
              duration: Style.duration(150)
              easing.type: Easing.OutCubic
            }
          }
        }
      }
    }
  }
}
