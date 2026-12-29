const test = require("node:test")
const assert = require("node:assert/strict")
const fs = require("node:fs")
const path = require("node:path")
const Model = require("../PlayerModel.js")

const player = (over) => Object.assign({ dbusName: "org.mpris.MediaPlayer2.a", trackTitle: "Song", isPlaying: false }, over)

test("the page address names the site", () => {
  const zen = { identity: "Zen", desktopEntry: "zen" }
  assert.equal(Model.detectSource({ ...zen, url: "https://www.youtube.com/watch?v=1" }, []), "youtube")
  assert.equal(Model.detectSource({ ...zen, url: "https://music.youtube.com/watch?v=1" }, []), "youtube")
  assert.equal(Model.detectSource({ ...zen, url: "https://open.spotify.com/track/1" }, []), "spotify")
  assert.equal(Model.detectSource({ ...zen, url: "https://example.org/" }, []), "firefox")
})

test("a lookalike domain is not the site", () => {
  assert.equal(Model.detectSource({ url: "https://notyoutube.com/x", identity: "Zen" }, []), "firefox")
  assert.equal(Model.detectSource({ url: "https://youtube.com@evil.example/x", identity: "Zen" }, []), "firefox")
})

test("without an address the window showing the title decides", () => {
  const chrome = { identity: "Chrome", title: "Self Care" }
  const webapp = [{ appId: "chrome-youtube.com__-Default", title: "Self Care" }]
  const tab = [{ appId: "google-chrome", title: "Self Care - YouTube - Google Chrome" }]
  const other = [{ appId: "chrome-youtube.com__-Default", title: "Another video" }]
  assert.equal(Model.detectSource(chrome, webapp), "youtube")
  assert.equal(Model.detectSource(chrome, tab), "youtube")
  assert.equal(Model.detectSource(chrome, other), "chrome")
})

test("the desktop app is recognised by its name", () => {
  assert.equal(Model.detectSource({ desktopEntry: "spotify" }, []), "spotify")
})

test("playing beats paused, and the last one started wins", () => {
  const a = player({ dbusName: "a", isPlaying: true })
  const b = player({ dbusName: "b", isPlaying: true })
  const c = player({ dbusName: "c" })
  assert.equal(Model.pickPlayer([c, a, b], "b"), b)
  assert.equal(Model.pickPlayer([c, a], "c"), a)
  assert.equal(Model.pickPlayer([c], ""), c)
})

test("this computer beats the phone, and a paused phone is hidden", () => {
  const phone = player({ dbusName: "org.mpris.MediaPlayer2.kdeconnect.x", isPlaying: true })
  const local = player({ dbusName: "a", isPlaying: true })
  assert.equal(Model.pickPlayer([phone, local], phone.dbusName), local)
  assert.equal(Model.pickPlayer([{ ...phone, isPlaying: false }], ""), null)
})

test("proxies and empty players are ignored", () => {
  assert.equal(Model.pickPlayer([player({ dbusName: "org.mpris.MediaPlayer2.playerctld" }), player({ trackTitle: "" })], ""), null)
})

test("starting a player pauses the others on this computer", () => {
  const playing = (dbusName, over) => player({ dbusName, isPlaying: true, canPause: true, ...over })
  const started = playing("new")
  const other = playing("other")
  const idle = playing("idle", { isPlaying: false })
  const phone = playing("org.mpris.MediaPlayer2.kdeconnect.x")
  const proxy = playing("org.mpris.MediaPlayer2.playerctld")
  const stuck = playing("stuck", { canPause: false })
  assert.deepEqual(Model.playersToPause([started, other, idle, phone, proxy, stuck], started), [other])
  assert.deepEqual(Model.playersToPause([started, other, phone], phone), [])
  assert.deepEqual(Model.playersToPause([started, other, proxy], proxy), [])
})

test("times and progress", () => {
  assert.equal(Model.formatTime(30), "00:30")
  assert.equal(Model.formatTime(188), "03:08")
  assert.equal(Model.formatTime(3723), "1:02:03")
  assert.equal(Model.formatTime(undefined), "00:00")
  assert.equal(Model.progress(30, 0), 0)
  assert.equal(Model.progress(300, 200), 1)
})

