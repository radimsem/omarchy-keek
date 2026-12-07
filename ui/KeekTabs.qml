pragma ComponentBehavior: Bound

import QtQuick
import qs.Commons
import qs.Commons as Commons

Rectangle {
  id: tabs

  // Each tab is {key, label}.
  property var model: []
  property string current: ""
  property string fontFamily: Style.font.family
  property color textColor
  property color muted

  signal selected(string key)

  implicitHeight: Style.space(32) + Style.space(3) * 2 + 2
  radius: Style.space(8)
  color: "transparent"
  border.width: 1
  border.color: Util.alpha(Commons.Color.popups.border, 0.35)

  Accessible.role: Accessible.PageTabList
  Accessible.name: "Sessions"

  Row {
    id: row
    anchors.fill: parent
    anchors.margins: Style.space(3) + 1
    spacing: Style.space(4)

    Repeater {
      model: tabs.model

      Rectangle {
        id: tab
        required property var modelData
        readonly property bool active: tabs.current === modelData.key

        width: (row.width - row.spacing * (tabs.model.length - 1)) / tabs.model.length
        height: row.height
        radius: Style.space(6)
        color: active ? Util.alpha(Commons.Color.popups.border, 0.12)
          : (mouse.containsMouse ? Util.alpha(tabs.textColor, 0.05) : "transparent")

        Accessible.role: Accessible.PageTab
        Accessible.name: modelData.label
        Accessible.selected: active
        Accessible.onPressAction: tabs.selected(modelData.key)

        Text {
          anchors.centerIn: parent
          text: tab.modelData.label
          textFormat: Text.PlainText
          color: tab.active ? tabs.textColor : tabs.muted
          font.family: tabs.fontFamily
          font.pixelSize: Style.font.body
          font.bold: tab.active
        }

        MouseArea {
          id: mouse
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: tab.active ? Qt.ArrowCursor : Qt.PointingHandCursor
          onClicked: tabs.selected(tab.modelData.key)
        }
      }
    }
  }
}
