// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

Rectangle {
    id: button
    required property string label
    required property color accent
    property bool primary: false
    signal clicked()
    implicitWidth: Math.max(66, title.implicitWidth + 30)
    implicitHeight: 38
    radius: 8
    border.color: accent
    color: primary || pointer.containsMouse ? accent : "#dd091925"
    opacity: enabled ? 1 : .45
    scale: pointer.pressed ? .95 : 1
    Text {
        id: title
        anchors.centerIn: parent
        font.pixelSize: 17
        font.bold: true
        text: button.label
        color: button.primary || pointer.containsMouse ? "#0b1a26" : button.accent
    }
    MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}
