import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// On every screen at once: is it this one?
PanelWindow {
  id: chooser

  required property var modelData
  required property var host

  screen: modelData
  color: Util.alpha(Commons.Color.popups.background, 0.7)
  anchors { top: true; bottom: true; left: true; right: true }
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.namespace: "mg-systems-monitor-chooser"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

  component Words: Text {
    anchors.horizontalCenter: parent.horizontalCenter
    textFormat: Text.PlainText
    color: Commons.Color.popups.text
    font.family: Style.font.family
    font.pixelSize: Style.font.body
  }

  Rectangle {
    anchors.centerIn: parent
    width: column.width + Style.space(64)
    height: column.height + Style.space(48)
    radius: Style.cornerRadius
    color: Commons.Color.popups.background
    border.width: Math.max(1, Style.space(2))
    border.color: Commons.Color.popups.border

    Column {
      id: column
      anchors.centerIn: parent
      spacing: Style.space(14)
      focus: true
      Keys.onEscapePressed: chooser.host.choose(null)

      Words { text: chooser.host.strings.t("choose.title"); font { pixelSize: Style.font.heading; bold: true } }
      Words { text: [chooser.modelData.model, chooser.modelData.name].filter(Boolean).join("  ·  ") }
      Words { text: chooser.host.strings.t("choose.about"); color: Qt.darker(Commons.Color.popups.text, 1.4) }
      Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: Style.space(10)
        Button {
          text: chooser.host.strings.t("choose.use")
          bordered: true
          foreground: Commons.Color.popups.text
          onClicked: chooser.host.choose(chooser.modelData)
        }
        Button {
          text: chooser.host.strings.t("choose.cancel")
          foreground: Commons.Color.popups.text
          onClicked: chooser.host.choose(null)
        }
      }
    }
  }
}
