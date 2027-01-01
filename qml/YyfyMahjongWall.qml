// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

Item {
    id: wall
    required property var board
    readonly property var state: board.snapshot?.wall
    readonly property bool sanma: state?.capacity === 108
    // 从王牌末端起，前两墩为岭上，随后五墩上层为表指示、下层为里指示。
    Repeater {
        model: 4
        delegate: Item {
            id: edge
            required property int index
            anchors.fill: parent
            rotation: -90 * (index + wall.board.position(0))
            readonly property int start: wall.sanma ? [0,28,54,82][index] : 34 * index
            readonly property int stacks: wall.sanma ? 14 - index % 2 : 17
            Repeater {
                model: edge.stacks * 2
                delegate: YyfyMahjongTile {
                    id: piece
                    required property int index
                    readonly property int slot: edge.start + index
                    // 从活牌山另一端摸牌也应先取上层。
                    readonly property bool topTile: slot < 14 ? index % 2 === 0 : index % 2 === 1
                    readonly property bool dead: slot - index % 2 < wall.state?.rear
                    readonly property bool taken: slot < 22 && !!(wall.state?.removed & (1 << slot))
                    readonly property string shown: topTile && slot >= 4 && slot <= 12
                        ? (wall.board.snapshot?.indicators[(slot - 4) / 2] || "back") : "back"
                    size: 23
                    solid: true
                    x: 320 + (Math.floor(index / 2) - edge.stacks / 2) * size + (dead ? -6 : 6)
                    y: 548 - (topTile ? 8 : 0) - (dead && slot >= 14 && slot - index % 2 < wall.state?.rear ? 5 : 0)
                    Behavior on y { NumberAnimation { duration: 250 } }
                    z: topTile ? 2 : 1
                    opacity: !taken && slot < wall.state?.rear + wall.board.snapshot?.left ? 1 : 0
                    face: flip.angle > 90 ? "back" : shown
                    transform: Rotation {
                        id: flip
                        origin.x: piece.width / 2
                        axis.x: 0
                        axis.y: 1
                        axis.z: 0
                        angle: piece.shown === "back" ? 180 : 0
                        Behavior on angle { NumberAnimation { duration: 320 } }
                    }
                    Behavior on opacity { NumberAnimation { duration: 155 } }
                    Behavior on x { NumberAnimation { duration: 310; easing.type: Easing.OutCubic } }
                }
            }
        }
    }
}
