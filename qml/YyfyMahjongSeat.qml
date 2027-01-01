// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

Rectangle {
    id: badge
    required property var seat
    required property bool active
    required property bool felt
    required property color accent
    required property string wind
    required property url avatar
    required property var tableView
    width: 174
    height: 122
    color: "transparent"
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 78
        height: 78
        radius: 9
        color: "#152538"
        border.color: badge.active ? "#ffe6a5" : "#bd9781"
        border.width: badge.active ? 4 : 2
        Text {
            anchors.centerIn: parent
            text: badge.wind
            font.pixelSize: 34
            color: badge.accent
        }
        Image {
            anchors.fill: parent
            anchors.margins: 4
            source: badge.avatar
            fillMode: Image.PreserveAspectCrop
            verticalAlignment: Image.AlignTop
            clip: true
        }
    }
    Rectangle {
        y: 74
        width: parent.width
        height: 30
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "transparent" }
            GradientStop { position: .2; color: "#dc080e1c" }
            GradientStop { position: .8; color: "#dc080e1c" }
            GradientStop { position: 1; color: "transparent" }
        }
        Text {
            anchors.centerIn: parent
            width: 154
            horizontalAlignment: Text.AlignHCenter
            text: badge.seat.name
            textFormat: Text.PlainText
            elide: Text.ElideRight
            font.pixelSize: 18
            color: "white"
        }
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 106
        text: [badge.seat.skill, badge.seat.ready ? "立直" : "", badge.seat.north ? "拔北 ×" + badge.seat.north : ""].filter(Boolean).join("  ·  ")
        color: badge.accent
        style: Text.Outline
        styleColor: "#23203e"
        font.pixelSize: 15
    }
}
