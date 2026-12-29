const test = require("node:test")
const assert = require("node:assert/strict")
const { spawnSync, execFileSync } = require("node:child_process")
const fs = require("node:fs")
const os = require("node:os")
const path = require("node:path")
const zlib = require("node:zlib")

const script = path.join(__dirname, "..", "artwork.sh")
const work = fs.mkdtempSync(path.join(os.tmpdir(), "limonaire-test-"))
const folder = path.join(work, "out")
const at = (name) => path.join(work, name)
const copy = (source) => spawnSync("timeout", ["10", "bash", script, "file", source, folder], { encoding: "utf8" })
const picture = (name, size, format) => {
  execFileSync("magick", ["-size", size, "gradient:red-blue", `${format}:${at(name)}`])
  return at(name)
}

// A few bytes that declare a picture of any size.
function pngDeclaring(width, height) {
  const chunk = (type, data) => {
    const body = Buffer.concat([Buffer.from(type), data])
    const out = Buffer.alloc(body.length + 8)
    out.writeUInt32BE(data.length, 0)
    body.copy(out, 4)
    out.writeUInt32BE(zlib.crc32(body), body.length + 4)
    return out
  }
  const header = Buffer.from([0, 0, 0, 0, 0, 0, 0, 0, 8, 2, 0, 0, 0])
  header.writeUInt32BE(width, 0)
  header.writeUInt32BE(height, 4)
  return Buffer.concat([
    Buffer.from("89504e470d0a1a0a", "hex"), chunk("IHDR", header),
    chunk("IDAT", zlib.deflateSync(Buffer.alloc(64))), chunk("IEND", Buffer.alloc(0))
  ])
}

test.after(() => fs.rmSync(work, { recursive: true, force: true }))

test("png, jpeg and webp give a copy of at most 1024 px", () => {
  for (const format of ["png", "jpeg", "webp"]) {
    const result = copy(picture("cover." + format, "1600x900", format))
    assert.equal(result.status, 0, result.stderr)
    const made = result.stdout.trim()
    assert.equal(execFileSync("magick", ["identify", "-format", "%m %wx%h", made], { encoding: "utf8" }), "JPEG 1024x576")
    fs.unlinkSync(made)
  }
  assert.deepEqual(fs.readdirSync(folder), [])
})

test("a small cover is not blown up", () => {
  const made = copy(picture("small.jpg", "480x360", "jpeg")).stdout.trim()
  assert.equal(execFileSync("magick", ["identify", "-format", "%wx%h", made], { encoding: "utf8" }), "480x360")
  fs.unlinkSync(made)
})

test("a very large jpeg still gives a cover", () => {
  const made = copy(picture("large.jpg", "5000x5000", "jpeg")).stdout.trim()
  assert.equal(execFileSync("magick", ["identify", "-format", "%wx%h", made], { encoding: "utf8" }), "1024x1024")
  fs.unlinkSync(made)
})

test("what is not a reasonable picture gives nothing and leaves nothing", () => {
  const whole = fs.readFileSync(picture("whole.png", "64x64", "png"))
  fs.writeFileSync(at("padded.png"), Buffer.concat([whole, Buffer.alloc(8 * 1024 * 1024)]))
  fs.writeFileSync(at("cut.png"), whole.subarray(0, 40))
  fs.writeFileSync(at("huge.png"), pngDeclaring(20000, 20000))
  fs.writeFileSync(at("drawing.png"), '<svg xmlns="http://www.w3.org/2000/svg" width="9" height="9"/>')
  fs.writeFileSync(at("script.jpg"), "push graphic-context\nviewbox 0 0 9 9\npop graphic-context\n")
  fs.writeFileSync(at("empty.png"), "")
  execFileSync("mkfifo", [at("pipe")])
  const refused = ["padded.png", "cut.png", "huge.png", "drawing.png", "script.jpg", "empty.png", "pipe", "missing"]
    .map(at).concat("/dev/zero", work)
  for (const source of refused) {
    const result = copy(source)
    assert.notEqual(result.status, 0, source)
    assert.notEqual(result.status, 124, source + " ran out of time")
    assert.equal(result.stdout, "", source)
  }
  assert.deepEqual(fs.readdirSync(folder), [])
})
