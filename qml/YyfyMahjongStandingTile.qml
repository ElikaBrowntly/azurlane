// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

Item {
    id: tile
    required property bool felt
    required property int seat
    width: seat === 2 ? 36 : 33
    height: seat === 2 ? 51 : 40
    readonly property color enamel: felt ? "#df9b32" : "#518cac"
    // 朝向桌心的是牌背，两侧露出象牙色的窄面。
    Rectangle {
        x: 1
        y: -4
        width: parent.width
        height: parent.height + 3
        radius: 5
        color: "#6007141c"
    }
    Rectangle {
        anchors.fill: parent
        anchors.margins: .35
        radius: 4
        border.color: "#453e36"
        gradient: Gradient {
            GradientStop { position: 0; color: "#afa698" }
            GradientStop { position: .18; color: "#fffbed" }
            GradientStop { position: 1; color: "#d3ccc0" }
        }
        Rectangle {
            x: .7
            y: .7
            width: parent.width - 1.4
            height: tile.seat === 2 ? parent.height - 10 : 18
            radius: 3
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.darker(tile.enamel, 1.6) }
                GradientStop { position: .66; color: tile.enamel }
                GradientStop { position: 1; color: Qt.lighter(tile.enamel, 1.32) }
            }
            Rectangle {
                anchors.fill: parent
                anchors.margins: 3
                radius: 2
                color: "transparent"
                border.color: "#35ffffff"
            }
        }
    }
}
