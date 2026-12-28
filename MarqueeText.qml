import QtQuick
import qs.Commons

// One line that scrolls while `running` when it doesn't fit, and fades into
// `fadeColor` where it is cut, like the phone's pill.
Item {
  id: root

  property string text: ""
  property alias color: label.color
  property alias font: label.font
  property color fadeColor: "transparent"
  property bool running: false
  // A title that is never going to scroll ends in "…" instead of a cut.
  property bool still: false
  readonly property real textWidth: Math.ceil(label.implicitWidth)
  readonly property bool overflowing: textWidth > width + 0.5
  readonly property color clear: Qt.rgba(fadeColor.r, fadeColor.g, fadeColor.b, 0)

  implicitHeight: label.implicitHeight
  clip: true
  onTextChanged: if (scroll.running) scroll.restart()

  Text {
    id: label
    textFormat: Text.PlainText
    text: root.text
    width: root.still ? root.width : implicitWidth
    elide: Text.ElideRight
    anchors.verticalCenter: parent.verticalCenter
  }

  SequentialAnimation {
    id: scroll
    running: root.running && root.overflowing && !Style.reduceMotion
    loops: Animation.Infinite
    onRunningChanged: if (!running) label.x = 0

    PropertyAction { target: label; property: "x"; value: 0 }
    PauseAnimation { duration: 2500 }
    NumberAnimation {
      target: label
      property: "x"
      to: root.width - root.textWidth
      duration: Math.max(1, (root.textWidth - root.width) * 30)
    }
    PauseAnimation { duration: 1500 }
  }

  Rectangle {
    anchors.right: parent.right
    width: Style.space(18)
    height: parent.height
    visible: !root.still && root.fadeColor.a > 0 && root.overflowing && label.x > root.width - root.textWidth + 1
    gradient: Gradient {
      orientation: Gradient.Horizontal
      GradientStop { position: 0; color: root.clear }
      GradientStop { position: 1; color: root.fadeColor }
    }
  }

  Rectangle {
    width: Style.space(14)
    height: parent.height
    visible: root.fadeColor.a > 0 && label.x < -1
    gradient: Gradient {
      orientation: Gradient.Horizontal
      GradientStop { position: 0; color: root.fadeColor }
      GradientStop { position: 1; color: root.clear }
    }
  }
}
