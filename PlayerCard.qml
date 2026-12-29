import QtQuick
import qs.Commons
import qs.Ui
import "PlayerModel.js" as Model

// The open card: cover behind a dark veil, then device, title, seek bar, times
// and round buttons, laid out as on the phone. It only draws what it is given.
Item {
  id: root

  property string title: ""
  property string artist: ""
  property string artUrl: ""
  property string source: "media"
  property string deviceName: ""
  property string textFont: "sans-serif"
  property bool playing: false
  property bool animate: false
  property real position: 0
  property real length: 0
  property bool canSeek: false
  property bool canPrevious: false
  property bool canNext: false
  property bool canShuffle: false
  property bool shuffle: false
  property Look look: Look {}
  property color accent: look.accent
  property bool waves: true
  property bool scrollTitle: true

  signal playPauseRequested()
  signal previousRequested()
  signal nextRequested()
  signal shuffleRequested()
  signal seekRequested(real ratio)
  signal outputRequested()

  // Media controls keep their order in every language.
  LayoutMirroring.enabled: false
  LayoutMirroring.childrenInherit: true

  component CardButton: Rectangle {
    id: button
    property string glyph: ""
    property bool round: true
    property color ink: root.look.ink
    signal clicked()

    width: Style.space(46)
    height: width
    radius: Math.min(root.look.buttonRadius, width / 2)
    color: !round ? "transparent" : root.look.fade(root.look.ink, root.look.buttonFill * (area.pressed ? 2.1 : area.containsMouse ? 1.6 : 1))
    scale: area.pressed ? 0.95 : 1
    Behavior on scale { NumberAnimation { duration: Style.duration(90); easing.type: Easing.OutCubic } }

    Text {
      anchors.centerIn: parent
      textFormat: Text.PlainText
      text: button.glyph
      color: button.ink
      opacity: !button.round && area.containsMouse ? 0.75 : 1
      font.family: Style.font.family
      font.pixelSize: Style.space(button.round ? 24 : 20)
    }

    MouseArea {
      id: area
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: button.clicked()
    }
  }

  // The cover fills the card and is cut at its edges. The window changes scale
  // as it appears, which reads the picture again: the one already there stays up
  // meanwhile, so the card neither blinks nor stalls.
  Item {
    anchors.fill: parent
    clip: true
    visible: root.look.showCover

    Image {
      readonly property real cover: implicitWidth > 0 && implicitHeight > 0
        ? Math.max(parent.width / implicitWidth, parent.height / implicitHeight) : 0
      anchors.centerIn: parent
      width: implicitWidth * cover
      height: implicitHeight * cover
      source: root.look.showCover ? root.artUrl : ""
      // A bound the file is only ever shrunk to, keeping its shape.
      sourceSize: Qt.size(1024, 1024)
      asynchronous: true
      cache: false
      retainWhileLoading: true
    }
  }

  Rectangle {
    anchors.fill: parent
    visible: root.look.glass
    gradient: Gradient {
      GradientStop { position: 0; color: root.look.sheen }
      GradientStop { position: 0.5; color: root.look.fade(root.look.sheen, 0) }
    }
  }

  Rectangle {
    anchors.fill: parent
    visible: root.look.showCover
    gradient: Gradient {
      GradientStop { position: 0; color: "#66000000" }
      GradientStop { position: 0.45; color: "#85000000" }
      GradientStop { position: 1; color: "#e0000000" }
    }
  }

  Text {
    x: Style.space(28)
    y: Style.space(15)
    width: parent.width - Style.space(90)
    textFormat: Text.PlainText
    elide: Text.ElideRight
    text: root.deviceName
    color: root.look.ink
    font.family: root.textFont
    font.pixelSize: Style.font.body
    font.weight: Font.DemiBold
  }

  CardButton {
    x: parent.width - width - Style.space(14)
    y: Style.space(2)
    round: false
    glyph: "\u{f101e}"
    onClicked: root.outputRequested()
  }

  Row {
    anchors.horizontalCenter: parent.horizontalCenter
    y: Style.space(40)
    height: Style.space(22)
    spacing: Style.space(7)

    Text {
      anchors.verticalCenter: parent.verticalCenter
      textFormat: Text.PlainText
      text: Model.glyph(root.source)
      color: root.look.ink
      font.family: Style.font.family
      font.pixelSize: Style.font.title + Style.space(2)
    }

    MarqueeText {
      width: Math.min(textWidth, root.width - Style.space(84))
      height: parent.height
      text: root.title && root.artist ? root.title + "  •  " + root.artist : root.title || root.artist
      color: root.look.ink
      font.family: root.textFont
      font.pixelSize: Style.font.title
      font.weight: Font.DemiBold
      running: root.animate && root.scrollTitle
      still: !root.scrollTitle
      // A long title fades where it is cut instead of losing half a letter.
      fadeText: true
    }
  }

  WaveSeekBar {
    x: Style.space(28)
    y: Style.space(66)
    width: parent.width - Style.space(56)
    height: Style.space(28)
    visible: root.length > 0
    progress: Model.progress(root.position, root.length)
    accent: root.accent
    track: root.look.track
    wave: root.look.wave
    waves: root.waves
    playing: root.playing
    animate: root.animate
    interactive: root.canSeek
    onSeekRequested: function(ratio) { root.seekRequested(ratio) }
  }

  Text {
    x: Style.space(28)
    y: Style.space(97)
    visible: root.length > 0
    textFormat: Text.PlainText
    text: Model.formatTime(root.position)
    color: root.look.mutedInk
    font.family: root.textFont
    font.pixelSize: Style.font.bodySmall
  }

  Text {
    x: parent.width - width - Style.space(28)
    y: Style.space(97)
    visible: root.length > 0
    textFormat: Text.PlainText
    text: Model.formatTime(root.length)
    color: root.look.mutedInk
    font.family: root.textFont
    font.pixelSize: Style.font.bodySmall
  }

  Row {
    anchors.horizontalCenter: parent.horizontalCenter
    y: Style.space(root.length > 0 ? 124 : 76)
    spacing: Style.space(16)

    CardButton {
      visible: root.canShuffle
      round: false
      glyph: "\u{f049d}"
      ink: root.shuffle ? root.accent : root.look.ink
      onClicked: root.shuffleRequested()
    }
    CardButton {
      visible: root.canPrevious
      glyph: "\u{f04ae}"
      onClicked: root.previousRequested()
    }
    CardButton {
      glyph: root.playing ? "\u{f03e4}" : "\u{f040a}"
      onClicked: root.playPauseRequested()
    }
    CardButton {
      visible: root.canNext
      glyph: "\u{f04ad}"
      onClicked: root.nextRequested()
    }
    // Balances the shuffle button so play stays in the middle.
    Item {
      visible: root.canShuffle
      width: Style.space(46)
      height: width
    }
  }
}
