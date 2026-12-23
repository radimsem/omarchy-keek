// Run: node tests/js/history.test.js
const fs = require("fs")
const path = require("path")
const assert = require("assert")

const src = fs.readFileSync(path.join(__dirname, "..", "..", "lib", "Model.js"), "utf8").replace(/^\.pragma library\s*/, "")
const mod = { exports: {} }
new Function("module", src)(mod)
const M = mod.exports

let failed = 0
function test(name, fn) {
  try { fn(); console.log("ok   " + name) } catch (e) { failed++; console.log("FAIL " + name + "\n     " + e.message) }
}

const TODAY = new Date(2026, 11, 7)

function historyJson(entries, version) {
  return JSON.stringify({ version: version === undefined ? 1 : version, sessions: entries })
}

function evidence(video, raw) {
  const out = [{ kind: "verdict_report", path: "/v/report.md", size: { bytes: 9 } }]
  if (video) out.push({ kind: "verification_video", path: video, size: { bytes: 123 } })
  if (raw) out.push({ kind: "raw_recording", path: raw, size: { bytes: 1 } })
  out.push({ kind: "action_log", path: "/v/actions", size: { files: 88 } })
  return out
}

function entry(date, verdict, record, fields) {
  return Object.assign({
    project: "billing", date: date, stem: "billing_14-03-22_" + verdict, verdict: verdict,
    folder: "/home/u/Videos/keek/billing/" + date, evidence: evidence("/v/verification.mp4", "/v/raw.mp4"), record: record
  }, fields)
}

function full(date, verdict, ranMs, fields) {
  const record = { kind: "full", ran_ms: ranMs, close: { goal: "g", revision: { branch: "feat/42-invoice-pdf", commit: "9c0a713", dirty: false } } }
  return entry(date, verdict, record, fields)
}

function namesOnly(date, verdict, fields) {
  return entry(date, verdict, { kind: "names_only" }, fields)
}

function unreadable(date, verdict, fields) {
  return entry(date, verdict, { kind: "unreadable", reason: "bad json" }, Object.assign({ evidence: [] }, fields))
}

function parsed(entries) {
  return M.parseHistory(historyJson(entries)).entries
}

test("history lists entries with their day, verdict and ran time", () => {
  const rows = M.historyRows(parsed([full("2026-12-07", "needs_fixes", 408000), namesOnly("2026-12-06", "pass")]), TODAY)
  assert.deepStrictEqual(rows.map((r) => r.head ? r.day : r.verdictLabel + r.detail), ["Today", "Needs fixes · ran 6:48", "Yesterday", "Pass"])
})

test("one day heading precedes all of that day's entries", () => {
  const rows = M.historyRows(parsed([full("2026-12-07", "pass", 1000), namesOnly("2026-12-07", "pass"), namesOnly("2026-12-05", "pass")]), TODAY)
  assert.deepStrictEqual(rows.map((r) => r.head ? "head" : "item"), ["head", "item", "item", "head", "item"])
  assert.strictEqual(rows[0].head, true)
  assert.strictEqual(rows[1].item, true)
})

test("a full record carries its branch, ran time, folder and kind", () => {
  const e = parsed([full("2026-12-07", "pass", 408000)])[0]
  assert.deepStrictEqual([e.project, e.branch, e.date, e.verdict, e.kind, e.ranMs, e.folder],
    ["billing", "feat/42-invoice-pdf", "2026-12-07", "pass", "full", 408000, "/home/u/Videos/keek/billing/2026-12-07"])
})

test("a full record with a null branch reads as an empty branch", () => {
  const record = { kind: "full", ran_ms: 5000, close: { revision: { branch: null, commit: "abc" } } }
  assert.strictEqual(parsed([entry("2026-12-07", "pass", record)])[0].branch, "")
})

test("a names-only entry has no branch and no ran time", () => {
  const e = parsed([namesOnly("2026-12-07", "pass")])[0]
  assert.deepStrictEqual([e.kind, e.branch, e.ranMs], ["names_only", "", null])
})

test("a names-only entry shows the branch keek read from its report", () => {
  const record = { kind: "names_only", branch: "fix/128-laptop-widths" }
  const e = parsed([entry("2026-12-07", "pass", record)])[0]
  assert.deepStrictEqual([e.kind, e.branch, e.ranMs], ["names_only", "fix/128-laptop-widths", null])
})

test("play video takes the verification video, else the raw recording", () => {
  const both = parsed([full("2026-12-07", "pass", 1000, { evidence: evidence("/v/verification.mp4", "/v/raw.mp4") })])[0]
  const rawOnly = parsed([full("2026-12-07", "pass", 1000, { evidence: evidence(null, "/v/raw.mp4") })])[0]
  const neither = parsed([full("2026-12-07", "pass", 1000, { evidence: evidence(null, null) })])[0]
  assert.strictEqual(both.video, "/v/verification.mp4")
  assert.strictEqual(rawOnly.video, "/v/raw.mp4")
  assert.strictEqual(neither.video, null)
})

test("an unreadable session opens its folder only", () => {
  const e = parsed([unreadable("2026-12-07", "incomplete")])[0]
  assert.strictEqual(e.video, null)
  assert.strictEqual(e.folder, "/home/u/Videos/keek/billing/2026-12-07")
  const rows = M.historyRows([e], TODAY)
  assert.strictEqual(rows[1].detail, " · Timeline unreadable")
})

test("a names-only entry shows no detail", () => {
  assert.strictEqual(M.historyRows(parsed([namesOnly("2026-12-07", "pass")]), TODAY)[1].detail, "")
})

