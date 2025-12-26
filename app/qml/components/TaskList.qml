import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root
    anchors.fill: parent

    ColumnLayout {
        anchors.fill: parent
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

        // Tasks list
        ListView {
            id: list
            Layout.fillWidth: true
            Layout.fillHeight: true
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

                required property int taskId
                required property string title
                required property bool completed
                required property int priority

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
                                taskStore.editTask(taskId, text)
                                card.editing = false
                            }
                            onEditingFinished: {
                                if (card.editing) {
                                    taskStore.editTask(taskId, text)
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
                                taskStore.editTask(taskId, editField.text)
                                card.editing = false
                            }
                        }
                    }

                    Button {
                        text: "Delete"
                        onClicked: taskStore.deleteTask(taskId)
                    }

                    Button {
                        text: completed ? "Undone" : "Done"
                        onClicked: taskStore.toggleTask(taskId)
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
