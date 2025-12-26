import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: win
    width: 980
    height: 640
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

                Item { Layout.fillWidth: true }

                Text {
                    text: "Desktop • Python • QML"
                    color: "#94a3b8"
                    font.pixelSize: 12
                }
            }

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

            // Task list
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
                        height: 54
                        radius: 12
                        color: "#111f3d"
                        border.color: "#23345a"

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 12

                            CheckBox {
                                checked: completed
                                onClicked: taskStore.toggleTask(id)
                            }

                            Text {
                                text: title
                                color: completed ? "#94a3b8" : "white"
                                font.pixelSize: 15
                                elide: Text.ElideRight
                                Layout.fillWidth: true

                                Behavior on color { ColorAnimation { duration: 140 } }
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

                        opacity: 1
                        Behavior on opacity { NumberAnimation { duration: 140 } }
                    }

                    // Empty state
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
    }
}
