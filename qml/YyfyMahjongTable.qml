// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Dialogs

Rectangle {
    id: desk
    property var snapshot: null
    property int viewer: 0
    property real handHeight: 0
    property var portrait: function(name) { return "" }
    property real sweepPhase: 0
    SequentialAnimation on sweepPhase {
        running: desk.visible
        loops: Animation.Infinite
        NumberAnimation { from: 0; to: 1; duration: 650; easing.type: Easing.InOutQuad }
        PauseAnimation { duration: 2350 }
    }
    function isDora(name) {
        return !!(name && snapshot && snapshot.dora && snapshot.dora[name.replace("yyfy_0", "yyfy_5")])
    }
    readonly property var seats: snapshot ? snapshot.seats : []
    readonly property bool felt: !!snapshot && snapshot.felt
    readonly property color gold: felt ? "#ffcf7b" : "#95f2ff"
    readonly property var winds: ["东", "南", "西", "北"]
    visible: !!snapshot
    clip: true
    color: felt ? "#402419" : "#081a30"

    function position(i) {
        const me = Math.max(0, seats.findIndex(s => s.id === viewer))
        const n = (i - me + seats.length) % seats.length
        return seats.length === 2 ? n * 2 : seats.length === 3 && n === 2 ? 3 : n
    }
    function roundLabel() {
        if (!snapshot) return ""
        const per = snapshot.count === 2 ? 2 : 4
        const n = snapshot.round - 1
        return winds[Math.min(3, Math.floor(n / per))] + "一二三四"[n % per] + "局"
    }

    property string cloth: ""
    signal clothSelected(string path)
    function selectCloth(path) {
        cloth = path
        clothSelected(path)
    }
    FileDialog {
        id: picker
        title: "选择本地桌布"
        nameFilters: ["图片 (*.png *.jpg *.jpeg *.webp *.bmp)"]
        onAccepted: desk.selectCloth(selectedFile.toString())
    }
    Rectangle {
        anchors.fill: parent
        anchors.margins: desk.felt ? 10 : 0
        radius: desk.felt ? 18 : 0
        gradient: Gradient {
            GradientStop { position: 0; color: desk.felt ? "#09352e" : "#0c1e3a" }
            GradientStop { position: .48; color: desk.felt ? "#21715b" : "#255577" }
            GradientStop { position: 1; color: desk.felt ? "#104639" : "#102940" }
        }
        YyfyMahjongCloth {
            anchors.fill: parent
            visible: wallpaper.status !== Image.Ready
            felt: desk.felt
        }
        Image {
            anchors.fill: parent
            id: wallpaper
            source: desk.cloth
            asynchronous: true
            sourceSize.width: 2560
            fillMode: Image.PreserveAspectCrop
            clip: true
            opacity: .78
        }
        Rectangle {
            anchors.fill: parent
            anchors.margins: 4
            color: "transparent"
            border.color: desk.felt ? "#ae8144" : "#3888acd2"
            radius: 13
        }
    }
    // 阻止点击穿透到下层框架的武将和卡牌。
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
    Item {
        id: layout
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -desk.handHeight / 2 - 8
        width: Math.max(1160, desk.width * 640 / Math.max(1, desk.height - desk.handHeight - 24))
        height: 640
        scale: Math.min(desk.width / width, (desk.height - desk.handHeight - 24) / height)
        Item {
            id: plane
            anchors.centerIn: parent
            width: 640
            height: 640
            transform: Rotation {
                origin.x: 320
                origin.y: 320
                axis.x: 1
                axis.z: 0
                angle: desk.felt ? 27 : 17
            }
            Rectangle {
                anchors.centerIn: parent
                width: 528
                height: width
                radius: desk.felt ? 26 : 264
                border.color: "#33b2e8ef"
                color: "#10001428"
                Rectangle {
                    anchors.centerIn: parent
                    width: 370
                    height: width
                    rotation: 45
                    radius: 36
                    color: "transparent"
                    border.color: "#24d9ffff"
                }
            }
            Loader {
                anchors.fill: parent
                active: desk.felt && !!desk.snapshot.wall
                sourceComponent: YyfyMahjongWall { board: desk }
            }
            Repeater {
                model: desk.seats
                delegate: Item {
                    id: side
                    required property int index
                    required property var modelData
                    anchors.fill: parent
                    readonly property int pos: desk.position(index)
                    z: 2
                    rotation: -90 * pos
                    readonly property var river: modelData.river || []
                    readonly property int cols: desk.seats.length === 2 && river.length > 24 ? 12 : 6
                    readonly property real unit: Math.min(27, 136 / Math.max(1, Math.ceil(river.length / cols)) / 1.36)
                    Row {
                        id: concealed
                        x: (640 - width) * .5 - side.modelData.groups.length * 48
                        y: side.pos === 2 ? 607 : 320 + layout.width * .5 - Math.max(285, layout.width * .169)
                        visible: side.pos !== 0
                        Repeater {
                            model: side.modelData.hand
                            YyfyMahjongStandingTile {
                                felt: desk.felt
                                seat: side.pos
                            }
                        }
                    }
                    YyfyMahjongMelds {
                        seat: side.modelData
                        tableView: desk
                        visible: side.pos !== 0 || !desk.handHeight
                        tileWidth: side.pos === 0 ? 32 : 30
                        x: side.pos === 0 ? 580 - width : concealed.x + concealed.width + 14
                        y: side.pos === 0 ? (desk.felt ? 591 : 569) : concealed.y
                        scale: side.pos === 0 ? Math.min(1, 265 / Math.max(1, width)) : Math.min(1, (577 - x) / Math.max(1, width))
                        transformOrigin: side.pos === 0 ? Item.Right : Item.Left
                    }
                    Row {
                        x: 99
                        y: 489
                        Repeater {
                            model: side.modelData.north
                            YyfyMahjongTile { size: 25; face: "yyfy_pei"; solid: desk.felt; glint: desk.isDora(face) ? desk.sweepPhase : -1 }
                        }
                    }
                    Column {
                        y: 405
                        anchors.horizontalCenter: parent.horizontalCenter
                        Repeater {
                            model: Math.ceil(side.river.length / side.cols)
                            delegate: Row {
                                required property int index
                                Repeater {
                                    model: side.river.slice(parent.index * side.cols, (parent.index + 1) * side.cols)
                                    delegate: YyfyMahjongTile {
                                        required property var modelData
                                        size: side.unit
                                        solid: desk.felt
                                        face: modelData.face
                                        glint: desk.isDora(face) ? desk.sweepPhase : -1
                                        sideways: modelData.sideways
                                        highlight: modelData.last
                                        Text {
                                            visible: modelData.skill
                                            text: "弃"
                                            color: "#ed6a35"
                                            style: Text.Outline
                                            styleColor: "white"
                                            font.bold: true
                                        }
                                    }
                                }
                            }
                        }
                    }
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 393
                        width: 78
                        height: 7
                        radius: 3
                        color: side.modelData.ready ? "white" : desk.gold
                        visible: side.modelData.ready || side.modelData.id === desk.snapshot.active
                        Rectangle {
                            visible: side.modelData.ready
                            anchors.centerIn: parent
                            width: 6
                            height: 6
                            radius: 3
                            color: "#b42625"
                        }
                    }
                }
            }
            Rectangle {
                anchors.centerIn: parent
                width: 154
                height: width
                radius: desk.felt ? 24 : 12
                color: "#081923"
                border.width: 3
                border.color: desk.felt ? "#ba8a51" : "#65c6df"
                Column {
                    anchors.centerIn: parent
                    spacing: 3
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: desk.roundLabel(); font.pixelSize: 22; color: desk.gold; font.bold: true }
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: desk.snapshot ? "余 " + desk.snapshot.left : ""; font.pixelSize: 22; color: "white" }
                }
                Repeater {
                    model: desk.seats
                    delegate: Item {
                        required property int index
                        required property var modelData
                        anchors.fill: parent
                        rotation: -90 * desk.position(index)
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 118
                            text: modelData.score ?? "—"
                            color: "#ffd484"
                            font.pixelSize: 18
                            font.bold: true
                        }
                        Rectangle {
                            x: 4
                            y: 123
                            width: 28
                            height: 26
                            radius: 6
                            color: modelData.wind === 0 ? "#c94039" : "#3b5062"
                            Text { anchors.centerIn: parent; text: desk.winds[modelData.wind]; color: "white"; font.pixelSize: 18 }
                        }
                    }
                }
            }
        }
        Repeater {
            model: desk.seats
            delegate: YyfyMahjongSeat {
                required property int index
                required property var modelData
                seat: modelData
                avatar: desk.portrait(seat.general)
                tableView: desk
                felt: desk.felt
                active: desk.snapshot.active === seat.id
                accent: desk.gold
                wind: desk.winds[seat.wind]
                readonly property int pos: desk.position(index)
                x: [layout.width * .19 - 87, layout.width - 176, layout.width * .736 - 87, 2][pos]
                y: [503, 223, 41, 223][pos]
            }
        }
    }
    Item {
        x: desk.felt ? 16 : 8
        y: x
        transformOrigin: Item.TopLeft
        scale: Math.min(desk.width / 1540, desk.height / 865)
        Rectangle {
            width: 224
            height: 150
            radius: 15
            color: "#d8091729"
            border.width: 3
            border.color: "#b88755"
        }
        Column {
            x: 15
            y: 12
            spacing: 9
            Text {
                text: desk.snapshot && desk.snapshot.phase === "B" ? "对决  ·  攻守阶段" : "宝牌指示牌"
                color: desk.gold
                font.pixelSize: 19
                font.bold: true
            }
            Row {
                spacing: 2
                Repeater {
                    model: desk.snapshot ? Math.max(5, desk.snapshot.indicators.length || 0) : 0
                    YyfyMahjongTile { size: 35; face: desk.snapshot.indicators[index] || "back"; solid: desk.felt }
                }
            }
            Text {
                text: desk.snapshot ? "本场  × " + desk.snapshot.honba + "     供托  × " + desk.snapshot.sticks : ""
                font.pixelSize: 18
                color: "#ffdb9b"
            }
        }
    }
    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 22
        anchors.bottomMargin: desk.handHeight + 22
        spacing: 6
        Repeater {
            model: desk.cloth ? ["桌布", "还原"] : ["桌布"]
            Rectangle {
                width: 60
                height: 30
                radius: 6
                color: mouse.containsMouse ? "#385767" : "#cf0b1c2a"
                border.color: desk.gold
                Text { anchors.centerIn: parent; text: modelData; color: "white"; font.pixelSize: 15 }
                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        if (index === 0) picker.open()
                        else desk.selectCloth("")
                    }
                }
            }
        }
    }
}
