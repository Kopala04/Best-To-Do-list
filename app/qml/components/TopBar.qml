import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    height: 56
    width: parent.width
    color: "#020617"

    RowLayout {
        anchors.fill: parent
        anchors.margins: 12

        Text {
            text: "Tasks"
            color: "white"
            font.pixelSize: 18
            font.bold: true
        }

        Item { Layout.fillWidth: true }

        Button {
            text: "Undo"
            onClicked: taskStore.undo()
        }
    }
}
