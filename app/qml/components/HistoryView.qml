import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root
    anchors.fill: parent

    ListView {
        id: historyList
        anchors.fill: parent
        clip: true
        spacing: 10

        model: taskStore.activityModel

        add: Transition {
            NumberAnimation { properties: "opacity"; from: 0; to: 1; duration: 150 }
            NumberAnimation { properties: "x"; from: 20; to: 0; duration: 150 }
        }

        delegate: Rectangle {
            required property string message
            required property string time

            width: ListView.view.width
            radius: 12
            color: "#111f3d"
            border.color: "#23345a"
            height: msgText.implicitHeight + timeText.implicitHeight + 22

            Column {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 6

                Text {
                    id: msgText
                    text: message
                    color: "white"
                    font.pixelSize: 13
                    wrapMode: Text.Wrap
                }

                Text {
                    id: timeText
                    text: time
                    color: "#94a3b8"
                    font.pixelSize: 10
                    elide: Text.ElideRight
                }
            }
        }
    }
}
