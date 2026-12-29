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
  // As the player names it: only `art` opens it, and draws are made from its copy.
  property string artUrl: player ? String(player.trackArtUrl || "") : ""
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
  property bool menuOpen: false
  property real lastWheel: 0
  // The bar keeps a tooltip up only while its target says it is hovered. An
  // open card or menu takes its place.
  readonly property bool tooltipHovered: hasMedia && pointer.containsMouse && !popupOpen && !menuOpen
  // What was already playing when the widget loaded is left as it is.
  property bool settled: false

  // 1 while there is media. The pill grows in and shrinks away as its room opens
  // and closes, so the widgets beside it slide over.
  property real presence: hasMedia ? 1 : 0
  Behavior on presence {
    NumberAnimation {
      duration: Style.duration(420)
      easing.type: Easing.InOutCubic
    }
  }

  // What the pill draws. A player that goes takes its title with it, so the
  // pill keeps the last one while it leaves. Read once every binding is up to
  // date: they empty one after the other.
  property var lastTrack: ({ label: "", source: "media", tint: Model.fallbackTint("media"), playing: false })
  function remember() {
    // As text: a colour kept as it is would still follow the one it was read from.
    if (hasMedia) lastTrack = { label: title || artist, source: source, tint: String(tint), playing: playing }
  }
  // At once when media appears, so the pill is never drawn empty.
  onHasMediaChanged: remember()
  onTitleChanged: Qt.callLater(remember)
  onArtistChanged: Qt.callLater(remember)
  onSourceChanged: Qt.callLater(remember)
  onTintChanged: Qt.callLater(remember)
  onPlayingChanged: Qt.callLater(remember)
  Component.onCompleted: remember()

  // Choices made in the menu show at once and are written to shell.json a
  // moment later: each write stalls the shell, so several clicks share one.
  property var unsaved: ({})
  readonly property var options: Model.readOptions(settings, unsaved)

  readonly property color barColor: options.barColor === "cover" ? skin.coverAccent(tint) : skin.accent
  readonly property int titleWidth: ({ icon: 0, short: 90, normal: 150, long: 240 })[options.titleSize]

  function close() {
    popupOpen = false
    menuOpen = false
  }

  // One popup at a time. Closing the other first keeps the bar's claim on the
  // one that opens.
  function toggleCard() {
    menuOpen = false
    popupOpen = !popupOpen
  }

  function toggleMenu() {
    popupOpen = false
    menuOpen = !menuOpen
  }

  // The bar lays its own click area over each widget. It shows the hand, and
  // passes left clicks on, only to a widget that has this.
  function triggerPress(button) {
    if (bar) bar.hideTooltip(root)
    // A pill on its way out has nothing to open.
    if (!hasMedia) return
    if (button === Qt.MiddleButton) {
      if (player) player.togglePlaying()
    } else if (button === Qt.RightButton) {
      toggleMenu()
    } else {
      toggleCard()
    }
  }

  function choose(changes) {
    unsaved = Object.assign({}, unsaved, changes)
    saveTimer.restart()
  }

  function save() {
    if (!bar || !bar.shell || typeof bar.shell.updateEntryInline !== "function") return
    bar.shell.updateEntryInline(moduleName, Model.settingsToSave(settings, unsaved))
  }

  onSettingsChanged: if (!saveTimer.running) unsaved = ({})

  // The player that started last takes the pill, and the others pause.
  function started(newest) {
    preferredKey = Model.keyOf(newest)
    if (!settled || !options.pauseOthers) return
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

  onPlayerChanged: if (!player) close()

  // `omarchy-shell limonaire toggle` opens the card and `customize` the menu,
  // for key bindings.
  IpcHandler {
    target: "limonaire"
    function toggle(): void { if (root.hasMedia) root.toggleCard() }
    function customize(): void { if (root.hasMedia) root.toggleMenu() }
  }

  Look {
    id: skin
    theme: root.options.theme
    tint: root.lastTrack.tint
    barInk: root.bar ? root.bar.barForeground : "white"
    bare: !root.options.pillBackground
  }

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  PwObjectTracker { objects: root.sink ? [root.sink] : [] }

  Timer {
    id: saveTimer
    interval: 600
    onTriggered: root.save()
  }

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

  Artwork {
    id: art
    url: root.artUrl
    // Only a theme that draws the cover is worth a request.
    fetchRemote: skin.showCover && (root.popupOpen || popup.visible)
  }

  // Only covers from a file are sampled, so the pill's colour doesn't change
  // when a remote one is fetched for the card.
  ColorQuantizer {
    id: quantizer
    source: art.local ? art.source : ""
    depth: 3
    rescaleSize: 48
  }

  visible: presence > 0
  implicitWidth: presence === 0 ? 0 : vertical ? barSize : Math.round((pill.width + Style.space(8)) * presence)
  implicitHeight: presence === 0 ? 0 : vertical ? Math.round((pill.height + Style.space(8)) * presence) : barSize

  Rectangle {
    id: pill
    anchors.centerIn: parent
    // As small as the room it has left, so it never covers a neighbour.
    scale: root.presence
    opacity: root.presence
    height: Math.min(root.barSize - 4, Style.space(22))
    // Without a background, the spacing is that of the bar's other widgets.
    width: root.vertical ? height : row.width + Style.space(skin.bare ? 8 : 18)
    radius: skin.pillRadius < 0 ? height / 2 : Math.min(skin.pillRadius, height / 2)
    color: skin.pill
    border.width: skin.pillRim.a > 0 ? 1 : 0
    border.color: skin.pillRim

    Row {
      id: row
      anchors.centerIn: parent
      height: parent.height
      spacing: Style.space(6)

      Text {
        anchors.verticalCenter: parent.verticalCenter
        textFormat: Text.PlainText
        text: Model.glyph(root.lastTrack.source)
        color: skin.pillInk
        font.family: Style.font.family
        font.pixelSize: Style.font.title
      }

      MarqueeText {
        visible: !root.vertical && root.titleWidth > 0
        width: Math.min(textWidth, Style.space(root.titleWidth))
        // Inside the pill's rim, so the fade doesn't paint over it.
        height: parent.height - 4
        anchors.verticalCenter: parent.verticalCenter
        text: root.lastTrack.label
        color: skin.pillInk
        font.family: skin.omarchy ? skin.font : root.textFont
        font.pixelSize: Style.font.body
        font.weight: Font.DemiBold
        // Over a see-through pill there is no colour to fade into.
        fadeColor: pill.color.a < 0.99 ? "transparent" : pill.color
        fadeText: pill.color.a < 0.99
        still: !root.options.scrollTitle
        running: root.options.scrollTitle && root.lastTrack.playing && root.presence > 0 && !root.popupOpen && !root.underFullscreen
          && !!root.bar && !root.bar.barHidden && !root.bar.sessionLocked
      }
    }
  }

  MouseArea {
    id: pointer
    anchors.fill: parent
    hoverEnabled: true
    onEntered: if (root.bar) root.bar.showTooltip(root, strings.t("help"))
    onExited: if (root.bar) root.bar.hideTooltip(root)
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    onClicked: function(mouse) { root.triggerPress(mouse.button) }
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
    surfaceColor: skin.surface
    cardRadius: skin.radius
    rimColor: skin.rim
    themeBorder: skin.omarchy
    cardHeight: Style.space(Model.usableLength(root.player) > 0 ? 188 : 140)

    PlayerCard {
      anchors.fill: parent
      title: root.title
      artist: root.artist
      // The copy is always local: decoded ahead, so the card opens with it.
      artUrl: art.source
      source: root.source
      deviceName: root.outputName()
      textFont: skin.omarchy ? skin.font : root.textFont
      look: skin
      playing: root.playing
      animate: popup.visible && root.playing
      accent: root.barColor
      waves: root.options.waves
      scrollTitle: root.options.scrollTitle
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

  CustomizeMenu {
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.menuOpen
    options: root.options
    strings: strings
    onChosen: function(changes) { root.choose(changes) }
    onResetRequested: root.choose(Model.defaultOptions())
  }
}
