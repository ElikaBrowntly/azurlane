// SPDX-License-Identifier: GPL-3.0-or-later
// 夜隐浮云·麻将模式：对决模式猜牌框的数据模型
import QtQuick 2.15
import Fk
import LunarLtk

QtObject {
    id: root

    property var tiles: []
    property var guessed: []
    property string prompt: ""
    readonly property string promptText: Ltk.processPrompt(prompt)

    property var selected: []
    property var result: null
    property bool done: false

    signal accepted()
    signal rejected()

    readonly property int availableCount: {
        let n = 0
        for (let i = 0; i < tiles.length; i++) {
            if (guessed.indexOf(tiles[i]) === -1) n++
        }
        return n
    }
    readonly property bool canConfirm: selected.length > 0 && selected.length >= Math.min(2, availableCount)

    function isGuessed(name) {
        return guessed.indexOf(name) !== -1
    }

    function isSelected(name) {
        return selected.indexOf(name) !== -1
    }

    function toggle(name) {
        if (done || isGuessed(name)) return
        const idx = selected.indexOf(name)
        const next = selected.slice()
        if (idx === -1) {
            if (next.length >= 2) return
            next.push(name)
        } else {
            next.splice(idx, 1)
        }
        selected = next
    }

    function confirm() {
        if (done || !canConfirm) return
        done = true
        result = { choices: selected.slice() }
        accepted()
    }

    function reject() {
        if (done) return
        done = true
        result = null
        rejected()
    }
}
