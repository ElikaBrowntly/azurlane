// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Fk
import LunarLtk
import LunarLtk.Pages as Pages

Pages.Room {
    id: scene
    property string pickPrompt: ""
    property string statusText: ""
    readonly property bool spectator: Config.observing || Config.replaying
    Connections {
        target: scene.dataModel
        function onDeActivated() {
            scene.pickPrompt = ""
            rack.reset()
        }
    }
    function receiveTable(value) {
        if (!value) return
        const data = typeof value === "string" ? JSON.parse(value) : value
        if (!Array.isArray(data.seats)) return
        for (const seat of data.seats) {
            if (!Array.isArray(seat.river)) seat.river = []
            if (!Array.isArray(seat.groups)) seat.groups = []
        }
        if (!Array.isArray(data.indicators)) data.indicators = []
        board.snapshot = data
    }
    Component.onCompleted: Qt.callLater(function() {
        scene.addCallback(Command.SetBanner, function(sender, data) {
            if (data[0] === "@yyfy_mj_table_state") scene.receiveTable(data[1])
            else if (data[0] === "@yyfy_mj_status") scene.statusText = data[1] || ""
            else scene.dataModel.setBanner(sender, data)
        })
        scene.addCallback(Command.AskForUseActiveSkill, function(sender, data) {
            scene.dataModel.askForUseActiveSkill(sender, data)
            const prompt = (data[1] || "").split(":")[0]
            const allowed = ["#yyfy_mj_discard_prompt", "#yyfy_mj_exchange_or_discard", "#yyfy_mj_riichi_discard_prompt",
                             "#yyfy_mj_duel_declare_discard_prompt", "#yyfy_mj_zhiheng"]
            scene.pickPrompt = allowed.includes(prompt) ? prompt : ""
        })
        scene.addCallback(Command.AskForChoices, function(sender, data) {
            // 单选直接沿用 OptionsModel 的回复通道，保留多选和自定义弹窗。
            if (board.visible && data[7] && !data[6] && data[4]?.startsWith("yyfy_mj_")) {
                scene.dataModel.askForOptions(sender, [data[0], data[1], data[2], data[3], data[4], data[5], true])
            } else {
                scene.dataModel.askForChoices(sender, data)
            }
        })
        scene.receiveTable(Lua.client.getBanner("@yyfy_mj_table_state"))
        scene.statusText = Lua.client.getBanner("@yyfy_mj_status") || ""
        board.cloth = Db.getModeSettings("yyfy_mj_local").cloth || ""
    })

    YyfyMahjongTable {
        id: board
        anchors.fill: parent
        z: 4
        handHeight: Math.min(height * .27, width * .095 + 76)
        viewer: scene.dataModel.dashboardId
        onClothSelected: function(path) { Db.saveModeSettings("yyfy_mj_local", { cloth: path }) }
        portrait: function(general) {
            if (!general) return ""
            return SkinBank.getGeneralPicture(general) || ""
        }
    }
    YyfyMahjongHand {
        id: rack
        z: 5
        visible: board.visible
        anchors.bottom: parent.bottom
        width: scene.width
        height: board.handHeight
        tableView: board
        cards: scene.dataModel.dashboard.handcards
        request: scene.dataModel
        active: board.visible && !scene.spectator && scene.progress.visible && !scene.popupItem && !scene.showUndoVote
        pickPrompt: scene.pickPrompt
        remaining: scene.progress.visualPosition
        statusText: scene.statusText
        translate: function(key) { return Lua.tr(Ltk.processPrompt(key)) }
        onSelectTile: function(uid) { scene.dashboard.handcardArea.cardSelected(uid, true) }
        onExchangeTile: function(uid) { scene.dataModel.replyToServer({ exchangeId: uid }) }
        onAnswer: function(button) { Lua.updateRequestUI("Button", button) }
    }
    Row {
        z: 5
        visible: board.visible
        x: 22
        y: scene.height - board.handHeight - 61
        spacing: 8
        YyfyMahjongButton {
            accent: board.gold
            label: "聊天"
            onClicked: Mediator.notify(this, Command.IWantToChat)
        }
        YyfyMahjongButton {
            visible: !scene.spectator
            accent: board.gold
            label: "托管"
            onClicked: {
                Cpp.notifyServer("Trust", "")
                scene.dataModel.deActivate()
            }
        }
    }
    Binding {
        target: scene.menuButton
        property: "z"
        value: 6
        when: board.visible
    }
}
