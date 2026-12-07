pragma ComponentBehavior: Bound

import QtQuick
import qs.Commons

Rectangle {
  id: cap

  property alias label: capText.text
  property color edge
  property color textColor
  property string fontFamily

  implicitWidth: capText.implicitWidth + Style.space(12)
  implicitHeight: capText.implicitHeight + Style.space(4)
  radius: Style.space(4)
  color: "transparent"
  border.width: 1
  border.color: cap.edge

  Text {
    id: capText
    anchors.centerIn: parent
    textFormat: Text.PlainText
    color: cap.textColor
    font.family: cap.fontFamily
    font.pixelSize: Style.font.body
  }
}
