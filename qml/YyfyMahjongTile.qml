// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

Item {
    id: tile
    property string face: "back"
    property bool highlight: false
    property bool sideways: false
    property real size: 24
    property bool solid: false
    property real glint: -1
    width: sideways ? size * 1.36 : size
    height: size * 1.36

    Rectangle {
        anchors.fill: parent
        anchors.margins: -3
        radius: 5
        visible: tile.highlight
        color: "#fdc360"
    }
    Rectangle {
        anchors.centerIn: parent
        width: tile.size - 1
        height: tile.height - 1
        radius: width * .13
        rotation: tile.sideways ? -90 : 0
        color: tile.solid ? "#ad792c" : "#668caa"
        Rectangle {
            anchors.fill: parent
            anchors.bottomMargin: tile.solid ? 4 : 2
            color: "#fffbeb"
            radius: parent.radius
            Rectangle {
                anchors.fill: parent
                anchors.margins: 1.3
                radius: parent.radius
                visible: tile.face === "back"
                color: tile.solid ? "#dfa437" : "#387ca1"
                border.color: tile.solid ? "#ad722d" : "#235475"
            }
            Image {
                anchors.fill: parent
                anchors.margins: 1
                source: tile.face === "back" ? "" : "../image/card/" + tile.face + ".png"
                mipmap: true
            }
            YyfyMahjongGlint { visible: tile.glint >= 0; phase: tile.glint }
        }
    }
    Rectangle {
        visible: tile.highlight
        width: 9
        height: 9
        radius: 5
        color: "#f54f38"
        border.color: "white"
        x: parent.width - 7
        y: -2
    }
}
