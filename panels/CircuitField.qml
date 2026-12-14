import QtQuick
import qs.Commons as Commons

// Small labelled text field for the Circuit Lab (cell name pickers). Same
// plain-QtQuick style as the rest: a TextEdit with a dim placeholder, emits
// edited(v) on every edit.
Item {
    id: field

    property string value: ""
    property string placeholder: ""
    signal edited(string v)

    Rectangle {
        anchors.fill: parent
        radius: 6
        color: Qt.rgba(Commons.Color.foreground.r, Commons.Color.foreground.g, Commons.Color.foreground.b, 0.05)
        border.color: Commons.Util.alpha(Commons.Util.mix(Commons.Color.accent, Commons.Color.foreground, 0.3), 0.2)
        border.width: 1

        TextInput {
            id: input
            anchors.fill: parent
            anchors.margins: 6
            color: Commons.Color.popups.text
            font.pixelSize: 11
            selectByMouse: true
            verticalAlignment: TextInput.AlignVCenter
            text: field.value
            renderType: Text.NativeRendering

            onTextChanged: field.edited(text)
        }
    }

    Text {
        visible: input.text.length === 0
        anchors.fill: parent
        anchors.leftMargin: 6
        anchors.rightMargin: 6
        anchors.topMargin: 3
        verticalAlignment: TextInput.AlignVCenter
        text: field.placeholder
        color: Qt.rgba(Commons.Color.muted.r, Commons.Color.muted.g, Commons.Color.muted.b, 1)
        font.pixelSize: 11
    }
}