pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io
import qs.Commons
import "../lib/Model.js" as Model

Column {
  id: tab

  property string fontFamily: Style.font.family
  property color textColor
  property color muted
  // The most the list may take before it scrolls, so the foot stays on screen.
  property real maxListHeight: Style.space(600)

  property var rows: []
  property string message: ""
  property bool loaded: false

  signal fullHistoryRequested()

  spacing: Style.space(12)

  // keek lists history only when asked, once per opening; it never polls.
  function load() {
    tab.loaded = false
    tab.message = ""
    tab.rows = []
    // A run still going from the last opening fills the tab when it ends.
    if (list.running) return
    list.began = false
    list.running = true
  }

  function finish(result) {
    if (result.error) {
      tab.message = result.error
    } else {
      tab.rows = Model.historyRows(result.entries, new Date())
      tab.message = result.entries.length === 0 ? "No sessions in the last 30 days." : ""
    }
    tab.loaded = true
  }

  Process {
    id: list
    property bool began: false
    command: ["keek", "history", "--json", "--limit", "10"]
    stdout: StdioCollector {}
    stderr: StdioCollector {}
    onStarted: began = true
    // A binary that can't be found never starts, so it never exits either.
    onRunningChanged: if (!running && !began) tab.finish({ error: Model.HISTORY_NOT_RUN })
    onExited: function(exitCode, exitStatus) {
      if (exitCode === 0) tab.finish(Model.parseHistory(list.stdout.text))
      else tab.finish({ error: Model.historyError(list.stderr.text) })
    }
  }

  Text {
    visible: tab.loaded && tab.message !== ""
    width: parent.width - Style.space(8)
    x: Style.space(4)
    topPadding: Style.space(4)
    text: tab.message
    textFormat: Text.PlainText
    wrapMode: Text.Wrap
    color: tab.muted
    font.family: tab.fontFamily
    font.pixelSize: Style.font.body
  }

  Flickable {
    visible: tab.rows.length > 0
    width: parent.width
    height: Math.min(rowsColumn.implicitHeight, tab.maxListHeight)
    contentHeight: rowsColumn.implicitHeight
    interactive: contentHeight > height
    clip: interactive
    boundsBehavior: Flickable.StopAtBounds

    Column {
      id: rowsColumn
      width: parent.width
      spacing: Style.space(2)

      Repeater {
        model: tab.rows

        Loader {
          id: rowLoader
          required property var modelData
          required property int index
          width: rowsColumn.width
          sourceComponent: modelData.head ? dayHead : historyRow

          Component {
            id: dayHead
            Text {
              topPadding: Style.space(10)
              bottomPadding: Style.space(4)
              leftPadding: Style.space(4)
              text: rowLoader.modelData.day
              textFormat: Text.PlainText
              color: tab.muted
              font.family: tab.fontFamily
              font.pixelSize: Style.font.body
            }
          }

          Component {
            id: historyRow
            KeekHistoryRow {
              entry: rowLoader.modelData.entry
              verdictLabel: rowLoader.modelData.verdictLabel
              detail: rowLoader.modelData.detail
              fontFamily: tab.fontFamily
              textColor: tab.textColor
              muted: tab.muted
            }
          }
        }
      }
    }
  }

  Rectangle {
    width: parent.width
    height: Style.space(40)
    radius: Style.space(8)
    color: Qt.rgba(119 / 255, 186 / 255, 243 / 255, fullMouse.containsMouse ? 0.18 : 0.10)
    border.width: 1
    border.color: Qt.rgba(119 / 255, 186 / 255, 243 / 255, 0.65)
    Accessible.role: Accessible.Button
    Accessible.name: fullText.text
    Accessible.onPressAction: tab.fullHistoryRequested()

    Text {
      id: fullText
      anchors.centerIn: parent
      text: "Show full history"
      textFormat: Text.PlainText
      color: "#bcdcff"
      font.family: tab.fontFamily
      font.pixelSize: Style.font.body
      font.bold: true
    }

    MouseArea {
      id: fullMouse
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: tab.fullHistoryRequested()
    }
  }
}
