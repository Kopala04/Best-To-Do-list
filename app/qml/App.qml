import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material

import "layout" as Layout

ApplicationWindow {
    id: win
    width: 1080
    height: 680
    visible: true
    title: "Todo Pro Desktop"

    // ✅ Modern template styling
    Material.theme: Material.Dark
    Material.accent: Material.Indigo

    Layout.Dashboard {
        anchors.fill: parent
    }
}
