import QtQuick
import qs.Commons as Commons

// One editable synapse in the Circuit Lab: "FROM → TO" with its real base
// weight and a slider that overrides it (absolute weight -maxWeight..maxWeight,
// so negative base weights stay editable; "∓" flips the sign).
// `changed()` fires with the new weight, `remove()` when the patch should go
// away. Deliberately self-contained (no QtQuick.Controls) like the rest.
Item {
    id: row

    property string from: ""
    property string to: ""
    property real base: 0
    property real weight: base
    property real maxWeight: 30
    property bool live: false            // show the value chip as "live patch"
    signal changed(real w)
    signal remove()

    height: 50
    width: parent ? parent.width : 220

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: row.live ? Qt.rgba(Commons.Color.accent.r, Commons.Color.accent.g, Commons.Color.accent.b, 0.12) : Qt.rgba(Commons.Color.foreground.r, Commons.Color.foreground.g, Commons.Color.foreground.b, 0.05)
        border.color: row.live ? Qt.rgba(Commons.Color.accent.r, Commons.Color.accent.g, Commons.Color.accent.b, 0.4) : Qt.rgba(Commons.Color.accent.r, Commons.Color.accent.g, Commons.Color.accent.b, 0.12)
        border.width: 1

        Column {
            anchors.fill: parent
            anchors.margins: 6
            spacing: 2

            Row {
                width: parent.width
                spacing: 4

                Text {
                    text: row.from + " → " + row.to
                    color: Commons.Color.popups.text
                    font.pixelSize: 10
                    font.bold: true
                    elide: Text.ElideRight
                    width: 116
                }

                Text {
                    text: "base " + row.base
                    color: Qt.rgba(Commons.Color.muted.r, Commons.Color.muted.g, Commons.Color.muted.b, 1)
                    font.pixelSize: 9
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: row.weight === row.base ? "= " + row.base : "→ " + row.weight
                    color: row.weight === row.base ? Qt.rgba(Commons.Color.muted.r, Commons.Color.muted.g, Commons.Color.muted.b, 1)
                        : (row.weight > row.base ? Commons.Color.accent : Commons.Color.urgent)
                    font.pixelSize: 9
                    font.bold: row.weight !== row.base
                    anchors.verticalCenter: parent.verticalCenter
                }

                Item { width: parent.parent.width - 230; height: 1 }

                Text {
                    text: "✕"
                    color: Qt.rgba(Commons.Color.urgent.r, Commons.Color.urgent.g, Commons.Color.urgent.b, 1)
                    font.pixelSize: 10
                    anchors.verticalCenter: parent.verticalCenter
                    MouseArea {
                        anchors.fill: parent
                        onClicked: row.remove()
                    }
                }
            }

            Row {
                width: parent.width
                spacing: 4

                WeightSlider {
                    id: slider
                    width: parent.width - 64
                    // Bipolar mapping so negative weights (e.g. AVL→MVL10 = -5)
                    // are reachable by drag, not only via "∓".
                    value: Math.max(0, Math.min(1, (row.weight + row.maxWeight) / (2 * row.maxWeight)))
                    onChangedValue: {
                        row.weight = Math.round((v * 2 * row.maxWeight - row.maxWeight) * 10) / 10
                        row.changed(row.weight)
                    }
                }

                Text {
                    text: "0"
                    color: Qt.rgba(Commons.Color.muted.r, Commons.Color.muted.g, Commons.Color.muted.b, 1)
                    font.pixelSize: 8
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: "∓"
                    color: Qt.rgba(Commons.Color.accent.r, Commons.Color.accent.g, Commons.Color.accent.b, 1)
                    font.pixelSize: 10
                    font.bold: true
                    anchors.verticalCenter: parent.verticalCenter
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            row.weight = row.weight === 0 ? -Math.max(1, Math.abs(row.base)) : -row.weight
                            slider.value = Math.max(0, Math.min(1, (row.weight + row.maxWeight) / (2 * row.maxWeight)))
                            row.changed(row.weight)
                        }
                    }
                }
            }
        }
    }
}