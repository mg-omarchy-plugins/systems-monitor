const test = require("node:test")
const assert = require("node:assert")
const Model = require("../Model.js")

const gauges = { id: "mg.system-gauges", name: "System gauges", kinds: ["bar-widget", "page"], entryPoints: { barWidget: "BarWidget.qml", page: "Page.qml" } }
const model = { id: "mg.syncyard-monitor", name: "Syncyard monitor", kinds: ["page"], entryPoints: { page: "ui/Page.qml" } }
const shell = { bar: { layout: { left: [{ id: "mg.system-gauges" }], right: ["omarchy.clock"] } }, plugins: [{ id: "mg.syncyard-monitor" }] }

test("settings: empty, broken and strange files", () => {
  assert.deepEqual(Model.parse(""), {})
  assert.equal(Model.parse("{oops"), null)
  assert.equal(Model.parse("[]"), null)
  assert.deepEqual(Model.parse('{"screen": "TYPE-C", "own": 1}'), { screen: "TYPE-C", own: 1 })
})

test("pages come from enabled plugins that have one, in a fixed order", () => {
  const found = { "gauges-dev3": gauges, other: { id: "x", kinds: ["service"], entryPoints: {} }, model, half: null }
  assert.deepEqual(Model.pages(found, shell), [
    { id: "mg.syncyard-monitor", name: "Syncyard monitor", path: "model/ui/Page.qml" },
    { id: "mg.system-gauges", name: "System gauges", path: "gauges-dev3/Page.qml" }
  ])
  assert.deepEqual(Model.pages(found, { plugins: ["mg.syncyard-monitor"] }).map(page => page.id), ["mg.syncyard-monitor"])
  assert.deepEqual(Model.pages(found, Object.assign({ disabledPlugins: ["mg.system-gauges"] }, shell)).map(page => page.id), ["mg.syncyard-monitor"])
  assert.deepEqual(Model.pages(found, null), [])
})

test("a page stays inside its plugin", () => {
  for (const path of ["../other/Page.qml", "/etc/Page.qml", "", 5, undefined, "http://x/Page.qml", "a\\b.qml"]) {
    const found = { gauges: Object.assign({}, gauges, { entryPoints: { page: path } }) }
    assert.deepEqual(Model.pages(found, shell), [], String(path))
  }
})

test("the page shown, and the one after it", () => {
  const pages = [{ id: "a" }, { id: "b" }, { id: "c" }]
  assert.equal(Model.current(pages, "b").id, "b")
  assert.equal(Model.current(pages, "gone").id, "a")
  assert.equal(Model.current(pages, undefined).id, "a")
  assert.equal(Model.current([], "a"), null)
  assert.equal(Model.after(pages, "a", 1).id, "b")
  assert.equal(Model.after(pages, "c", 1).id, "a")
  assert.equal(Model.after(pages, "a", -1).id, "c")
  assert.equal(Model.after([pages[0]], "a", 1).id, "a")
  assert.equal(Model.after([], "a", 1), null)
})

test("a screen is known by its model, or by its output when that says too little", () => {
  const small = { name: "DP-3", model: "TYPE-C", serialNumber: "SN1" }
  const twin = { name: "DP-4", model: "TYPE-C", serialNumber: "SN2" }
  const bare = { name: "HDMI-A-1", model: "", serialNumber: "" }
  assert.equal(Model.nameOf(small, [small, bare]), "TYPE-C")
  assert.equal(Model.nameOf(small, [small, twin]), "DP-3")
  assert.equal(Model.nameOf(bare, [small, bare]), "HDMI-A-1")
  for (const wanted of ["DP-3", "TYPE-C", "SN1"]) assert.equal(Model.isScreen(wanted, small), true)
  for (const wanted of ["DP-1", "", undefined, 3]) assert.equal(Model.isScreen(wanted, bare), false)
})
