// Pure logic for the widget: which player to show, which site the sound comes
// from and how to print times. No QML types here, so node can test it.

var GLYPHS = {
  youtube: "\u{f05c3}",
  spotify: "\u{f04c7}",
  soundcloud: "\u{f04c0}",
  twitch: "\u{f0543}",
  firefox: "\u{f0239}",
  chrome: "\u{f02af}",
  media: "\u{f075a}"
}

// Pill colour when the cover can't be sampled (no cover, or a remote one).
var TINTS = {
  youtube: "#7f240c",
  spotify: "#46403a"
}

var SITE_HOSTS = [
  ["youtube", ["youtube.com", "youtu.be"]],
  ["spotify", ["open.spotify.com"]],
  ["soundcloud", ["soundcloud.com"]],
  ["twitch", ["twitch.tv"]]
]

// The choices of the right-click menu. The first value of each is the default.
var OPTIONS = {
  titleSize: ["normal", "icon", "short", "long"],
  theme: ["cover", "dark", "light", "omarchy", "glassDark", "glassLight"],
  barColor: ["theme", "cover"],
  pillBackground: [true, false],
  scrollTitle: [true, false],
  waves: [true, false],
  pauseOthers: [true, false]
}

// shell.json is edited by hand too: anything unknown falls back to the default.
function optionValue(name, value) {
  if (value === "true") value = true
  if (value === "false") value = false
  return OPTIONS[name].indexOf(value) === -1 ? OPTIONS[name][0] : value
}

// Every choice as it applies now: picked but not yet saved, saved, or default.
function readOptions(settings, unsaved) {
  var result = {}
  for (var name in OPTIONS) {
    var value = unsaved && unsaved[name] !== undefined ? unsaved[name] : settings ? settings[name] : undefined
    result[name] = optionValue(name, value)
  }
  return result
}

// The widget's whole shell.json entry, as the shell replaces it: defaults are
// left out, keys the menu doesn't know are kept.
function settingsToSave(settings, unsaved) {
  var entry = {}
  var key
  for (key in settings) entry[key] = settings[key]
  for (key in unsaved) entry[key] = unsaved[key]
  delete entry.id
  for (key in OPTIONS)
    if (key in entry && optionValue(key, entry[key]) === OPTIONS[key][0]) delete entry[key]
  return entry
}

function defaultOptions() {
  var result = {}
  for (var name in OPTIONS) result[name] = OPTIONS[name][0]
  return result
}

function glyph(source) {
  return GLYPHS[source] || GLYPHS.media
}

function fallbackTint(source) {
  return TINTS[source] || "#3c3c40"
}

function lower(value) {
  return String(value || "").toLowerCase()
}

function isProxy(player) {
  return lower(player.dbusName).indexOf("playerctld") !== -1 || lower(player.desktopEntry) === "playerctld"
}

// KDE Connect mirrors the phone's own playback as a player on the desktop.
function isRemote(player) {
  return lower(player && player.dbusName).indexOf("kdeconnect") !== -1
}

function hasTrack(player) {
  return !!(player.trackTitle || player.trackArtist)
}

function keyOf(player) {
  return player ? String(player.dbusName || player.identity || "") : ""
}

// Playing beats paused and this computer beats the phone; among equals the one
// that started last (preferredKey) wins. A paused phone player is not shown.
function pickPlayer(players, preferredKey) {
  var best = null
  var bestScore = 0
  for (var i = 0; i < players.length; i++) {
    var p = players[i]
    if (!p || isProxy(p) || !hasTrack(p)) continue
    var remote = isRemote(p)
    var score = p.isPlaying ? (remote ? 6 : 8) : (remote ? 0 : 2)
    if (score === 0) continue
    if (keyOf(p) === preferredKey) score += 1
    if (score > bestScore) {
      best = p
      bestScore = score
    }
  }
  return best
}

// What to pause when `starter` begins to play: one thing at a time on this
// computer. The phone is left alone, in both directions.
function playersToPause(players, starter) {
  var others = []
  if (!starter || isProxy(starter) || isRemote(starter)) return others
  for (var i = 0; i < players.length; i++) {
    var p = players[i]
    if (p && p !== starter && p.isPlaying && p.canPause && !isProxy(p) && !isRemote(p)) others.push(p)
  }
  return others
}

