import QtQuick
import qs.Commons
import qs.Commons as Commons

// The colours and shapes of a theme, for the pill and the card. "cover" is the
// phone's own look; "omarchy" follows the desktop's theme.
QtObject {
  id: look

  property string theme: "cover"
  // The cover's darkened tone, and the bar's text colour.
  property color tint: "#3c3c40"
  property color barInk: "white"
  // No pill at all: the icon and title sit straight on the bar, like its other
  // widgets. The card is not affected.
  property bool bare: false

  readonly property bool omarchy: theme === "omarchy"
  readonly property bool glass: theme === "glassDark" || theme === "glassLight"
  readonly property bool light: theme === "light" || theme === "glassLight"
    || (omarchy && Commons.Color.popups.background.hslLightness > 0.5)

  // Hyprland only blurs behind a card when the desktop's theme asks it to, and
  // such a theme makes its own popups see-through. Otherwise the glass stays
  // nearly opaque: text behind a card must never be readable.
  readonly property bool seeThrough: Commons.Color.popups.background.a < 0.85

  // ---- card
  readonly property bool showCover: theme === "cover"
  readonly property color surface: theme === "dark" ? "#161618"
    : theme === "light" ? "#f5f5f7"
    : theme === "glassDark" ? Qt.rgba(0.11, 0.11, 0.12, seeThrough ? 0.62 : 0.95)
    : theme === "glassLight" ? Qt.rgba(1, 1, 1, seeThrough ? 0.68 : 0.95)
    : omarchy ? Commons.Color.popups.background
    : Qt.darker(tint, 1.6)
  readonly property color ink: omarchy ? Commons.Color.popups.text : light ? "#1c1c1e" : theme === "cover" ? "white" : "#f5f5f7"
  readonly property color mutedInk: fade(ink, glass ? 0.75 : 0.6)
  readonly property color accent: omarchy ? Commons.Color.accent : "#e5383b"
  readonly property color track: fade(ink, light ? 0.22 : 0.34)
  readonly property color wave: fade(ink, light ? 0.22 : 0.5)
  readonly property color rim: glass ? Qt.rgba(1, 1, 1, light ? 0.85 : 0.26)
    : theme === "dark" ? Qt.rgba(1, 1, 1, 0.10)
    : theme === "light" ? Qt.rgba(0, 0, 0, 0.10)
    : "transparent"
  // A highlight falling from the top of the glass.
  readonly property color sheen: glass ? Qt.rgba(1, 1, 1, light ? 0.45 : 0.14) : "transparent"
  readonly property real radius: omarchy ? Style.cornerRadius : Style.space(32)
  // Round buttons, except where the desktop's theme has squarer corners.
  readonly property real buttonRadius: omarchy ? Style.cornerRadius : Style.space(23)
  readonly property string font: omarchy ? Style.font.family : "sans-serif"
  readonly property real buttonFill: light ? 0.07 : 0.12

  // ---- pill: it sits on the bar, so it stays opaque enough on any bar
  readonly property color pill: bare ? "transparent"
    : theme === "dark" ? "#1c1c1e"
    : theme === "light" ? "#f2f2f7"
    : theme === "glassDark" ? Qt.rgba(0.11, 0.11, 0.12, 0.72)
    : theme === "glassLight" ? Qt.rgba(1, 1, 1, 0.82)
    : omarchy ? fade(barInk, 0.10)
    : tint
  readonly property color pillInk: bare || omarchy ? barInk : light ? "#1c1c1e" : theme === "cover" ? "white" : "#f5f5f7"
  readonly property color pillRim: bare ? "transparent"
    : glass ? Qt.rgba(1, 1, 1, light ? 0.95 : 0.38)
    : theme === "dark" ? Qt.rgba(1, 1, 1, 0.14)
    : theme === "light" ? Qt.rgba(0, 0, 0, 0.12)
    : omarchy ? fade(barInk, 0.22)
    : "transparent"
  // -1: fully round.
  readonly property real pillRadius: omarchy ? Style.cornerRadius : -1

  function fade(color, alpha) { return Qt.rgba(color.r, color.g, color.b, alpha) }

  // The cover's tone, lifted or lowered until it shows on the card. Grey stays grey.
  function coverAccent(c) {
    var saturation = c.hslSaturation < 0.15 ? c.hslSaturation : Math.max(c.hslSaturation, 0.6)
    return Qt.hsla(Math.max(0, c.hslHue), saturation, light ? 0.42 : 0.6, 1)
  }
}
