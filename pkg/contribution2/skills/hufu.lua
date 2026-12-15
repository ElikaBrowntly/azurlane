local hufu = fk.CreateSkill {
  name = "yyfy_hufu",
  tags = { Skill.Permanent }
}

Fk:loadTranslationTable{
  ["yyfy_hufu"] = "护符",
  [":yyfy_hufu"] = "持恒技，防止你受到的伤害。"
}

hufu:addEffect(fk.DetermineDamageInflicted, {
  priority = 2,
  anim_type = "defensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(self)
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    data:preventDamage()
    player:setSkillUseHistory(hufu.name, 0, Player.HistoryTurn)
    player:setSkillUseHistory(hufu.name, 0, Player.HistoryPhase)
  end
})

hufu:addEffect(fk.BeforeHpChanged, {
  priority = 2,
  anim_type = "defensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(self) and data.reason == "damage"
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    data.num = 0
    data.shield_lost = 0
    data.prevented = true
    data.preventDying = true
    player:setSkillUseHistory(hufu.name, 0, Player.HistoryTurn)
    player:setSkillUseHistory(hufu.name, 0, Player.HistoryPhase)
  end
})

return hufu