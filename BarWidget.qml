import QtQuick
import QtQuick.Shapes
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "io.github.kurai021.celegans-pet"

  readonly property bool opened: panelLoader.item ? panelLoader.item.opened === true : false
  readonly property bool popoutSwitchClosing: panelLoader.item ? panelLoader.item.popoutSwitchClosing === true : false

  function open() { if (panelLoader.item) panelLoader.item.open() }
  function close() { if (panelLoader.item) panelLoader.item.close() }
  function toggle() { if (panelLoader.item) panelLoader.item.toggle() }
  function closeForPopoutSwitch() { if (panelLoader.item) panelLoader.item.closeForPopoutSwitch() }

  // bar/settings are null during Component.onCompleted, so inject on load, once
  // more via callLater, and again whenever they change.
  function injectPanel() {
    var target = panelLoader.item
    if (!target) return
    if ("bar" in target) target.bar = root.bar
    if ("settings" in target) target.settings = root.settings
    if ("anchorItem" in target) target.anchorItem = button
    if ("hostWidget" in target) target.hostWidget = root
  }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  onBarChanged: injectPanel()
  onSettingsChanged: injectPanel()

  Loader {
    id: panelLoader
    active: true
    source: Qt.resolvedUrl("Panel.qml")
    visible: false
    onLoaded: {
      root.injectPanel()
      Qt.callLater(root.injectPanel)
    }
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    iconComponent: Component {
      Item {
        WormIcon {
          x: (parent.width - width) / 2
          y: (parent.height - height) / 2
          iconSize: button.iconSize
          // Theme colors: the worm takes the theme accent, the head the
          // bar's own foreground, like every other bar icon.
          color: Commons.Color.accent
          headColor: button.foreground
        }
      }
    }
    tooltipText: "Open C. elegans Pet"
    onPressed: function(buttonCode) {
      if (buttonCode === Qt.LeftButton) root.toggle()
    }
  }

  // The bar worm, drawn natively with Shape instead of an <Image> over an
  // SVG file: no font (emoji or Nerd Font) and no Qt SVG plugin involved, so
  // it renders the same on every machine. Coordinates mirror the old
  // assets/icon.svg artwork on a 24x24 canvas. Inline on purpose: a new
  // .qml file in this directory is not picked up as a type by the
  // already-running shell process, so the live bar would never see it.
  component WormIcon: Item {
  id: worm

  property real iconSize: 24
  property color color: Commons.Color.accent
  property color headColor: Commons.Color.foreground

  width: iconSize
  height: iconSize
  implicitWidth: iconSize
  implicitHeight: iconSize

  Shape {
    anchors.fill: parent
    antialiasing: true
    layer.enabled: true
    layer.samples: 4

    // Soft underlay, same path as the main stroke.
    ShapePath {
      fillColor: "transparent"
      joinStyle: ShapePath.RoundJoin
      capStyle: ShapePath.RoundCap
      strokeColor: Qt.rgba(worm.color.r, worm.color.g, worm.color.b, 0.45)
      strokeWidth: worm.height * 5 / 24
      startX: worm.width * 3.5 / 24
      startY: worm.height * 18 / 24
      PathCubic {
        x: worm.width * 12 / 24
        y: worm.height * 12.5 / 24
        control1X: worm.width * 6 / 24
        control1Y: worm.height * 7 / 24
        control2X: worm.width * 10.5 / 24
        control2Y: worm.height * 8 / 24
      }
      PathCubic {
        x: worm.width * 20.5 / 24
        y: worm.height * 10 / 24
        control1X: worm.width * 13.5 / 24
        control1Y: worm.height * 17 / 24
        control2X: worm.width * 18 / 24
        control2Y: worm.height * 18 / 24
      }
    }
    ShapePath {
      fillColor: "transparent"
      joinStyle: ShapePath.RoundJoin
      capStyle: ShapePath.RoundCap
      strokeColor: worm.color
      strokeWidth: worm.height * 2.6 / 24
      startX: worm.width * 3.5 / 24
      startY: worm.height * 18 / 24
      PathCubic {
        x: worm.width * 12 / 24
        y: worm.height * 12.5 / 24
        control1X: worm.width * 6 / 24
        control1Y: worm.height * 7 / 24
        control2X: worm.width * 10.5 / 24
        control2Y: worm.height * 8 / 24
      }
      PathCubic {
        x: worm.width * 20.5 / 24
        y: worm.height * 10 / 24
        control1X: worm.width * 13.5 / 24
        control1Y: worm.height * 17 / 24
        control2X: worm.width * 18 / 24
        control2Y: worm.height * 18 / 24
      }
    }
  }

  // Head at the end of the curve.
  Rectangle {
    x: worm.width * 20.5 / 24 - width / 2
    y: worm.height * 10 / 24 - height / 2
    width: worm.width * 3.8 / 24
    height: width
    radius: width / 2
    color: worm.headColor
  }
  }
}