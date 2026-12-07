pragma ComponentBehavior: Bound

import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../lib/Model.js" as Model

PopupCard {
  id: root

  property var sessions: []
  property string buttonState: "idle"
  property var shownBinds: null
  property bool onKeek: false
  property var previousWorkspace: null
  property string fontFamily: Style.font.family
  property real now: Date.now()

  readonly property bool inert: buttonState === "takeover"
  readonly property color textColor: Commons.Color.popups.text
  readonly property color muted: Util.alpha(textColor, 0.75)
  readonly property color keyEdge: Util.alpha(textColor, 0.4)

  signal sessionClicked(int n)

  triggerMode: "hover"
  padding: Style.space(16)
  contentWidth: root.fittedContentWidth(Style.space(560))
  contentHeight: root.fittedContentHeight(column.implicitHeight)

  // Counts elapsed time only while the list is on screen. A property, since
  // the card's default property takes only Items.
  property Timer clock: Timer {
    interval: 1000
    repeat: true
    triggeredOnStart: true
    running: root.visible
    onTriggered: root.now = Date.now()
  }

  Column {
    id: column
    width: parent.width
    spacing: Style.space(12)
    // The card is a window, which takes no Accessible properties, so its content names it.
    Accessible.role: Accessible.Dialog
    Accessible.name: "keek sessions"

    Item {
      width: parent.width
      implicitHeight: Math.max(header.implicitHeight, launchKeys.implicitHeight)

      Row {
        id: header
        anchors.left: parent.left
        anchors.leftMargin: Style.space(4)
        anchors.verticalCenter: parent.verticalCenter
        spacing: Style.space(10)

        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: "keek"
          textFormat: Text.PlainText
          color: root.textColor
          font.family: root.fontFamily
          font.pixelSize: Style.font.subtitle
          font.bold: true
        }

        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: Model.sessionCount(root.sessions.length)
          textFormat: Text.PlainText
          color: root.muted
          font.family: root.fontFamily
          font.pixelSize: Style.font.body
        }
      }

      Row {
        id: launchKeys
        visible: !!root.shownBinds && root.shownBinds.launch
        anchors.right: parent.right
        anchors.rightMargin: Style.space(4)
        anchors.verticalCenter: parent.verticalCenter
        spacing: Style.space(4)

        KeekKeyCap {
          label: "Super"
          edge: root.keyEdge
          textColor: root.muted
          fontFamily: root.fontFamily
        }
        KeekKeyCap {
          label: "Shift"
          edge: root.keyEdge
          textColor: root.muted
          fontFamily: root.fontFamily
        }
        KeekKeyCap {
          label: "K"
          edge: root.keyEdge
          textColor: root.muted
          fontFamily: root.fontFamily
        }
      }
    }

    Column {
      width: parent.width
      spacing: Style.space(8)

      Repeater {
        model: root.sessions

        KeekSessionCard {
          width: parent.width
          inert: root.inert
          shownBinds: root.shownBinds
          onKeek: root.onKeek
          now: root.now
          fontFamily: root.fontFamily
          textColor: root.textColor
          muted: root.muted
          keyEdge: root.keyEdge
          onClicked: function(n) { root.sessionClicked(n) }
        }
      }
    }

    Text {
      width: parent.width - Style.space(8)
      x: Style.space(4)
      text: Model.footerText(root.buttonState, root.previousWorkspace)
      textFormat: Text.PlainText
      wrapMode: Text.WordWrap
      lineHeight: 1.6
      color: root.muted
      font.family: root.fontFamily
      font.pixelSize: Style.font.body
    }
  }
}
