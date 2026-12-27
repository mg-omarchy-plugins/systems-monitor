// Shared by the QML and the tests, so it knows nothing of Qt.

function isObject(value) { return !!value && typeof value === "object" && !Array.isArray(value) }

// The settings as they are. Null when the file cannot be read as ours.
function parse(text) {
  if (!String(text || "").trim()) return {}
  try {
    var data = JSON.parse(text)
    return isObject(data) ? data : null
  } catch (error) { return null }
}

// ---- pages

// As Omarchy has it: a plugin is on when shell.json names it, on the bar or not.
function isEnabled(shell, id) {
  if (!isObject(shell)) return false
  if (Array.isArray(shell.disabledPlugins) && shell.disabledPlugins.indexOf(id) >= 0) return false
  var layout = isObject(shell.bar) && isObject(shell.bar.layout) ? shell.bar.layout : {}
  return Object.keys(layout).map(function(section) { return layout[section] }).concat([shell.plugins]).some(function(entries) {
    return Array.isArray(entries) && entries.some(function(entry) { return (isObject(entry) ? entry.id : entry) === id })
  })
}

function isSafePath(path) {
  return typeof path === "string" && /^[\w][\w. \/-]*\.qml$/.test(path) && path.indexOf("..") < 0
}

// The pages of the plugins that are on, from their manifests by folder:
// [{ id, name, path }], the path from the folder all plugins are in.
function pages(manifests, shell) {
  return Object.keys(manifests).filter(function(folder) {
    var manifest = manifests[folder]
    return isObject(manifest) && Array.isArray(manifest.kinds) && manifest.kinds.indexOf("page") >= 0
      && isObject(manifest.entryPoints) && isSafePath(manifest.entryPoints.page) && isEnabled(shell, manifest.id)
  }).map(function(folder) {
    var manifest = manifests[folder]
    return { id: manifest.id, name: String(manifest.name || manifest.id), path: folder + "/" + manifest.entryPoints.page }
  }).sort(function(a, b) { return a.id < b.id ? -1 : a.id > b.id ? 1 : 0 })
}

function indexOf(pages, id) {
  for (var i = 0; i < pages.length; i++) if (pages[i].id === id) return i
  return -1
}

// The one last shown, or the first when that is gone.
function current(pages, id) { return pages[Math.max(0, indexOf(pages, id))] || null }

function after(pages, id, step) {
  return pages.length > 0 ? pages[(Math.max(0, indexOf(pages, id)) + step + pages.length) % pages.length] : null
}

// ---- screens

// Its model stays right on another port, but two of a kind only differ by it.
function nameOf(screen, screens) {
  var alike = screens.filter(function(other) { return other.model === screen.model })
  return screen.model && alike.length === 1 ? screen.model : screen.name
}

function isScreen(wanted, screen) {
  return !!wanted && !!screen && [screen.name, screen.model, screen.serialNumber].indexOf(wanted) >= 0
}

if (typeof module !== "undefined") module.exports = {
  parse: parse, pages: pages, current: current, after: after, nameOf: nameOf, isScreen: isScreen
}
