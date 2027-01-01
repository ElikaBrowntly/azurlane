// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

Item {
    id: sweep
    anchors.fill: parent
    clip: true
    enabled: false
    z: 15
    property real phase: 0
    Rectangle {
        width: sweep.width * .48
        height: sweep.height * 2
        anchors.verticalCenter: parent.verticalCenter
        x: -width * 2 + (sweep.width + width * 3) * sweep.phase
        rotation: 26
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "#00ffffff" }
            GradientStop { position: .42; color: "#88ffffed" }
            GradientStop { position: .54; color: "#faffffff" }
            GradientStop { position: .73; color: "#64dcfaff" }
            GradientStop { position: 1; color: "#00ffffff" }
        }
    }
}
