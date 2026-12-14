import QtQuick
import qs.Commons as Commons
import "ConnectomeGraph.js" as GraphData

// Small per-cell charge/fire readout reused for the Lab channels. Shows one
// coloured square per target cell (charge level) with a "!" when it fired on
// the last sampled cycle, plus the accumulated fire count for the set.
Item {
    id: cr
    property string title: ""
    property int count: 0
    property var cells: []
    property var src: null
    height: 21
    width: parent ? parent.width : 200

    Row {
        anchors.fill: parent
        spacing: 5

        Text {
            text: cr.title
            width: 76
            elide: Text.ElideRight
            color: Qt.rgba(Commons.Color.popups.text.r, Commons.Color.popups.text.g, Commons.Color.popups.text.b, 1)
            font.pixelSize: 10
            anchors.verticalCenter: parent.verticalCenter
        }

        Repeater {
            model: cr.cells
            delegate: Rectangle {
                property int ci: GraphData.graphNodes().indexOf(modelData)
                width: 14
                height: 14
                radius: 3
                anchors.verticalCenter: parent.verticalCenter
                color: {
                    // Charge heat ramp from theme tokens: muted (idle) to
                    // urgent (charged), growing more opaque with charge.
                    var ch = (cr.src && ci !== -1) ? (cr.src.charges[ci] || 0) : 0
                    return Commons.Util.alpha(Commons.Util.mix(Commons.Color.muted, Commons.Color.urgent, ch), 0.3 + 0.7 * ch)
                }
                border.width: (cr.src && ci !== -1 && cr.src.fired && cr.src.fired[ci]) ? 1.5 : 0
                border.color: Commons.Color.popups.text
                Text {
                    visible: !!(cr.src && ci !== -1 && cr.src.fired && cr.src.fired[ci])
                    anchors.centerIn: parent
                    text: "!"
                    color: Commons.Color.popups.text
                    font.pixelSize: 9
                    font.bold: true
                }
            }
        }

        Text {
            text: cr.count + " fires"
            color: Qt.rgba(Commons.Color.muted.r, Commons.Color.muted.g, Commons.Color.muted.b, 1)
            font.pixelSize: 9
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}