// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

Item {
    id: rack
    required property var tableView
    required property var cards
    required property var request
    required property bool active
    required property string pickPrompt
    required property real remaining
    required property string statusText
    required property var translate
    signal selectTile(int uid)
    signal exchangeTile(int uid)
    signal answer(string button)

    readonly property color accent: tableView.gold
    readonly property bool picking: active && pickPrompt !== "" && !request.optionVisible
    readonly property bool canExchange: picking && pickPrompt === "#yyfy_mj_exchange_or_discard"
    readonly property bool normalDiscard: canExchange || pickPrompt === "#yyfy_mj_discard_prompt"
    readonly property bool detailedHint: statusText.includes("\n")
    readonly property var ownSeat: tableView.seats?.find(s => s.id === tableView.viewer)
    readonly property var options: active && request.optionVisible ? request.options : null
    readonly property real unit: Math.min((width - 52) / 14.35, (height - 76) / 1.36)
    readonly property var ordered: {
        const hand = Array.from(cards || []).filter(c => !!c)
        const next = hand.findIndex(c => c.marks?.some(m => m.origName === "@@yyfy_newDraw-inhand"))
        if (next >= 0) hand.push(hand.splice(next, 1)[0])
        return hand
    }
    property var pending: null
    property var raised: null
    property bool exchanging: false
    property bool sent: false
    function reset() {
        raised = null
        exchanging = false
        pending = null
        sent = false
        waitSelection.stop()
    }
    onActiveChanged: reset()
    onPickPromptChanged: reset()
    onOrderedChanged: {
        if (raised && !ordered.includes(raised)) raised = null
    }
    function toggleExchange() {
        if (!canExchange || pending || sent) return
        exchanging = !exchanging
        raised = null
    }

    function choose(card) {
        if (!picking || sent || pending || !card || !card.selectable || !card.known) return
        if (!ordered.includes(card)) return
        if (raised !== card) {
            raised = card
            return
        }
        if (exchanging && canExchange) {
            sent = true
            exchangeTile(card.uniqueId)
            return
        }
        pending = card
        waitSelection.restart()
        selectTile(card.uniqueId)
        Qt.callLater(confirmSelection)
    }
    // 普通切牌允许空选，不能单凭 OK 可用就提交，否则会误摸切。
    function confirmSelection() {
        if (!pending || !picking || sent || !pending.selected || !request.okEnabled) return
        if (!ordered.includes(pending)) return
        waitSelection.stop()
        sent = true
        answer("OK")
    }
    Connections {
        target: rack.pending
        ignoreUnknownSignals: true
        function onSelectedChanged() { Qt.callLater(rack.confirmSelection) }
    }
    Connections {
        target: rack.request
        function onOkEnabledChanged() { Qt.callLater(rack.confirmSelection) }
    }
    Timer {
        id: waitSelection
        interval: 1200
        onTriggered: {
            rack.confirmSelection()
            if (!rack.sent) rack.pending = null
        }
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: "transparent" }
            GradientStop { position: 1; color: rack.tableView.felt ? "#88211003" : "#aa0b1025" }
        }
    }
    Rectangle {
        visible: rack.detailedHint
        x: 22
        anchors.bottom: parent.top
        anchors.bottomMargin: 72
        width: Math.min(rack.width * .25, 284)
        height: Math.min(rack.height * 1.45, details.implicitHeight + 24)
        radius: 9
        color: "#e60a1927"
        border.color: rack.accent
        Flickable {
            anchors.fill: parent
            anchors.margins: 11
            contentHeight: details.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            Text {
                id: details
                width: parent.width
                text: rack.statusText
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                font.pixelSize: 16
                color: "#fff7da"
            }
        }
    }
    Row {
        id: handRow
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 8
        Repeater {
            model: rack.ordered
            delegate: Item {
                id: slot
                required property var modelData
                readonly property bool fresh: !!modelData?.marks?.some(m => m.origName === "@@yyfy_newDraw-inhand")
                readonly property bool legal: !!modelData?.selectable && !!modelData?.known
                readonly property bool canClick: rack.picking && legal && !rack.sent && !rack.pending
                width: rack.unit * (fresh ? 1.24 : 1)
                height: rack.unit * 1.36
                YyfyMahjongTile {
                    anchors.right: parent.right
                    size: rack.unit
                    solid: rack.tableView.felt
                    face: slot.modelData?.known && slot.modelData.name.startsWith("yyfy_") ? slot.modelData.name : "back"
                    glint: rack.tableView.isDora(face) ? rack.tableView.sweepPhase : -1
                    y: rack.raised === slot.modelData ? -Math.min(18, rack.unit * .23) : 0
                    Behavior on y { NumberAnimation { duration: 85 } }
                    Rectangle {
                        anchors.fill: parent
                        radius: 6
                        color: rack.picking && !slot.legal ? "#9904111e" : "transparent"
                        border.color: tap.containsMouse && slot.canClick ? rack.accent : "transparent"
                        border.width: 3
                    }
                }
                MouseArea {
                    id: tap
                    anchors.fill: parent
                    anchors.leftMargin: slot.width - rack.unit
                    anchors.topMargin: rack.raised === slot.modelData ? -Math.min(18, rack.unit * .23) : 0
                    hoverEnabled: true
                    enabled: slot.canClick
                    cursorShape: Qt.PointingHandCursor
                    onClicked: rack.choose(slot.modelData)
                }
            }
        }
        Item {
            visible: !!rack.ownSeat?.groups.length
            width: Math.max(0, (14 - rack.ordered.length) * rack.unit)
            height: rack.unit * 1.36
            YyfyMahjongMelds {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                seat: rack.ownSeat || {groups: []}
                tableView: rack.tableView
                tileWidth: rack.unit * .72
                transformOrigin: Item.Right
                scale: Math.min(1, Math.max(0, parent.width - 12) / Math.max(1, width))
            }
        }
    }
    Rectangle {
        id: bar
        width: parent.width - 52
        height: 3
        anchors.top: parent.top
        anchors.topMargin: 48
        anchors.horizontalCenter: parent.horizontalCenter
        color: "#50041420"
        Rectangle {
            width: parent.width * Math.max(0, Math.min(1, rack.remaining))
            height: 3
            visible: rack.active
            color: rack.remaining < .2 ? "#ff835e" : rack.accent
        }
    }
    Row {
        id: actions
        anchors.right: bar.right
        y: 4
        spacing: 8
        visible: rack.active
        scale: Math.min(1, rack.width * .70 / Math.max(1, width))
        transformOrigin: Item.Right
        YyfyMahjongButton {
            visible: rack.canExchange
            enabled: !rack.sent && !rack.pending
            accent: "#ffcf7b"
            label: rack.exchanging ? "取消制衡" : "制衡"
            primary: rack.exchanging
            onClicked: rack.toggleExchange()
        }
        Repeater {
            model: rack.options?.allOptions ?? []
            delegate: YyfyMahjongButton {
                required property string modelData
                accent: rack.accent
                label: rack.translate(modelData)
                enabled: !!rack.options?.options.includes(modelData) && !!rack.options?.enabledOptions.includes(modelData)
                primary: modelData !== "yyfy_mj_no_act" && modelData !== "Cancel"
                onClicked: rack.options.toggleChoose(modelData)
            }
        }
        YyfyMahjongButton {
            accent: rack.accent
            label: "确定"
            primary: true
            visible: rack.options ? rack.options.enableOK || !rack.options.single : !rack.picking && rack.request.okEnabled
            enabled: rack.options ? rack.options.feasible : rack.request.okEnabled
            onClicked: rack.options ? rack.options.accepted() : rack.answer("OK")
        }
        YyfyMahjongButton {
            accent: rack.accent
            label: rack.picking ? "取消" : "跳过"
            visible: rack.options ? rack.options.cancelable : rack.request.cancelEnabled && !rack.normalDiscard
            enabled: !rack.sent && !rack.pending
            onClicked: rack.options ? rack.options.rejected() : rack.answer("Cancel")
        }
    }
    Text {
        x: 27
        y: 1
        width: rack.width - 64 - (actions.visible ? actions.width * actions.scale : 0)
        height: 44
        verticalAlignment: Text.AlignVCenter
        font.pixelSize: 17
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: 13
        elide: Text.ElideRight
        style: Text.Outline
        styleColor: "#101e2a"
        color: "#fff8dd"
        text: [rack.detailedHint ? "" : rack.statusText, rack.exchanging
               ? "制衡：点选手牌，再点同一张弃置并补摸（可被荣和）"
               : rack.active ? rack.request.promptText : ""].filter(Boolean).join("    ·    ")
    }
}
