local xiajv = fk.CreateSkill {
  name = "yyfy_xiajv",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["yyfy_xiajv"] = "霞举",
  [":yyfy_xiajv"] = "锁定技，你每回合首次失去牌后，执行1次“获得一张牌”，优先获得你未拥有的花色。" ..
      "然后若你的手牌中包含四种花色，本局游戏此技能的执行次数+1。",

  ["@yyfy_xiajv"] = "霞举"
}

xiajv:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  priority = 1.1,
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(xiajv.name) and player:usedEffectTimes(self.name, Player.HistoryTurn) == 0 then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local need = 1 + player:getMark("@" .. xiajv.name)
    local suits = { "spade", "heart", "club", "diamond" }
    for _, id in ipairs(player:getCardIds("h")) do
      table.removeOne(suits, Fk:getCardById(id):getSuitString())
    end
    local A, B = true, true
    -- 第一批：只取未拥有的花色
    while #suits > 0 and need > 0 do
      local card = room:getCardsFromPileByRule(".|.|" .. table.concat(suits, ","), 1, "allPiles")
      if #card ~= 1 then
        A = false
        break
      end
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, xiajv.name, nil, false, player)
      table.removeOne(suits, Fk:getCardById(card[1]):getSuitString())
      need = need - 1
    end
    -- 第二批：任意牌补足
    while need > 0 do
      local card = room:getCardsFromPileByRule(".", 1, "allPiles")
      if #card ~= 1 then
        B = false
        break
      end
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, xiajv.name, nil, false, player)
      need = need - 1
    end

    if not ((A or B) and player:hasSkill(xiajv.name)) then return end
    suits = {}
    for _, card in ipairs(player:getCardIds("h")) do
      table.insertIfNeed(suits, Fk:getCardById(card).suit)
      if #suits > 3 then
        room:addPlayerMark(player, "@" .. xiajv.name, 1)
        return
      end
    end
  end
})

return xiajv