function hostOf(url) {
  var match = /^https?:\/\/(?:[^\/?#@]*@)?([^\/?#:]+)/i.exec(String(url || ""))
  return match ? match[1].toLowerCase() : ""
}

function siteOfHost(host) {
  for (var i = 0; i < SITE_HOSTS.length; i++) {
    var domains = SITE_HOSTS[i][1]
    for (var j = 0; j < domains.length; j++) {
      var d = domains[j]
      if (host === d || host.slice(-d.length - 1) === "." + d) return SITE_HOSTS[i][0]
    }
  }
  return ""
}

// Chromium browsers don't say which page is playing. The window showing the
// track's title does, by its web app class or its " - YouTube" title suffix.
function siteOfWindows(title, windows) {
  if (String(title || "").length < 3) return ""
  for (var i = 0; i < windows.length; i++) {
    var w = windows[i]
    var windowTitle = String(w.title || "")
    if (windowTitle.indexOf(title) === -1) continue
    var appId = lower(w.appId)
    if (appId.indexOf("youtube.com") !== -1 || / - YouTube( Music)?( [-—–|] .*)?$/.test(windowTitle)) return "youtube"
    if (appId.indexOf("open.spotify.com") !== -1) return "spotify"
  }
  return ""
}

// info: { url, desktopEntry, identity, dbusName, title }
function detectSource(info, windows) {
  var app = lower(info.desktopEntry) + " " + lower(info.identity) + " " + lower(info.dbusName)
  var host = hostOf(info.url)
  var site = siteOfHost(host)
  if (site) return site
  if (app.indexOf("spotify") !== -1) return "spotify"
  if (app.indexOf("youtube") !== -1) return "youtube"
  if (!host) {
    site = siteOfWindows(info.title, windows || [])
    if (site) return site
  }
  if (/firefox|zen|librewolf/.test(app)) return "firefox"
  if (/chrom|brave|edge|vivaldi/.test(app)) return "chrome"
  return "media"
}

function cleanText(value) {
  return String(value || "").replace(/[\u0000-\u001f\u007f]+/g, " ").slice(0, 200)
}

// "PRO X 2 Analog Stereo" reads better as "PRO X 2".
function deviceLabel(description) {
  return cleanText(description).replace(/ (Analog|Digital) (Stereo|Mono|Surround [\d.]+)( \(IEC958\))?$/, "")
}

// The big services' picture hosts. Whoever runs a player names its cover, so no
// other address is fetched.
var ART_HOSTS = [
  "i.scdn.co", // Spotify
  "i.ytimg.com", // YouTube
  "i1.sndcdn.com", // SoundCloud
  "cdn-images.dzcdn.net", // Deezer
  "f4.bcbits.com" // Bandcamp
]

// Where a cover is to be taken from: a file on this computer, or one of those
// hosts over https. Anything else gives null, and no cover.
function artJob(url) {
  var text = String(url || "")
  if (text.length > 2048 || /[\u0000-\u001f\u007f]/.test(text)) return null
  var local = /^file:\/\/(\/.*)$/i.exec(text)
  if (local) {
    var path = ""
    try {
      path = decodeURIComponent(local[1])
    } catch (error) {
      return null
    }
    return path.indexOf("\u0000") < 0 ? { kind: "file", source: path } : null
  }
  var remote = /^https:\/\/([^\/?#]*)/i.exec(text)
  if (!remote || ART_HOSTS.indexOf(remote[1].toLowerCase()) < 0 || /[\s\\]/.test(text)) return null
  return { kind: "https", source: text }
}

function pad(n) {
  return n < 10 ? "0" + n : String(n)
}

function formatTime(seconds) {
  var total = Math.max(0, Math.floor(Number(seconds) || 0))
  var h = Math.floor(total / 3600)
  var m = Math.floor((total % 3600) / 60)
  var s = total % 60
  return (h > 0 ? h + ":" : "") + pad(m) + ":" + pad(s)
}

// Live streams report no length, or an absurd one: no seek bar then.
function usableLength(player) {
  if (!player || !player.lengthSupported || !player.positionSupported) return 0
  return player.length > 0 && player.length < 1e9 ? player.length : 0
}

function progress(position, length) {
  if (!(length > 0)) return 0
  return Math.max(0, Math.min(1, position / length))
}

if (typeof module !== "undefined") {
  module.exports = {
    glyph: glyph, fallbackTint: fallbackTint, isProxy: isProxy, isRemote: isRemote,
    pickPlayer: pickPlayer, playersToPause: playersToPause, keyOf: keyOf, hostOf: hostOf, detectSource: detectSource,
    readOptions: readOptions, settingsToSave: settingsToSave, defaultOptions: defaultOptions,
    cleanText: cleanText, deviceLabel: deviceLabel, artJob: artJob, formatTime: formatTime, usableLength: usableLength, progress: progress
  }
}
