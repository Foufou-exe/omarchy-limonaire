import QtQuick
import QtQuick.Effects
import Quickshell
import qs.Commons

// One line that scrolls while `running` when it doesn't fit, and fades into
// `fadeColor` where it is cut, like the phone's pill.
Item {
  id: root

  property string text: ""
  property alias color: label.color
  property alias font: label.font
  property color fadeColor: "transparent"
  // Fades the letters themselves, where there is no solid colour behind them.
  property bool fadeText: false
  property bool running: false
  // A title that is never going to scroll ends in "…" instead of a cut.
  property bool still: false
  readonly property real textWidth: Math.ceil(label.implicitWidth)
  readonly property bool overflowing: textWidth > width + 0.5
  readonly property color clear: Qt.rgba(fadeColor.r, fadeColor.g, fadeColor.b, 0)
  readonly property bool cutLeft: label.x < -1
  readonly property bool cutRight: !still && overflowing && label.x > width - textWidth + 1
  readonly property bool masked: fadeText && overflowing && !still
  readonly property real pixelRatio: QsWindow.window ? QsWindow.window.devicePixelRatio : 1

  implicitHeight: label.implicitHeight
  clip: true
  onTextChanged: if (scroll.running) scroll.restart()

  Item {
    anchors.fill: parent
    layer.enabled: root.masked
    // Drawn at twice the screen's pixels: one for one, the letters come out
    // soft on a fractionally scaled screen.
    layer.textureSize: Qt.size(Math.ceil(width * root.pixelRatio * 2), Math.ceil(height * root.pixelRatio * 2))
    layer.smooth: true
    layer.effect: MultiEffect {
      autoPaddingEnabled: false
      maskEnabled: true
      maskSource: mask
      // Follow the mask's own opacity instead of cutting at a threshold.
      maskThresholdMin: 0.5
      maskSpreadAtMin: 1
    }

    Text {
      id: label
      textFormat: Text.PlainText
      text: root.text
      width: root.still ? root.width : implicitWidth
      elide: Text.ElideRight
      anchors.verticalCenter: parent.verticalCenter
    }
  }

  // Opaque where the text shows, clear at an edge that cuts it.
  Rectangle {
    id: mask
    anchors.fill: parent
    visible: false
    layer.enabled: root.masked
    gradient: Gradient {
      orientation: Gradient.Horizontal
      GradientStop { position: 0; color: root.cutLeft ? "transparent" : "black" }
      GradientStop { position: Math.min(0.5, Style.space(14) / Math.max(1, root.width)); color: "black" }
      GradientStop { position: Math.max(0.5, 1 - Style.space(18) / Math.max(1, root.width)); color: "black" }
      GradientStop { position: 1; color: root.cutRight ? "transparent" : "black" }
    }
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
    visible: root.fadeColor.a > 0 && root.cutRight
    gradient: Gradient {
      orientation: Gradient.Horizontal
      GradientStop { position: 0; color: root.clear }
      GradientStop { position: 1; color: root.fadeColor }
    }
  }

  Rectangle {
    width: Style.space(14)
    height: parent.height
    visible: root.fadeColor.a > 0 && root.cutLeft
    gradient: Gradient {
      orientation: Gradient.Horizontal
      GradientStop { position: 0; color: root.fadeColor }
      GradientStop { position: 1; color: root.clear }
    }
  }
}
