import QtQuick
import QtQuick.Shapes
import qs.Commons

Rectangle {
  id: button

  property color textColor
  property string name

  signal activated()

  readonly property real unit: Style.spaceReal(1)

  width: Style.space(32)
  height: width
  radius: Style.space(6)
  color: mouse.containsMouse ? Util.alpha(button.textColor, 0.10) : "transparent"

  Accessible.role: Accessible.Button
  Accessible.name: button.name
  Accessible.onPressAction: button.activated()

  Shape {
    anchors.centerIn: parent
    width: 12 * button.unit
    height: width
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
      strokeColor: button.textColor
      strokeWidth: 1.6 * button.unit
      capStyle: ShapePath.RoundCap
      fillColor: "transparent"
      startX: 2 * button.unit
      startY: 2 * button.unit
      PathLine { x: 10 * button.unit; y: 10 * button.unit }
      PathMove { x: 10 * button.unit; y: 2 * button.unit }
      PathLine { x: 2 * button.unit; y: 10 * button.unit }
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: button.activated()
  }
}
