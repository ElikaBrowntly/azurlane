local jingshenruqin = fk.CreateSkill {
  name = "yyfy_jingshenruqin",
  tags = { Skill.Permanent },
}

Fk:loadTranslationTable {
  ["yyfy_jingshenruqin"] = "精神入侵",
  [":yyfy_jingshenruqin"] = "持恒技，一名角色的回合开始时，你可以执行一个额外的出牌阶段。",
}

jingshenruqin:addEffect(fk.TurnStart, {
  priority = 0.1,
  can_trigger = function(self, event, target, player, data)
    return player and player:hasSkill(jingshenruqin.name) and player:isAlive()
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = jingshenruqin.name,
    })
  end,
  on_use = function(self, event, target, player, data)
    player:gainAnExtraPhase(Player.Play, jingshenruqin.name, false)
  end,
})

return jingshenruqin
