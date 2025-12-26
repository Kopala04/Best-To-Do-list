import QtQuick
import QtQuick.Controls

ApplicationWindow {
    id: win
    width: 980
    height: 640
    visible: true
    title: "Todo Pro Desktop"

    Rectangle {
        anchors.fill: parent
        color: "#0b1220"

        Column {
            anchors.centerIn: parent
            spacing: 12

            Text {
                text: "Todo Pro Desktop"
                color: "white"
                font.pixelSize: 32
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
            }

            Text {
                text: "PySide6 + QML (Animations + History coming next)"
                color: "#cbd5e1"
                font.pixelSize: 14
                horizontalAlignment: Text.AlignHCenter
            }

            Button {
                text: "It runs ✅"
                onClicked: console.log("Todo Pro Desktop running!")
            }
        }
    }
}
