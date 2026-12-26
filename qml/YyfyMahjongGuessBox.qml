// SPDX-License-Identifier: GPL-3.0-or-later
// 夜隐浮云·麻将模式：对决模式猜牌框（34 种牌面；已猜过的牌变黑不可选）
import QtQuick 2.15
import QtQuick.Controls
import Fk
import Fk.Components.Common
import LunarLtk
import LunarLtk.Pages.Popups
import LunarLtk.Components
import "models"

GraphicsBox {
    id: root

    required property YyfyMahjongGuessModel dataModel

    title.text: root.dataModel.promptText
    width: 840
    height: 600

    Rectangle {
        id: contentBox
        anchors.top: root.title.bottom
        anchors.left: root.left
        anchors.right: root.right
        anchors.bottom: buttonArea.top
        anchors.topMargin: 8
        anchors.leftMargin: 15
        anchors.rightMargin: 15
        anchors.bottomMargin: 6
        color: "#1D1E19"
        radius: 10

        GridView {
            id: grid
            anchors.fill: parent
            anchors.margins: 8
            cellWidth: 88
            cellHeight: 104
            clip: true
            model: root.dataModel.tiles

            delegate: Item {
                width: grid.cellWidth
                height: grid.cellHeight

                property bool isGuessed: root.dataModel.guessed.indexOf(modelData) !== -1
                property bool isSelected: root.dataModel.selected.indexOf(modelData) !== -1

                Item {
                    id: cardHolder
                    width: 62
                    height: 86
                    anchors.centerIn: parent

                    CardItem {
                        anchors.fill: parent
                        cardScale: 0.66
                        showDetail: false
                        dataModel: Ltk.createCardModelFromName(modelData, { known: true })
                    }

                    Rectangle {
                        anchors.fill: parent
                        visible: isSelected
                        color: "transparent"
                        border.color: "#FFD54F"
                        border.width: 3
                        radius: 4
                    }

                    Rectangle {
                        anchors.fill: parent
                        visible: isGuessed
                        color: "black"
                        opacity: 0.7
                        radius: 4
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: !isGuessed
                        onClicked: root.dataModel.toggle(modelData)
                    }
                }
            }
        }
    }

    Item {
        id: buttonArea
        anchors.left: root.left
        anchors.right: root.right
        anchors.bottom: root.bottom
        anchors.bottomMargin: 8
        height: 40

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 20

            MetroButton {
                text: Lua.tr("OK")
                enabled: root.dataModel.canConfirm
                onClicked: root.dataModel.confirm()
            }
        }
    }
}
