import QtQuick
import QtQml.Models
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "PlayerModel.js" as Model

BarWidget {
  id: root
  moduleName: "foufou-exe.limonaire"

  readonly property var players: Mpris.players ? Mpris.players.values : []
  property string preferredKey: ""
  readonly property var player: Model.pickPlayer(players, preferredKey)
  readonly property var windows: ToplevelManager.toplevels.values
  readonly property var sink: Pipewire.defaultAudioSink

  // What is drawn. Writable so `omarchy agent look plugin --set` can show any state.
  property string title: player ? Model.cleanText(player.trackTitle) : ""
  property string artist: player ? Model.cleanText(player.trackArtist) : ""
  property string artUrl: player ? Model.safeArtUrl(player.trackArtUrl) : ""
  property bool playing: !!player && player.isPlaying
  property string source: player ? Model.detectSource({
    url: player.metadata ? player.metadata["xesam:url"] : "",
    desktopEntry: player.desktopEntry,
    identity: player.identity,
    dbusName: player.dbusName,
    title: player.trackTitle
  }, windows) : "media"
  property string textFont: "sans-serif"

  readonly property bool hasMedia: title !== "" || artist !== ""
  readonly property color tint: quantizer.colors.length > 0 ? shade(quantizer.colors) : Model.fallbackTint(source)
  property bool popupOpen: false
  property real lastWheel: 0
  // What was already playing when the widget loaded is left as it is.
  property bool settled: false

  function close() { popupOpen = false }

  // The player that started last takes the pill, and the others pause.
  function started(newest) {
    preferredKey = Model.keyOf(newest)
    if (!settled || !setting("pauseOthers", true)) return
    var others = Model.playersToPause(players, newest)
    for (var i = 0; i < others.length; i++) others[i].pause()
  }

  // The cover's most colourful tone, darkened until white text reads on it.
  function shade(colors) {
    var best = colors[0]
    var bestScore = -1
    for (var i = 0; i < colors.length; i++) {
      var c = colors[i]
      var score = c.hslSaturation * (1 - Math.abs(c.hslLightness - 0.5))
      if (score > bestScore) {
        best = c
        bestScore = score
      }
    }
    return Qt.hsla(Math.max(0, best.hslHue), Math.min(best.hslSaturation, 0.75), 0.24, 1)
  }

  function outputName() {
    if (Model.isRemote(player)) return strings.t("phone")
    if (!sink) return ""
    var description = String(sink.description || sink.nickname || sink.name || "")
    if (/^alsa_output\.pci/.test(sink.name) && /speaker/i.test(sink.name + " " + description))
      return strings.t("thisComputer")
    return Model.deviceLabel(description)
  }

  onPlayerChanged: if (!player) popupOpen = false

  // `omarchy-shell limonaire toggle` opens the card, for a key binding.
  IpcHandler {
    target: "limonaire"
    function toggle(): void { if (root.hasMedia) root.popupOpen = !root.popupOpen }
  }

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  PwObjectTracker { objects: root.sink ? [root.sink] : [] }

  Timer {
    interval: 1500
    running: true
    onTriggered: root.settled = true
  }

  // A player can start by changing state or by appearing already playing.
  Instantiator {
    model: Mpris.players
    delegate: Connections {
      required property var modelData
      target: modelData
      function claim() { if (modelData.isPlaying) root.started(modelData) }
      function onIsPlayingChanged() { claim() }
      Component.onCompleted: claim()
    }
  }

  // MPRIS doesn't push the position: ask for it while the card shows it.
  Timer {
    interval: 500
    repeat: true
    triggeredOnStart: true
    running: root.popupOpen && !!root.player
    onTriggered: root.player.positionChanged()
  }

  // Only the local files the players write can be sampled.
  ColorQuantizer {
    id: quantizer
    source: root.artUrl.indexOf("file://") === 0 ? root.artUrl : ""
    depth: 3
    rescaleSize: 48
  }

  visible: hasMedia
  implicitWidth: !hasMedia ? 0 : vertical ? barSize : pill.width + Style.space(8)
  implicitHeight: !hasMedia ? 0 : vertical ? pill.height + Style.space(8) : barSize

  Rectangle {
    id: pill
    anchors.centerIn: parent
    height: Math.min(root.barSize - 4, Style.space(22))
    width: root.vertical ? height : row.width + Style.space(18)
    radius: height / 2
    color: root.tint

    Row {
      id: row
      anchors.centerIn: parent
      height: parent.height
      spacing: Style.space(6)

      Text {
        anchors.verticalCenter: parent.verticalCenter
        textFormat: Text.PlainText
        text: Model.glyph(root.source)
        color: "white"
        font.family: Style.font.family
        font.pixelSize: Style.font.title
      }

      MarqueeText {
        visible: !root.vertical
        width: Math.min(textWidth, Style.space(150))
        height: parent.height
        text: root.title || root.artist
        color: "white"
        font.family: root.textFont
        font.pixelSize: Style.font.body
        font.weight: Font.DemiBold
        fadeColor: pill.color
        running: root.playing && !root.popupOpen && !root.underFullscreen
          && !!root.bar && !root.bar.barHidden && !root.bar.sessionLocked
      }
    }
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
    onClicked: function(mouse) {
      if (mouse.button === Qt.MiddleButton) {
        if (root.player) root.player.togglePlaying()
      } else {
        root.popupOpen = !root.popupOpen
      }
    }
    onWheel: function(wheel) {
      // A touchpad sends a burst of events for one gesture.
      var now = Date.now()
      if (!root.player || now - root.lastWheel < 400 || wheel.angleDelta.y === 0) return
      root.lastWheel = now
      if (wheel.angleDelta.y < 0 && root.player.canGoNext) root.player.next()
      else if (wheel.angleDelta.y > 0 && root.player.canGoPrevious) root.player.previous()
    }
  }

  PlayerPopup {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    surfaceColor: Qt.darker(root.tint, 1.6)
    cardHeight: Style.space(Model.usableLength(root.player) > 0 ? 188 : 140)

    PlayerCard {
      anchors.fill: parent
      title: root.title
      artist: root.artist
      artUrl: popup.visible ? root.artUrl : ""
      source: root.source
      deviceName: root.outputName()
      textFont: root.textFont
      playing: root.playing
      animate: popup.visible && root.playing
      position: root.player && root.player.positionSupported ? root.player.position : 0
      length: Model.usableLength(root.player)
      canSeek: !!root.player && root.player.canSeek && root.player.positionSupported
      canPrevious: !!root.player && root.player.canGoPrevious
      canNext: !!root.player && root.player.canGoNext
      canShuffle: !!root.player && root.player.shuffleSupported
      shuffle: !!root.player && root.player.shuffle

      onPlayPauseRequested: if (root.player) root.player.togglePlaying()
      onPreviousRequested: if (root.player) root.player.previous()
      onNextRequested: if (root.player) root.player.next()
      onShuffleRequested: if (root.player) root.player.shuffle = !root.player.shuffle
      onSeekRequested: function(ratio) {
        if (root.player && root.player.canSeek && root.player.length > 0)
          root.player.position = ratio * root.player.length
      }
      onOutputRequested: {
        root.close()
        if (root.bar) root.bar.run("omarchy-shell shell toggle omarchy.audio")
      }
    }
  }
}
