// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

Row {
    id: melds
    required property var seat
    required property var tableView
    property real tileWidth: 28
    spacing: 6
    Repeater {
        model: melds.seat.groups
        delegate: Row {
            id: group
            required property var modelData
            readonly property bool added: modelData.kind === "kan_added"
            Repeater {
                model: group.added ? group.modelData.tiles.slice(0, 3) : group.modelData.tiles
                delegate: YyfyMahjongTile {
                    required property string modelData
                    required property int index
                    face: modelData
                    glint: melds.tableView.isDora(face) ? melds.tableView.sweepPhase : -1
                    solid: melds.tableView.felt
                    sideways: index === group.modelData.called
                    size: melds.tileWidth
                    Loader {
                        active: group.added && index === group.modelData.called
                        y: -melds.tileWidth * .72
                        sourceComponent: Component {
                            YyfyMahjongTile {
                                size: melds.tileWidth
                                sideways: true
                                solid: melds.tableView.felt
                                face: group.modelData.tiles[3]
                                glint: melds.tableView.isDora(face) ? melds.tableView.sweepPhase : -1
                            }
                        }
                    }
                }
            }
        }
    }
}
