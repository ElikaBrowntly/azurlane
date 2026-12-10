local cailian = fk.CreateSkill {
  name = "yyfy_cailian",
  tags = { Skill.Compulsory }
}

Fk:loadTranslationTable {
  ["yyfy_cailian"] = "彩莲",
  [":yyfy_cailian"] = "锁定技，你每回合首次造成的伤害及回复的体力+1。准备阶段，你选择一种花色，该花色的牌本回合不计入手牌上限。",

  ["#yyfy_cailian-suit"] = "请选择【彩莲】的花色",
  ["@yyfy_cailian"] = "彩莲",

  ["$yyfy_cailian1"] = "沧海三变，桑田九迁，世事之易，惟不改此心。",
  ["$yyfy_cailian2"] = "莲华施济惠，善恶自昭明。"
}

cailian:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(cailian.name) and player.phase == Player.Start
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "log_spade", "log_heart", "log_club", "log_diamond" },
      skill_name = cailian.name,
      prompt = "#yyfy_cailian-suit",
      cancelable = false,
    })
    room:setPlayerMark(player, "@" .. cailian.name, choice)
  end,
})

cailian:addEffect("maxcards", {
  exclude_from = function(self, player, card)
    return player:hasSkill(cailian.name) and card:getSuitString(true) == player:getMark("@" .. cailian.name)
  end
})

cailian:addEffect(fk.DamageCaused, {
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(cailian.name) then
      local damage_events = player.room.logic:getEventsOfScope(GameEvent.Damage, 1, function (e)
        return e.data.from == player
      end, Player.HistoryTurn)
      return #damage_events == 1 and damage_events[1].data == data
    end
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

cailian:addEffect(fk.PreHpRecover, {
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(cailian.name) then
      local recover_events = player.room.logic:getEventsOfScope(GameEvent.Recover, 1, function (e)
        return e.data.who == player
      end, Player.HistoryTurn)
      return #recover_events == 1 and recover_events[1].data == data
    end
  end,
  on_use = function(self, event, target, player, data)
    data:changeRecover(1)
  end,
})

return cailian