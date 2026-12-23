pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../lib/Model.js" as Model

PopupCard {
  id: root

  property var sessions: []
  property var waiting: []
  property string buttonState: "idle"
  property var shownBinds: null
  property bool onKeek: false
  property var previousWorkspace: null
  property string fontFamily: Style.font.family
  property real now: Date.now()
  property string confirmId: ""
  // Failure lines keyed by session id, shown until the list closes.
  property var failures: ({})
  // "open" or "history"; each opening starts on the tab the widget asks for.
  property string tab: "open"
  property string startTab: "open"
  property bool historyAsked: false

  readonly property bool inert: buttonState === "takeover"
  readonly property color textColor: Commons.Color.popups.text
  readonly property color muted: Util.alpha(textColor, 0.75)
  readonly property color keyEdge: Util.alpha(textColor, 0.4)

  signal sessionClicked(int n)
  signal workspaceRequested()
  signal fullHistoryRequested()

  triggerMode: "click"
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

  property Process verb: Process {
    property string verbFor: ""
    property bool began: false
    stderr: StdioCollector {}
    onStarted: began = true
    // A binary that can't be found never starts, so it never exits either.
    onRunningChanged: if (!running && !began) root.verbFailed(verbFor, "")
    onExited: function(exitCode, exitStatus) {
      if (exitCode === 0) root.settle(verbFor)
      else root.verbFailed(verbFor, root.verb.stderr.text)
    }
  }

  function runVerb(args, id) {
    root.verb.verbFor = id
    root.verb.began = false
    root.verb.command = args
    root.verb.running = true
  }

  function verbFailed(id, stderrText) {
    if (!root.open) return
    var next = Object.assign({}, root.failures)
    next[id] = Model.failureLine(stderrText)
    root.failures = next
    root.settle(id)
  }

  function settle(id) {
    if (root.confirmId === id) root.confirmId = ""
  }

  // An ended card goes at once; any other asks first.
  function closeSession(session) {
    if (root.verb.running) return
    var next = Object.assign({}, root.failures)
    delete next[session.id]
    root.failures = next
    if (Model.closeKind(session.state) === "dismiss") root.runVerb(Model.dismissArgs(session), session.id)
    else root.confirmId = session.id
  }

  // Cancelling a wait loses nothing that is running, so it needs no confirm.
  function cancelWait(item) {
    if (root.verb.running) return
    var next = Object.assign({}, root.failures)
    delete next[item.id]
    root.failures = next
    root.runVerb(Model.cancelWaitArgs(item), item.id)
  }

  function stopSession(session) {
    if (!root.verb.running) root.runVerb(Model.stopArgs(session), session.id)
  }

  // Once Stop session has run, the stop can't be taken back.
  function keepSession() {
    if (!root.verb.running) root.confirmId = ""
  }

  function selectTab(key) {
    if (root.tab === key) return
    root.tab = key
    if (key === "history" && !root.historyAsked) {
      root.historyAsked = true
      historyTab.load()
    }
  }

  onOpenChanged: {
    if (open) {
      root.historyAsked = false
      root.tab = ""
      root.selectTab(root.startTab)
    } else {
      root.confirmId = ""
      root.failures = ({})
    }
  }

  Column {
    id: column
    width: parent.width
    spacing: Style.space(12)
    // The card is a window, which takes no Accessible properties, so its content names it.
    Accessible.role: Accessible.Dialog
    Accessible.name: "Sessions"

    Item {
      width: parent.width
      implicitHeight: Math.max(tabRow.implicitHeight, launchKeys.implicitHeight)

      KeekTabs {
        id: tabRow
        anchors.left: parent.left
        anchors.right: launchKeys.visible ? launchKeys.left : parent.right
        anchors.rightMargin: launchKeys.visible ? Style.space(12) : 0
        anchors.verticalCenter: parent.verticalCenter
        model: [
          { key: "open", label: Model.openTabLabel(root.sessions.length) },
          { key: "history", label: "History" }
        ]
        current: root.tab
        fontFamily: root.fontFamily
        textColor: root.textColor
        muted: root.muted
        onSelected: function(key) { root.selectTab(key) }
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

    Text {
      visible: root.tab === "open" && root.sessions.length === 0
      x: Style.space(4)
      topPadding: Style.space(4)
      text: Model.NO_SESSIONS
      textFormat: Text.PlainText
      color: root.muted
      font.family: root.fontFamily
      font.pixelSize: Style.font.body
    }

    Column {
      visible: root.tab === "open" && root.sessions.length > 0
      width: parent.width
      spacing: Style.space(8)

      Repeater {
        model: root.sessions

        KeekSessionCard {
          id: sessionCard
          width: parent.width
          inert: root.inert
          shownBinds: root.shownBinds
          onKeek: root.onKeek
          now: root.now
          fontFamily: root.fontFamily
          textColor: root.textColor
          muted: root.muted
          keyEdge: root.keyEdge
          confirming: root.confirmId !== "" && root.confirmId === sessionCard.modelData.id
          failure: root.failures[sessionCard.modelData.id] || ""
          onClicked: function(n) { root.sessionClicked(n) }
          onCloseRequested: root.closeSession(sessionCard.modelData)
          onStopRequested: root.stopSession(sessionCard.modelData)
          onKeepRequested: root.keepSession()
        }
      }
    }

    Column {
      visible: root.tab === "open" && root.waiting.length > 0
      width: parent.width
      topPadding: Style.space(4)
      spacing: Style.space(8)

      Text {
        x: Style.space(4)
        text: Model.WAITING_TITLE
        textFormat: Text.PlainText
        color: root.muted
        font.family: root.fontFamily
        font.pixelSize: Style.font.body
      }

      Repeater {
        model: root.waiting

        KeekWaitingCard {
          id: waitingCard
          width: parent.width
          now: root.now
          fontFamily: root.fontFamily
          textColor: root.textColor
          muted: root.muted
          failure: root.failures[waitingCard.modelData.id] || ""
          onCancelRequested: root.cancelWait(waitingCard.modelData)
        }
      }
    }

    Rectangle {
      visible: root.tab === "open" && root.sessions.length > 0
      width: parent.width
      height: Style.space(40)
      radius: Style.space(8)
      opacity: root.inert ? 0.45 : 1
      color: Util.alpha(root.textColor, !root.inert && workspaceMouse.containsMouse ? 0.12 : 0.06)
      border.width: 1
      border.color: root.keyEdge
      Accessible.role: Accessible.Button
      Accessible.name: workspaceText.text
      Accessible.onPressAction: if (!root.inert) root.workspaceRequested()

      Text {
        id: workspaceText
        anchors.centerIn: parent
        text: Model.workspaceButtonLabel(root.onKeek, root.previousWorkspace)
        textFormat: Text.PlainText
        color: root.textColor
        font.family: root.fontFamily
        font.pixelSize: Style.font.body
        font.bold: true
      }

      MouseArea {
        id: workspaceMouse
        anchors.fill: parent
        enabled: !root.inert
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.workspaceRequested()
      }
    }

    Text {
      visible: root.tab === "open" && root.sessions.length > 0
      width: parent.width - Style.space(8)
      x: Style.space(4)
      text: Model.footerText(root.buttonState)
      textFormat: Text.PlainText
      wrapMode: Text.WordWrap
      lineHeight: 1.6
      color: root.muted
      font.family: root.fontFamily
      font.pixelSize: Style.font.body
    }

    // A Takeover leaves history working: it reads Evidence, not sessions.
    KeekHistoryTab {
      id: historyTab
      visible: root.tab === "history"
      width: parent.width
      maxListHeight: root.availableCardHeight > 0
        ? Math.max(Style.space(120), root.availableCardHeight - root.verticalContentInset - tabRow.implicitHeight - Style.space(40) - column.spacing * 2)
        : Style.space(600)
      fontFamily: root.fontFamily
      textColor: root.textColor
      muted: root.muted
      onFullHistoryRequested: root.fullHistoryRequested()
    }
  }
}
