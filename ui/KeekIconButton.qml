import QtQuick
import QtQuick.Shapes
import qs.Commons

// A 32 px button that strokes one icon path drawn in a 14-unit box.
Rectangle {
  id: button

  property color textColor
  property string name
  property string path
  property real strokeWidth: 1.5

  signal activated()

  width: Style.space(32)
  height: width
  radius: Style.space(6)
  color: mouse.containsMouse ? Util.alpha(button.textColor, 0.10) : "transparent"

  Accessible.role: Accessible.Button
  Accessible.name: button.name
  Accessible.onPressAction: button.activated()

  Shape {
    anchors.centerIn: parent
    width: 14
    height: 14
    scale: Style.spaceReal(1)
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
      strokeColor: button.textColor
      strokeWidth: button.strokeWidth
      joinStyle: ShapePath.RoundJoin
      fillColor: "transparent"
      PathSvg { path: button.path }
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
