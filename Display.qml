import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons

// The page over the whole screen, bar and all. Only the one shown is loaded.
PanelWindow {
  id: display

  required property var modelData
  required property var host

  // A window opened here comes before the page, or nobody would find it.
  readonly property var monitor: Hyprland.monitorFor(modelData)
  readonly property var workspace: monitor ? monitor.activeWorkspace : null
  readonly property bool taken: !!workspace && workspace.toplevels.values.length > 0

  screen: modelData
  color: Util.alpha(Commons.Color.popups.background, 1)
  anchors { top: true; bottom: true; left: true; right: true }
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.namespace: "mg-systems-monitor"
  WlrLayershell.layer: taken ? WlrLayer.Bottom : WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

  Loader {
    id: loader
    anchors.fill: parent
    source: display.host.pageUrl
  }

  Text {
    visible: loader.status === Loader.Null || loader.status === Loader.Error
    anchors.centerIn: parent
    textFormat: Text.PlainText
    text: display.host.page ? display.host.strings.t("broken").arg(display.host.page.name) : display.host.strings.t("none")
    color: Commons.Color.popups.text
    font.family: Style.font.family
    font.pixelSize: Style.font.heading
  }
}
