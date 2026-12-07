pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import qs.Commons
import "../lib/Model.js" as Model

Item {
  id: card

  required property var modelData
  property real now: Date.now()
  property string fontFamily: Style.font.family
  property color textColor
  property color muted
  property string failure: ""

  signal cancelRequested()

  implicitHeight: rowColumn.implicitHeight + Style.space(24)

  Accessible.role: Accessible.Grouping
  Accessible.name: modelData.project + ", " + Model.WAITING_TITLE

  // Rectangle draws no dashes, so the outline is a stroked path.
  Shape {
    anchors.fill: parent
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
      strokeColor: Util.alpha(card.textColor, 0.4)
      strokeWidth: 1
      strokeStyle: ShapePath.DashLine
      dashPattern: [4, 4]
      fillColor: "transparent"

      PathRectangle {
        x: 0.5
        y: 0.5
        width: card.width - 1
        height: card.height - 1
        radius: Style.space(6)
      }
    }
  }

  Column {
    id: rowColumn
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    anchors.leftMargin: Style.space(14)
    anchors.rightMargin: Style.space(52)
    spacing: Style.space(8)

    Item {
      id: firstRow
      width: parent.width
      implicitHeight: Math.max(project.implicitHeight, elapsedText.implicitHeight)

      KeekGlyph {
        id: rowGlyph
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: Style.space(12)
        height: Style.space(12)
        fill: "transparent"
        stroke: card.muted
        strokeWidth: 2.6
      }

      Text {
        id: project
        anchors.left: rowGlyph.right
        anchors.leftMargin: Style.space(10)
        anchors.verticalCenter: parent.verticalCenter
        text: card.modelData.project
        textFormat: Text.PlainText
        color: card.textColor
        font.family: card.fontFamily
        font.pixelSize: Style.font.subtitle
        font.bold: true
      }

      Text {
        anchors.left: project.right
        anchors.leftMargin: Style.space(10)
        anchors.right: elapsedText.left
        anchors.rightMargin: Style.space(10)
        anchors.verticalCenter: parent.verticalCenter
        text: card.modelData.branch
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: card.muted
        font.family: card.fontFamily
        font.pixelSize: Style.font.body
      }

      Text {
        id: elapsedText
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        text: Model.elapsed(card.modelData.waitingSince, card.now)
        textFormat: Text.PlainText
        color: card.textColor
        font.family: card.fontFamily
        font.pixelSize: Style.font.body
        font.bold: true
      }
    }

    Text {
      width: parent.width
      text: card.failure !== "" ? card.failure : Model.WAITING_DETAIL
      textFormat: Text.PlainText
      wrapMode: Text.Wrap
      color: card.failure !== "" ? card.textColor : card.muted
      font.family: card.fontFamily
      font.pixelSize: Style.font.body
    }
  }

  // Anchors reach only siblings, so the button centres on the first row by position.
  KeekCloseButton {
    anchors.right: parent.right
    anchors.rightMargin: Style.space(8)
    y: rowColumn.y + firstRow.y + (firstRow.height - height) / 2
    textColor: card.textColor
    name: Model.cancelLabel(card.modelData.project)
    onActivated: card.cancelRequested()
  }
}