test("an unknown history version asks for a widget update", () => {
  assert.deepStrictEqual(M.parseHistory(historyJson([], 2)), { error: "This keek lists history in a newer format. Update the keek widget." })
  assert.strictEqual(M.HISTORY_VERSION, 1)
})

test("history that is not readable reports an error", () => {
  const error = { error: "Couldn't read keek's history." }
  assert.deepStrictEqual(M.parseHistory("not json"), error)
  assert.deepStrictEqual(M.parseHistory(""), error)
  assert.deepStrictEqual(M.parseHistory("[]"), error)
  assert.deepStrictEqual(M.parseHistory("{\"version\":1}"), error)
  assert.deepStrictEqual(M.parseHistory("{\"version\":1,\"sessions\":{}}"), error)
})

test("an empty history has no entries and no rows", () => {
  assert.deepStrictEqual(M.parseHistory(historyJson([])), { entries: [] })
  assert.deepStrictEqual(M.historyRows([], TODAY), [])
})

test("day headings read Today, Yesterday, a day and month, or a full date", () => {
  assert.strictEqual(M.dayHeading("2026-12-07", TODAY), "Today")
  assert.strictEqual(M.dayHeading("2026-12-06", TODAY), "Yesterday")
  assert.strictEqual(M.dayHeading("2026-12-05", TODAY), "5 December")
  assert.strictEqual(M.dayHeading("2025-12-30", TODAY), "30 December 2025")
})

test("yesterday crosses a month and a year boundary", () => {
  assert.strictEqual(M.dayHeading("2026-11-30", new Date(2026, 11, 1)), "Yesterday")
  assert.strictEqual(M.dayHeading("2025-12-31", new Date(2026, 0, 1)), "Yesterday")
})

test("ran time reads m:ss under an hour and h:mm:ss from an hour", () => {
  const detail = (ms) => M.historyRows(parsed([full("2026-12-07", "pass", ms)]), TODAY)[1].detail
  assert.strictEqual(detail(408000), " · ran 6:48")
  assert.strictEqual(detail(3723000), " · ran 1:02:03")
  assert.strictEqual(detail(3600000), " · ran 1:00:00")
  assert.strictEqual(detail(59999), " · ran 0:59")
  assert.strictEqual(detail(0), " · ran 0:00")
})

test("verdict labels", () => {
  assert.deepStrictEqual(["pass", "needs_fixes", "partly_verified", "incomplete"].map(M.verdictLabel),
    ["Pass", "Needs fixes", "Partly verified", "Incomplete"])
})

test("with no sessions the button is dimmed and a click switches nothing", () => {
  assert.strictEqual(M.buttonState([], false), "none")
  assert.strictEqual(M.buttonState([], true), "none")
  assert.deepStrictEqual(M.buttonDispatches([], false, null), [])
  assert.deepStrictEqual(M.buttonDispatches([], true, M.recordWorkspace(null, 3, "3")), [])
  assert.strictEqual(M.ariaLabel("none", 0), "keek, no sessions open. Click to show history.")
})

test("an empty or missing Bar State leaves the button without sessions", () => {
  assert.strictEqual(M.buttonState(M.parseBarState(""), false), "none")
})

test("the open tab counts the sessions on the Agents Workspace", () => {
  assert.strictEqual(M.openTabLabel(0), "Open · 0")
  assert.strictEqual(M.openTabLabel(2), "Open · 2")
  assert.strictEqual(M.NO_SESSIONS, "No sessions open.")
})

test("a history failure shows the first non-empty line of stderr", () => {
  assert.strictEqual(M.historyError("\n  keek history failed: no store  \nsecond\n"), "Couldn't list sessions: keek history failed: no store")
})

test("a history failure with no stderr still says what happened", () => {
  assert.strictEqual(M.historyError(""), "Couldn't list sessions: keek history exited without a message.")
  assert.strictEqual(M.historyError(" \n\n"), M.historyError(""))
  assert.strictEqual(M.historyError(undefined), M.historyError(""))
})

test("a keek that can't be run says where to look", () => {
  assert.strictEqual(M.HISTORY_NOT_RUN, "Couldn't list sessions: keek could not be run. Check that keek is on the shell's PATH.")
})

test("unsafe video and folder paths are rejected", () => {
  const bad = [
    "relative/video.mp4",
    "./video.mp4",
    "-e",
    "--help",
    "http://example.com/video.mp4",
    "https://example.com/video.mp4",
    "file:///home/u/video.mp4",
    "/v/bad\nline.mp4",
    "/v/bad\rline.mp4",
    "/v/bad\u0000byte.mp4",
    "/v/bad\u001besc.mp4",
    "/v/bad\u007fdel.mp4"
  ]
  for (const p of bad) {
    const e = parsed([full("2026-12-07", "pass", 1000, { folder: p, evidence: evidence(p, p) })])[0]
    assert.strictEqual(e.video, null, "video should reject " + JSON.stringify(p))
    assert.strictEqual(e.folder, "", "folder should reject " + JSON.stringify(p))
  }
})

test("an unsafe verification video falls back to a safe raw recording", () => {
  const e = parsed([full("2026-12-07", "pass", 1000, { evidence: evidence("https://example.com/v.mp4", "/v/raw.mp4") })])[0]
  assert.strictEqual(e.video, "/v/raw.mp4")
})

test("safe absolute paths with spaces or unicode are kept", () => {
  const video = "/home/u/Videos/keek/my app/záznam.mp4"
  const folder = "/home/u/Videos/keek/my app/2026-12-07"
  const e = parsed([full("2026-12-07", "pass", 1000, { folder: folder, evidence: evidence(video, null) })])[0]
  assert.strictEqual(e.video, video)
  assert.strictEqual(e.folder, folder)
})

if (failed) { console.log(failed + " failed"); process.exit(1) }
