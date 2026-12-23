pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import Quickshell
import qs.Commons

Rectangle {
  id: row

  property var entry: ({})
  property string verdictLabel: ""
  property string detail: ""
  property string fontFamily: Style.font.family
  property color textColor
  property color muted

  readonly property real unit: Style.spaceReal(1)
  readonly property color tone: entry.verdict === "pass" ? "#a9c972"
    : entry.verdict === "needs_fixes" ? "#ff8e7c"
    : entry.verdict === "partly_verified" ? "#ebcf70" : row.muted
  // The mark inside the ring, in the glyph's 16-unit box.
  readonly property string mark: entry.verdict === "pass" ? "M5 8.3 L7.2 10.4 L11 6"
    : entry.verdict === "needs_fixes" ? "M8 4.8 V8.6 M8 11 V11.1"
    : entry.verdict === "partly_verified" ? "M5 8 H11" : "M6.8 6 V10 M9.2 6 V10"
  // A 6.5-unit ring; Incomplete's is ten 2-unit dashes drawn as arcs, since
  // ShapePath's dash pattern renders nearly solid at this size.
  readonly property string ring: ringPath(entry.verdict === "incomplete" ? 10 : 1)

  function ringPath(dashes) {
    var r = 6.5
    var step = 2 * Math.PI / dashes
    var sweep = dashes === 1 ? Math.PI : step / 2
    var point = function(angle) { return (8 + r * Math.cos(angle)).toFixed(3) + " " + (8 + r * Math.sin(angle)).toFixed(3) }
    var path = ""
    for (var i = 0; i < dashes; i++) {
      var from = -Math.PI / 2 + i * step
      path += "M" + point(from) + " A6.5 6.5 0 0 1 " + point(from + sweep) + " "
      if (dashes === 1) path += "A6.5 6.5 0 0 1 " + point(from + 2 * sweep) + " "
    }
    return path
  }

  implicitHeight: Math.max(Style.space(48), text.implicitHeight + Style.space(12))
  radius: Style.space(6)
  color: Util.alpha(row.textColor, 0.03)

  Accessible.role: Accessible.Grouping
  Accessible.name: row.entry.project + ", " + row.verdictLabel + row.detail

  Item {
    id: glyph
    anchors.left: parent.left
    anchors.leftMargin: Style.space(10)
    anchors.verticalCenter: parent.verticalCenter
    width: 16 * row.unit
    height: width
    Accessible.role: Accessible.Graphic
    Accessible.name: row.verdictLabel

    Shape {
      width: 16
      height: 16
      scale: row.unit
      transformOrigin: Item.TopLeft
      preferredRendererType: Shape.CurveRenderer

      ShapePath {
        strokeColor: row.tone
        strokeWidth: 1.5
        capStyle: ShapePath.FlatCap
        fillColor: "transparent"
        PathSvg { path: row.ring }
      }

      ShapePath {
        strokeColor: row.tone
        strokeWidth: 1.6
        capStyle: ShapePath.RoundCap
        joinStyle: ShapePath.RoundJoin
        fillColor: "transparent"
        PathSvg { path: row.mark }
      }
    }
  }

  Column {
    id: text
    anchors.left: glyph.right
    anchors.leftMargin: Style.space(10)
    anchors.right: buttons.left
    anchors.rightMargin: Style.space(10)
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space(3)

    Row {
      width: parent.width
      spacing: Style.space(8)

      Text {
        id: project
        text: row.entry.project
        textFormat: Text.PlainText
        color: row.textColor
        font.family: row.fontFamily
        font.pixelSize: Style.font.body
        font.bold: true
      }

      Text {
        width: Math.max(0, parent.width - project.width - parent.spacing)
        text: row.entry.branch
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: row.muted
        font.family: row.fontFamily
        font.pixelSize: Style.font.body
      }
    }

    Row {
      width: parent.width

      Text {
        id: verdictText
        text: row.verdictLabel
        textFormat: Text.PlainText
        color: row.tone
        font.family: row.fontFamily
        font.pixelSize: Style.font.body
      }

      Text {
        width: Math.max(0, parent.width - verdictText.width)
        text: row.detail
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: row.muted
        font.family: row.fontFamily
        font.pixelSize: Style.font.body
      }
    }
  }

  Row {
    id: buttons
    spacing: Style.space(10)
    anchors.right: parent.right
    anchors.rightMargin: Style.space(6)
    anchors.verticalCenter: parent.verticalCenter

    // An unreadable session may have no video; its folder still opens.
    KeekIconButton {
      visible: !!row.entry.video
      textColor: row.textColor
      name: "Play the video of " + row.entry.project
      path: "M4 2.5 L11.5 7 L4 11.5 Z"
      onActivated: Quickshell.execDetached(["xdg-open", row.entry.video])
    }

    KeekIconButton {
      visible: !!row.entry.folder
      textColor: row.textColor
      name: "Open the Evidence folder of " + row.entry.project
      path: "M1.5 3.5 H5.5 L6.8 5 H12.5 V11.5 H1.5 Z"
      strokeWidth: 1.4
      onActivated: Quickshell.execDetached(["xdg-open", row.entry.folder])
    }
  }
}
