import QtQuick
import qs.Commons

// Seek bar with the phone's two hills flowing over the played part.
Item {
  id: root

  property real progress: 0
  property color accent: "#e5383b"
  property color track: Qt.rgba(1, 1, 1, 0.38)
  property color wave: Qt.rgba(1, 1, 1, 0.5)
  property bool playing: false
  property bool animate: false
  property bool interactive: false
  property bool waves: true
  signal seekRequested(real ratio)

  // Room around the item for the thumb and its glow at both ends.
  readonly property real pad: Style.space(16)
  property real dragRatio: -1
  readonly property real shown: dragRatio >= 0 ? dragRatio : progress
  property real phase: 0
  property real swell: playing && waves ? 1 : 0

  Behavior on swell { NumberAnimation { duration: Style.duration(250); easing.type: Easing.OutCubic } }

  NumberAnimation on phase {
    from: 0
    to: Math.PI * 2
    duration: 3200
    loops: Animation.Infinite
    running: root.animate && root.waves && !Style.reduceMotion
  }

  onPhaseChanged: canvas.requestPaint()
  onShownChanged: canvas.requestPaint()
  onSwellChanged: canvas.requestPaint()
  onAccentChanged: canvas.requestPaint()
  onTrackChanged: canvas.requestPaint()
  onWaveChanged: canvas.requestPaint()

  Canvas {
    id: canvas
    anchors.fill: parent
    anchors.margins: -root.pad
    onWidthChanged: requestPaint()

    onPaint: {
      var ctx = getContext("2d")
      ctx.reset()
      var left = root.pad
      var right = left + root.width
      var line = left + root.height - Style.space(9)
      var head = root.width * root.shown
      var thumb = Style.space(8)

      ctx.lineCap = "round"
      ctx.lineWidth = Style.space(5)

      var restStart = left + head + thumb + Style.space(7)
      if (restStart < right) {
        ctx.strokeStyle = root.track
        ctx.beginPath()
        ctx.moveTo(restStart, line)
        ctx.lineTo(right, line)
        ctx.stroke()
      }

      function hill(frequency, shift, height, style) {
        ctx.beginPath()
        ctx.moveTo(left, line)
        for (var x = 0; x < head; x += 3) {
          var envelope = Math.sin(Math.PI * x / head)
          var wave = 0.55 + 0.45 * Math.sin(x * frequency + shift)
          ctx.lineTo(left + x, line - height * root.swell * envelope * wave)
        }
        ctx.lineTo(left + head, line)
        ctx.closePath()
        ctx.fillStyle = style
        ctx.fill()
      }

      if (head > thumb) {
        hill(0.05, root.phase, Style.space(11), root.wave)
        hill(0.033, -root.phase, Style.space(9), root.accent)
      }

      ctx.strokeStyle = root.accent
      ctx.beginPath()
      ctx.moveTo(left, line)
      ctx.lineTo(left + head, line)
      ctx.stroke()

      ctx.fillStyle = Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.35)
      ctx.beginPath()
      ctx.arc(left + head, line, thumb + Style.space(5), 0, Math.PI * 2)
      ctx.fill()

      ctx.fillStyle = root.accent
      ctx.strokeStyle = "white"
      ctx.lineWidth = Style.space(3)
      ctx.beginPath()
      ctx.arc(left + head, line, thumb, 0, Math.PI * 2)
      ctx.fill()
      ctx.stroke()
    }
  }

  MouseArea {
    anchors.fill: parent
    enabled: root.interactive
    cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
    preventStealing: true

    function ratio(x) { return Math.max(0, Math.min(1, x / width)) }

    onPressed: function(mouse) { root.dragRatio = ratio(mouse.x) }
    onPositionChanged: function(mouse) { if (pressed) root.dragRatio = ratio(mouse.x) }
    onReleased: {
      if (root.dragRatio >= 0) root.seekRequested(root.dragRatio)
      root.dragRatio = -1
    }
    onCanceled: root.dragRatio = -1
  }
}
