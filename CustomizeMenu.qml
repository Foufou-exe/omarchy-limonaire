import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// The right-click menu: what the pill and the card look like and do. It only
// shows the choices it is given and says which one was picked.
PopupCard {
  id: root

  property var options: ({})
  property var strings: null
  signal chosen(var changes)
  signal resetRequested()

  function t(key) { return strings ? strings.t(key) : key }

  contentWidth: fittedContentWidth(Style.space(340))
  contentHeight: fittedContentHeight(column.implicitHeight)

  component Caption: Text {
    textFormat: Text.PlainText
    color: Commons.Color.popups.text
    font.family: Style.font.family
    font.pixelSize: Style.font.body
  }

  // One setting with a few named values, shown as buttons that wrap.
  component Choice: Column {
    id: choice
    property string name: ""
    property var values: []
    width: column.width
    spacing: Style.space(4)

    Caption { text: root.t(choice.name) }
    Flow {
      objectName: choice.name
      width: parent.width
      spacing: Style.space(6)

      Repeater {
        model: choice.values
        Button {
          required property string modelData
          text: root.t(modelData)
          selected: root.options[choice.name] === modelData
          bordered: true
          foreground: Commons.Color.popups.text
          onClicked: {
            var changes = {}
            changes[choice.name] = modelData
            root.chosen(changes)
          }
        }
      }
    }
  }

  component Switch: Toggle {
    id: toggle
    property string name: ""
    objectName: name
    width: column.width
    label: root.t(name)
    titleSize: Style.font.body
    foreground: Commons.Color.popups.text
    implicitHeight: Style.space(38)
    checked: root.options[name] === true
    onClicked: {
      var changes = {}
      changes[toggle.name] = !toggle.checked
      root.chosen(changes)
    }
  }

  Column {
    id: column
    width: parent.width
    spacing: Style.space(10)

    Caption {
      text: root.t("customize")
      font.pixelSize: Style.font.subtitle
      font.bold: true
    }

    Choice { name: "titleSize"; values: ["icon", "short", "normal", "long"] }
    Choice { name: "theme"; values: ["cover", "dark", "light", "omarchy", "glassDark", "glassLight"] }
    Choice { name: "barColor"; values: ["theme", "cover"] }

    PanelSeparator { width: parent.width }

    Switch { name: "pillBackground" }
    Switch { name: "scrollTitle" }
    Switch { name: "waves" }
    Switch { name: "pauseOthers" }

    Button {
      objectName: "reset"
      text: root.t("reset")
      bordered: true
      foreground: Commons.Color.popups.text
      onClicked: root.resetRequested()
    }
  }
}
