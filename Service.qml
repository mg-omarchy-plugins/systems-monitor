import QtQuick
import Qt.labs.folderlistmodel
import QtQml.Models
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import "Model.js" as Model

// Keeps one screen for pages, and knows which page is on it. The pages belong
// to other plugins: any that is enabled and has the kind "page".
Item {
  id: root

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }
  readonly property alias strings: strings
  readonly property string folder: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/omarchy"

  // ---- settings: the screen, and the page last shown

  property var settings: null
  // Set while the file cannot be read as ours, so it is never written over.
  property bool locked: false

  FileView {
    id: file
    path: root.folder + "/systems-monitor.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: {
      var parsed = Model.parse(text())
      root.locked = !parsed
      if (parsed) root.settings = parsed
      else console.warn("mg.systems-monitor: " + path + " is not valid, so it is not used")
    }
    onLoadFailed: function(error) {
      root.locked = error !== FileViewError.FileNotFound
      if (!root.locked) root.settings = {}
    }
  }
  function save(changes) {
    settings = Object.assign({}, settings, changes)
    if (!locked) file.setText(JSON.stringify(settings, null, 2) + "\n")
  }

  // ---- pages

  property var manifests: ({})
  property var shellConfig: null
  readonly property var pages: Model.pages(manifests, shellConfig)
  readonly property var page: Model.current(pages, settings ? settings.page : "")
  // Text, so that a page is only loaded anew when it is another one.
  readonly property string pageUrl: page ? Util.fileUrl(folder + "/plugins/" + page.path) : ""

  function note(name, manifest) {
    var next = Object.assign({}, manifests)
    if (manifest) next[name] = manifest
    else delete next[name]
    manifests = next
  }

  FileView {
    path: root.folder + "/shell.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.shellConfig = Model.parse(text()) || root.shellConfig
  }
  FolderListModel {
    id: folders
    folder: Util.fileUrl(root.folder + "/plugins")
    showFiles: false
    showDirs: true
  }
  Instantiator {
    model: folders
    delegate: FileView {
      required property string fileName
      path: root.folder + "/plugins/" + fileName + "/manifest.json"
      watchChanges: true
      printErrors: false
      onFileChanged: reload()
      onLoaded: root.note(fileName, Model.parse(text()))
      onLoadFailed: root.note(fileName, null)
      Component.onDestruction: root.note(fileName, null)
    }
  }

  function step(by) {
    var next = Model.after(pages, page ? page.id : "", by)
    if (next) save({ page: next.id })
    return next ? next.name : ""
  }

  ShellIpc {
    target: "mg.systems-monitor"

    function next(): string { return root.step(1) }
    function previous(): string { return root.step(-1) }
    function show(id: string): bool {
      if (!root.pages.some(function(page) { return page.id === id })) return false
      root.save({ page: id })
      return true
    }
    // Asked again while it is open, it closes.
    function chooseScreen(): void {
      if (root.asking) root.choose(null)
      else root.choosing = true
    }
  }

  // ---- the screen

  Variants {
    model: Quickshell.screens.filter(function(screen) { return !!root.settings && Model.isScreen(root.settings.screen, screen) })
    delegate: Component { Display { host: root } }
  }

  // Asked once by itself, until there is any answer.
  property bool choosing: false
  readonly property bool asking: choosing || (!!settings && !locked && settings.screen === undefined)

  function choose(screen) {
    choosing = false
    if (screen) save({ screen: Model.nameOf(screen, Quickshell.screens) })
    else if (settings.screen === undefined) save({ screen: "" })
  }

  Variants {
    model: root.asking ? Quickshell.screens : []
    delegate: Component { Chooser { host: root } }
  }
}
