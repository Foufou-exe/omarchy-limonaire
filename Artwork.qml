// The cover as a picture of the plugin's own: artwork.sh takes what the player
// names, checks it and writes a small copy. Nothing else opens that address.
import QtQuick
import Quickshell
import Quickshell.Io
import "PlayerModel.js" as Model

Item {
  id: root
  visible: false

  // What the player names.
  property string url: ""
  // A remote cover is only fetched while it is to be shown.
  property bool fetchRemote: false

  // The copy to draw, or "" without a cover.
  readonly property string source: file === "" ? "" : "file://" + file
  // Whether the copy was made from a file on this computer.
  property bool local: false

  property string file: ""
  property string fileUrl: "" // the address `file` was made from
  property string jobUrl: "" // the address being worked on
  property bool jobLocal: false
  property string failedUrl: ""

  readonly property string folder: Quickshell.env("XDG_RUNTIME_DIR") + "/limonaire"
  readonly property string script: decodeURIComponent(String(Qt.resolvedUrl("artwork.sh")).replace(/^file:\/\//, ""))

  onUrlChanged: {
    failedUrl = ""
    refresh()
  }
  // Showing the card tries again what failed, without a network for instance.
  onFetchRemoteChanged: {
    if (fetchRemote) failedUrl = ""
    refresh()
  }
  Component.onCompleted: refresh()
  Component.onDestruction: remove(file)

  function remove(path) {
    if (path !== "") Quickshell.execDetached(["rm", "-f", "--", path])
  }

  function show(path, from, isLocal) {
    var previous = file
    local = isLocal
    fileUrl = from
    file = path
    if (previous !== path) remove(previous)
  }

  // The previous cover stays while the next one is made.
  function refresh() {
    if (file !== "" && url === fileUrl) return
    var job = Model.artJob(url)
    if (!job || url === failedUrl || (job.kind === "https" && !fetchRemote)) {
      show("", "", false)
      return
    }
    if (worker.running) {
      // Stopped if it is for another track: its end starts this one.
      if (jobUrl !== url) worker.running = false
      return
    }
    jobUrl = url
    jobLocal = job.kind === "file"
    worker.command = ["timeout", "8", "bash", script, job.kind, job.source, folder]
    worker.running = true
  }

  Process {
    id: worker
    stdout: StdioCollector {
      id: printed
      waitForEnd: true
    }
    onExited: function(code) {
      var path = code === 0 ? String(printed.text).trim() : ""
      if (root.jobUrl !== root.url) {
        root.remove(path)
        Qt.callLater(root.refresh)
      } else if (path !== "") {
        root.show(path, root.jobUrl, root.jobLocal)
      } else {
        root.failedUrl = root.jobUrl
        root.show("", "", false)
      }
    }
  }
}