test("the output name drops the sound card jargon", () => {
  assert.equal(Model.deviceLabel("PRO X 2 LIGHTSPEED Analog Stereo"), "PRO X 2 LIGHTSPEED")
  assert.equal(Model.deviceLabel("HDMI Digital Stereo (IEC958)"), "HDMI")
  assert.equal(Model.deviceLabel("WH-1000XM5"), "WH-1000XM5")
})

test("a missing or absurd length hides the seek bar", () => {
  const timed = { lengthSupported: true, positionSupported: true, length: 188 }
  assert.equal(Model.usableLength(timed), 188)
  assert.equal(Model.usableLength({ ...timed, length: 9.2e12 }), 0)
  assert.equal(Model.usableLength({ ...timed, positionSupported: false }), 0)
  assert.equal(Model.usableLength(null), 0)
})

test("player text and cover address are bounded", () => {
  assert.equal(Model.cleanText("a\nb"), "a b")
  assert.equal(Model.cleanText("x".repeat(500)).length, 200)
})

test("a cover comes from a file or from a known host over https", () => {
  assert.deepEqual(Model.artJob("file:///tmp/My%20Music/a.png"), { kind: "file", source: "/tmp/My Music/a.png" })
  const spotify = "https://i.scdn.co/image/ab67616d0000b273"
  assert.deepEqual(Model.artJob(spotify), { kind: "https", source: spotify })
  for (const refused of [
    "", "/tmp/a.png", "file://server/share/a.png", "file:///tmp/%E0%A4%A", "file:///tmp/a%00.png",
    "http://i.scdn.co/image/a", "https://192.168.1.1/a.png", "https://localhost/a.png",
    "https://i.scdn.co.evil.example/a", "https://i.scdn.co@evil.example/a", "https://evil.example@i.scdn.co/a",
    "https://i.scdn.co:8443/a", "https://evil.example\\@i.scdn.co/a", "https://i.scdn.co/a b",
    "data:image/png;base64,AAAA", "ftp://i.scdn.co/a", "https://i.scdn.co/" + "a".repeat(3000)
  ]) assert.equal(Model.artJob(refused), null, refused)
})

test("every language has every string", () => {
  const dir = path.join(__dirname, "..", "i18n")
  const keys = (file) => Object.keys(JSON.parse(fs.readFileSync(path.join(dir, file)))).sort()
  for (const file of fs.readdirSync(dir)) assert.deepEqual(keys(file), keys("en.json"), file)
})

test("menu choices: unsaved beats saved beats default, nonsense is ignored", () => {
  const read = Model.readOptions({ titleSize: "long", theme: "pink", pauseOthers: "false" }, { titleSize: "icon" })
  assert.equal(read.titleSize, "icon")
  assert.equal(read.theme, "cover")
  assert.equal(read.pauseOthers, false)
  assert.equal(read.waves, true)
  assert.deepEqual(Model.readOptions(undefined, {}), Model.defaultOptions())
})

test("the pill background is on unless turned off", () => {
  assert.equal(Model.readOptions({}, {}).pillBackground, true)
  assert.equal(Model.readOptions({ pillBackground: "false" }, {}).pillBackground, false)
  assert.deepEqual(Model.settingsToSave({ id: "x" }, { pillBackground: false }), { pillBackground: false })
  assert.deepEqual(Model.settingsToSave({ pillBackground: false }, { pillBackground: true }), {})
})

test("saving keeps unknown keys and leaves defaults out", () => {
  const saved = { id: "x", mine: 1, titleSize: "long", waves: false }
  assert.deepEqual(Model.settingsToSave(saved, { titleSize: "normal", theme: "glassDark" }),
    { mine: 1, waves: false, theme: "glassDark" })
  assert.deepEqual(Model.settingsToSave(saved, Model.defaultOptions()), { mine: 1 })
})
