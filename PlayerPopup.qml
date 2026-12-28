// The shell's PopupCard draws its own background and corners. The phone card
// is full-bleed with large corners, so this keeps PopupCard's anchoring and
// dismissal around a bare surface. Adapted from Omarchy's Ui/PopupCard.qml (MIT).
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.Commons

PopupWindow {
  id: root

  required property Item anchorItem
  required property QtObject bar
  property var owner: null
  property bool open: false
  property int cardWidth: Style.space(440)
  property int cardHeight: Style.space(188)
  property color surfaceColor: "#141416"
  default property alias content: surface.data

  readonly property var anchorWindow: anchorItem ? anchorItem.QsWindow.window : null

  visible: open || surface.opacity > 0
  color: "transparent"
  mask: Region { item: root.open ? surface : null }
  implicitWidth: cardWidth
  implicitHeight: cardHeight

  onOpenChanged: {
    if (!bar) return
    if (open) bar.requestPopout(owner)
    else if (bar.activePopout === owner) bar.releasePopout(owner)
  }

  HyprlandFocusGrab {
    active: root.open
    windows: root.anchorWindow ? [root, root.anchorWindow] : [root]
    onCleared: root.owner.close()
  }

  anchor {
    window: root.anchorWindow
    adjustment: PopupAdjustment.Slide
    edges: Edges.Top | Edges.Left
    gravity: Edges.Bottom | Edges.Right
    rect.width: 1
    rect.height: 1

    onAnchoring: {
      var target = root.anchorItem
      var window = root.anchorWindow
      if (!target || !window || !root.bar) return

      var margin = Style.gapsOut
      var x = target.width / 2 - root.implicitWidth / 2
      var y = target.height + margin
      if (root.bar.position === "bottom") {
        y = -root.implicitHeight - margin
      } else if (root.bar.position === "left" || root.bar.position === "right") {
        x = root.bar.position === "left" ? target.width + margin : -root.implicitWidth - margin
        y = target.height / 2 - root.implicitHeight / 2
      }

      var point = window.contentItem.mapFromItem(target, x, y)
      if (root.bar.position === "top" || root.bar.position === "bottom")
        point.x = Math.max(margin, Math.min(point.x, window.width - root.implicitWidth - margin))
      else
        point.y = Math.max(margin, Math.min(point.y, window.height - root.implicitHeight - margin))

      root.anchor.rect.x = Math.round(point.x)
      root.anchor.rect.y = Math.round(point.y)
    }
  }

  ClippingRectangle {
    id: surface
    anchors.fill: parent
    radius: Style.space(32)
    color: root.surfaceColor

    property real shown: root.open ? 1 : 0
    Behavior on shown {
      id: showing
      NumberAnimation {
        duration: Style.duration(showing.targetValue > 0 ? 180 : 120)
        easing.type: Easing.Bezier
        easing.bezierCurve: Style.easeOut
      }
    }
    opacity: shown
    scale: 0.97 + 0.03 * shown
    transformOrigin: !root.bar || root.bar.position === "top" ? Item.Top
      : root.bar.position === "bottom" ? Item.Bottom
      : root.bar.position === "left" ? Item.Left : Item.Right
  }
}
