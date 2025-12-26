import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: win
    width: 1080
    height: 680
    visible: true
    title: "Todo Pro Desktop"

    Rectangle {
        anchors.fill: parent
        color: "#0b1220"

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 14

            // Header
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: "Todo Pro"
                    color: "white"
                    font.pixelSize: 26
                    font.bold: true
                }

                Button {
                    text: "Undo"
                    onClicked: taskStore.undo()
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: "Desktop • Python • QML • SQLite"
                    color: "#94a3b8"
                    font.pixelSize: 12
                }
            }

            // Main split
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 14

                // LEFT: Tasks
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 12

                    // Input row
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        TextField {
                            id: input
                            Layout.fillWidth: true
                            placeholderText: "Add a task… (press Enter)"
                            font.pixelSize: 14
                            onAccepted: {
                                taskStore.addTask(text)
                                text = ""
                            }
                        }

                        Button {
                            text: "Add"
                            onClicked: {
                                taskStore.addTask(input.text)
                                input.text = ""
                                input.forceActiveFocus()
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 14
                        color: "#0f1b33"
                        border.color: "#1f2a44"

                        ListView {
                            id: list
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 10
                            clip: true

                            model: taskStore.tasksModel

                            add: Transition {
                                NumberAnimation { properties: "opacity"; from: 0; to: 1; duration: 160 }
                                NumberAnimation { properties: "y"; from: 20; to: 0; duration: 160 }
                            }
                            remove: Transition {
                                NumberAnimation { properties: "opacity"; from: 1; to: 0; duration: 140 }
                                NumberAnimation { properties: "y"; from: 0; to: 10; duration: 140 }
                            }

                            delegate: Rectangle {
                                id: card
                                width: ListView.view.width
                                height: 62
                                radius: 12
                                color: "#111f3d"
                                border.color: "#23345a"

                                property bool editing: false

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    spacing: 10

                                    CheckBox {
                                        checked: completed
                                        onClicked: taskStore.toggleTask(id)
                                    }

                                    // Title / Edit field
                                    Item {
                                        Layout.fillWidth: true
                                        height: parent.height

                                        Text {
                                            visible: !card.editing
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: title
                                            color: completed ? "#94a3b8" : "white"
                                            font.pixelSize: 15
                                            elide: Text.ElideRight
                                            Behavior on color { ColorAnimation { duration: 140 } }
                                        }

                                        TextField {
                                            id: editField
                                            visible: card.editing
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: parent.width
                                            text: title
                                            font.pixelSize: 14
                                            onAccepted: {
                                                taskStore.editTask(id, text)
                                                card.editing = false
                                            }
                                            onEditingFinished: {
                                                if (card.editing) {
                                                    taskStore.editTask(id, text)
                                                    card.editing = false
                                                }
                                            }
                                        }
                                    }

                                    Button {
                                        text: card.editing ? "Save" : "Edit"
                                        onClicked: {
                                            if (!card.editing) {
                                                card.editing = true
                                                editField.forceActiveFocus()
                                                editField.selectAll()
                                            } else {
                                                taskStore.editTask(id, editField.text)
                                                card.editing = false
                                            }
                                        }
                                    }

                                    Button {
                                        text: "Delete"
                                        onClicked: taskStore.deleteTask(id)
                                    }

                                    Rectangle {
                                        width: 10
                                        height: 10
                                        radius: 5
                                        color: priority >= 3 ? "#ef4444"
                                             : priority == 2 ? "#f59e0b"
                                             : "#22c55e"
                                    }
                                }
                            }

                            footer: Item {
                                width: 1
                                height: list.count === 0 ? 140 : 0
                                Text {
                                    visible: list.count === 0
                                    anchors.centerIn: parent
                                    text: "No tasks yet. Add your first one above."
                                    color: "#94a3b8"
                                    font.pixelSize: 14
                                }
                            }
                        }
                    }
                }

                // RIGHT: History timeline
                Rectangle {
                    Layout.preferredWidth: 360
                    Layout.fillHeight: true
                    radius: 14
                    color: "#0f1b33"
                    border.color: "#1f2a44"

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 10

                        Text {
                            text: "History"
                            color: "white"
                            font.pixelSize: 16
                            font.bold: true
                        }

                        ListView {
                            id: historyList
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true
                            spacing: 8

                            model: taskStore.activityModel

                            add: Transition {
                                NumberAnimation { properties: "opacity"; from: 0; to: 1; duration: 150 }
                                NumberAnimation { properties: "x"; from: 20; to: 0; duration: 150 }
                            }

                            delegate: Rectangle {
                                width: ListView.view.width
                                radius: 10
                                color: "#111f3d"
                                border.color: "#23345a"
                                height: msgText.implicitHeight + timeText.implicitHeight + 20

                                Column {
                                    anchors.fill: parent
                                    anchors.margins: 10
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
                }
            }
        }
    }
}
