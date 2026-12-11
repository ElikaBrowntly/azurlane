local jihui = fk.CreateSkill {
  name = "yyfy_jihui",
  tags = { Skill.Compulsory }
}

Fk:loadTranslationTable {
  ["yyfy_jihui"] = "济惠",
  [":yyfy_jihui"] = "锁定技，你本轮首次失去牌数大于体力值后，你获得一张【桃】。有角色回复体力后，你可以摸一张牌。",

  ["$yyfy_jihui1"] = "",
  ["$yyfy_jihui2"] = "",
}

jihui:addEffect(fk.HpRecover, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player and player:hasSkill(jihui.name)
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = jihui.name,
      prompt = "济惠：是否要摸一张牌？"
    })
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, jihui.name)
  end,
})

jihui:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(jihui.name) and player:usedEffectTimes(self.name, Player.HistoryRound) == 0 then
      local n = 0
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              n = n + 1
            end
          end
        end
      end
      if n > 0 then
        player.room:addPlayerMark(player, "yyfy_jihui-round", n)
        if player:getMark("yyfy_jihui-round") > player.hp then
          return true
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = room:getCardsFromPileByRule("peach")
    if #card > 0 then
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, jihui.name, nil, false, player)
    end
  end,
})

return jihui