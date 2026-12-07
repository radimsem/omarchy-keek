pragma ComponentBehavior: Bound

import QtQuick
import qs.Commons
import qs.Commons as Commons
import "../lib/Model.js" as Model

Rectangle {
  id: card

  required property var modelData
  property bool inert: false
  property var shownBinds: null
  property bool onKeek: false
  property real now: Date.now()
  property string fontFamily: Style.font.family
  property color textColor
  property color muted
  property color keyEdge
  property bool confirming: false
  property string failure: ""

  signal clicked(int n)
  signal closeRequested()
  signal stopRequested()
  signal keepRequested()

  readonly property bool needs: modelData.state === "needs_you"
  readonly property var ticks: Model.ticks(modelData.checks, modelData.state)
  // The confirm and a failure line take the card's place, so the row stops taking clicks.
  readonly property bool asking: confirming || failure !== ""
  // During a Takeover the row dims and takes no clicks, but its close button still works.
  readonly property real dim: inert ? 0.45 : 1

  implicitHeight: asking ? askBlock.implicitHeight : rowColumn.implicitHeight + Style.space(24)
  radius: Style.space(6)
  color: asking ? Util.alpha(card.textColor, 0.08)
    : Util.alpha(card.textColor, (rowMouse.containsMouse && !card.inert ? 0.08 : (needs ? 0.06 : 0.03)) * card.dim)
  border.width: 1
  border.color: asking ? Commons.Color.popups.border
    : (needs ? Util.alpha("#fba35e", card.dim) : Util.alpha(Commons.Color.popups.border, 0.35 * card.dim))

  Accessible.role: asking ? Accessible.Grouping : Accessible.Button
  Accessible.name: confirming ? Model.confirmTitle(modelData.project) : (asking ? card.failure : "Show " + modelData.project)
  Accessible.onPressAction: if (!card.inert && !card.asking) card.clicked(modelData.n)

  Column {
    id: rowColumn
    visible: !card.asking
    opacity: card.dim
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    anchors.leftMargin: Style.space(14)
    anchors.rightMargin: Style.space(52)
    spacing: Style.space(9)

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
        fill: card.modelData.color
        stroke: "#ffffff"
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

      // keek publishes no end time, so an ended session shows no clock.
      Text {
        id: elapsedText
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        text: card.modelData.state === "ended" ? "" : Model.elapsed(card.modelData.openedAt, card.now)
        textFormat: Text.PlainText
        color: card.textColor
        font.family: card.fontFamily
        font.pixelSize: Style.font.body
        font.bold: true
      }
    }

    Row {
      width: parent.width
      spacing: Style.space(8)

      Text {
        id: needsLabel
        visible: card.needs
        text: "Needs you"
        textFormat: Text.PlainText
        color: "#fba35e"
        font.family: card.fontFamily
        font.pixelSize: Style.font.body
        font.bold: true
      }

      Text {
        width: parent.width - (needsLabel.visible ? needsLabel.width + parent.spacing : 0)
        text: card.modelData.detail
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: card.needs ? card.textColor : card.muted
        font.family: card.fontFamily
        font.pixelSize: Style.font.body
      }
    }

    Item {
      width: parent.width
      implicitHeight: Math.max(marks.implicitHeight, rowKeys.implicitHeight, focusPill.implicitHeight)

      Row {
        id: marks
        visible: card.modelData.checks.length > 0
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        spacing: Style.space(10)

        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: Model.checksMarked(card.modelData.checks) + " of " + card.modelData.checks.length
          textFormat: Text.PlainText
          color: card.textColor
          font.family: card.fontFamily
          font.pixelSize: Style.font.body
          font.bold: true
        }

        Row {
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(4)
          Accessible.role: Accessible.Graphic
          Accessible.name: Model.checksMarked(card.modelData.checks) + " of " + card.modelData.checks.length + " Checks marked"

          Repeater {
            model: card.ticks

            Rectangle {
              required property var modelData
              readonly property color markColor: modelData.mark === "p" ? "#a9c972"
                : modelData.mark === "f" ? "#ff8e7c"
                : modelData.mark === "s" ? "#ebcf70" : card.keyEdge
              width: Style.space(10)
              height: width
              radius: Style.space(2)
              color: modelData.mark === "p" || modelData.mark === "f" ? markColor : "transparent"
              border.width: 1
              border.color: markColor

              Rectangle {
                visible: parent.modelData.current
                anchors.centerIn: parent
                width: Style.spaceReal(3.2)
                height: width
                radius: width / 2
                color: "#77baf3"
              }
            }
          }
        }
      }

      Row {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: Style.space(10)

        Rectangle {
          id: focusPill
          visible: card.modelData.inFocus
          anchors.verticalCenter: parent.verticalCenter
          implicitWidth: focusText.implicitWidth + Style.space(14)
          implicitHeight: focusText.implicitHeight + Style.space(2)
          width: implicitWidth
          height: implicitHeight
          radius: height / 2
          color: "transparent"
          border.width: 1
          border.color: Qt.rgba(119 / 255, 186 / 255, 243 / 255, 0.65)

          Text {
            id: focusText
            anchors.centerIn: parent
            text: "in focus"
            textFormat: Text.PlainText
            color: "#bcdcff"
            font.family: card.fontFamily
            font.pixelSize: Style.font.bodySmall
          }
        }

        Row {
          id: rowKeys
          visible: Model.rowShowsKey(card.shownBinds, card.modelData.n, card.onKeek)
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(4)

          KeekKeyCap {
            label: "Super"
            edge: card.keyEdge
            textColor: card.muted
            fontFamily: card.fontFamily
          }
          KeekKeyCap {
            label: "Ctrl"
            edge: card.keyEdge
            textColor: card.muted
            fontFamily: card.fontFamily
          }
          KeekKeyCap {
            label: "Alt"
            edge: card.keyEdge
            textColor: card.muted
            fontFamily: card.fontFamily
          }
          KeekKeyCap {
            label: String(card.modelData.n)
            edge: card.keyEdge
            textColor: card.muted
            fontFamily: card.fontFamily
          }
        }
      }
    }
  }

  MouseArea {
    id: rowMouse
    anchors.fill: parent
    enabled: !card.inert && !card.asking
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: card.clicked(card.modelData.n)
  }

  // Anchors reach only siblings, so the button centres on the first row by position.
  KeekCloseButton {
    visible: card.modelData.id !== "" && !card.asking
    anchors.right: parent.right
    anchors.rightMargin: Style.space(8)
    y: rowColumn.y + firstRow.y + (firstRow.height - height) / 2
    textColor: card.textColor
    name: Model.closeLabel(card.modelData)
    onActivated: card.closeRequested()
  }

  Column {
    id: askBlock
    visible: card.asking
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.top: parent.top
    padding: Style.space(14)
    spacing: Style.space(12)

    Text {
      visible: card.confirming && card.failure === ""
      width: parent.width - parent.leftPadding - parent.rightPadding
      text: Model.confirmTitle(card.modelData.project)
      textFormat: Text.PlainText
      elide: Text.ElideRight
      color: card.textColor
      font.family: card.fontFamily
      font.pixelSize: Style.font.subtitle
      font.bold: true
    }

    Text {
      width: parent.width - parent.leftPadding - parent.rightPadding
      text: card.failure !== "" ? card.failure : Model.confirmBody(card.modelData.state)
      textFormat: Text.PlainText
      wrapMode: Text.Wrap
      lineHeightMode: Text.FixedHeight
      lineHeight: Style.space(18)
      color: card.textColor
      font.family: card.fontFamily
      font.pixelSize: Style.font.body
    }

    Row {
      visible: card.confirming && card.failure === ""
      anchors.right: parent.right
      anchors.rightMargin: parent.rightPadding
      spacing: Style.space(8)

      Rectangle {
        implicitWidth: keepText.implicitWidth + Style.space(28)
        implicitHeight: Style.space(36)
        radius: Style.space(8)
        color: Util.alpha(card.textColor, keepMouse.containsMouse ? 0.10 : 0.04)
        border.width: 1
        border.color: Util.alpha(card.textColor, 0.4)
        Accessible.role: Accessible.Button
        Accessible.name: keepText.text
        Accessible.onPressAction: card.keepRequested()

        Text {
          id: keepText
          anchors.centerIn: parent
          text: "Keep running"
          textFormat: Text.PlainText
          color: card.textColor
          font.family: card.fontFamily
          font.pixelSize: Style.font.body
          font.bold: true
        }

        MouseArea {
          id: keepMouse
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: card.keepRequested()
        }
      }

      Rectangle {
        implicitWidth: stopText.implicitWidth + Style.space(28)
        implicitHeight: Style.space(36)
        radius: Style.space(8)
        color: stopMouse.containsMouse ? Qt.lighter(card.textColor, 1.06) : card.textColor
        Accessible.role: Accessible.Button
        Accessible.name: stopText.text
        Accessible.onPressAction: card.stopRequested()

        Text {
          id: stopText
          anchors.centerIn: parent
          text: "Stop session"
          textFormat: Text.PlainText
          color: "#0f2d42"
          font.family: card.fontFamily
          font.pixelSize: Style.font.body
          font.bold: true
        }

        MouseArea {
          id: stopMouse
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: card.stopRequested()
        }
      }
    }
  }
}
