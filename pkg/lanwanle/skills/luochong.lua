local luochong = fk.CreateSkill{
  name = "lan__luochong",
}

local F = require("packages.hidden-clouds.functions")

Fk:loadTranslationTable{
  ["lan__luochong"] = "落宠",
  [":lan__luochong"] = "每轮开始时、准备阶段或当你受到伤害后，你可以任意顺序执行："
    .. "<br>\n<font color='green'>①令一名角色回复1点体力</font>；"
    .. "<br>\n<font color='red'>②令一名角色失去1点体力</font>；"
    .. "<br>\n<font color='purple'>③令一名角色摸两张牌</font>；"
    .. "<br>\n<font color='blue'>④重复此流程至多4次：弃置一名角色的一张牌</font>。",

  ["#lan__luochong-invoke"] = "落宠：选择一项并指定目标",
  ["#lan__luochong-discard"] = "落宠：请选择要弃置的角色（还可弃置 %arg 次）",
  ["#lan__luochong-discard-card"] = "落宠：请选择要弃置的牌",
  ["Cancel"] = "结束",
  
  ["lan__luochong1"] = "回复1点体力",
  ["lan__luochong2"] = "失去1点体力",
  ["lan__luochong3"] = "摸2张牌",
  ["lan__luochong4"] = "弃置1张牌",
  
  ["$lan__luochong1"] = "宠至莫言非，恩移难恃貌。",
  ["$lan__luochong2"] = "君王一时情，安有恩长久。",
  ["$lan__luochong3"] = "陛下独宠他人，奈何雨露不均？",
  ["$lan__luochong4"] = "妾贵于佳丽，然宠不及三千。",
  ["$lan__luochong5"] = "琴筝夜久殷勤弄，心怯空房不忍归。",
  ["$lan__luochong6"] = "西宫夜静百花香，欲卷珠帘春恨长。"
}

--- 触发落宠
---@param player ServerPlayer
---@param event any
local function triggerLuochong(player, event)
  local room = player.room
  local usedOptions = {}
  local allPlayers = room.alive_players
  local count = 0
  local all_choices = {
    Fk:translate("lan__luochong1"),
    Fk:translate("lan__luochong2"),
    Fk:translate("lan__luochong3"),
    Fk:translate("lan__luochong4"),
    Fk:translate("Cancel")
  }
  
  -- 主循环
  while true do

    local choices = {}
    for i, text in ipairs(all_choices) do
      if i < 5 then
        if not table.contains(usedOptions, i) then
          table.insert(choices, text)
        end
      else
        table.insert(choices, text)
      end
    end
    local wounded = false
    for _, p in ipairs(room:getAlivePlayers()) do
      if p:isWounded() then
        wounded = true
        break
      end
    end
    if not wounded then
      table.removeOne(choices, "回复1点体力")
    end
    -- 询问选择
    local choiceText = room:askToChoice(player, {
      choices = choices,
      all_choices = all_choices,
      skill_name = luochong.name,
      prompt = "#lan__luochong-invoke",
      cancelable = true
    })
    
    if choiceText == Fk:translate("Cancel") then
      break
    end
    
    local choice
    if choiceText == Fk:translate("lan__luochong1") then
      choice = 1
    elseif choiceText == Fk:translate("lan__luochong2") then
      choice = 2
    elseif choiceText == Fk:translate("lan__luochong3") then
      choice = 3
    elseif choiceText == Fk:translate("lan__luochong4") then
      choice = 4
    else
      break
    end
    
    table.insert(usedOptions, choice)
    
    -- 选项1-3
    if choice <= 3 then
      local validTargets = table.filter(allPlayers, function(p)
        if choice == 1 then
          return p:isWounded()
        else
          return true
        end
      end)
      
      if #validTargets == 0 then
        table.remove(usedOptions)
        goto continue
      end
      
      -- 选择目标
      local target = player
      if player.id > 0 then
        target = room:askToChoosePlayers(player, {
        targets = validTargets,
        min_num = 1,
        max_num = 1,
        prompt = "#lan__luochong-invoke",
        skill_name = luochong.name
      })
      if #target == 0 then
        table.remove(usedOptions)
        goto continue
      end
      target = target[1]
      end

      -- 执行效果
      if choice == 1 then
        player:broadcastSkillInvoke(luochong.name, 2)
        room:recover{
          who = target,
          num = 1,
          recoverBy = player,
          skillName = luochong.name,
        }
        count = count + 1
      elseif choice == 2 then
        player:broadcastSkillInvoke(luochong.name, math.random(5,6))
        room:loseHp(target, 1, luochong.name)
        count = count + 1
      elseif choice == 3 then
        player:broadcastSkillInvoke(luochong.name, 1)
        target:drawCards(2, luochong.name)
        count = count + 1
      end
    
    -- 选项4
    elseif choice == 4 then
      local discardCount = 0
      local maxDiscards = 4
      player:broadcastSkillInvoke(luochong.name, math.random(3,4))
      
      for _ = 1, maxDiscards do
        local discardTargets = table.filter(allPlayers, function(p)
          return not p:isAllNude()
        end)
        
        if #discardTargets == 0 then break end
        
        local prompt = "#lan__luochong-discard:::" .. (maxDiscards - discardCount)

        local target = room:askToChoosePlayers(player, {
        targets = discardTargets,
        min_num = 1,
        max_num = 1,
        prompt = prompt,
        skill_name = luochong.name
      })
        if #target == 0 then break end
        target = target[1]
        
        local cardIds = table.filter(target:getCardIds("hej"), function(id)
          return not target:prohibitDiscard(id)
        end)
        
        if #cardIds == 0 then
          goto discard_continue
        end
        
        local discardCard = room:askToChooseCard(player, {
          target = target,
          flag = "hej",
          skill_name = luochong.name,
          prompt = "#lan__luochong-discard-card"
        })
        if discardCard < 0 then break end

        room:throwCard(discardCard, luochong.name, target, player)
        discardCount = discardCount + 1
        count = count + 1

        ::discard_continue::
      end
    end
    
    ::continue::
    
    -- 检查是否还有可用选项
    if #choices <= 1 then
      break
    end
    -- 计入战功进度
    if count == 7 then
      local save = player:getGlobalSaveState("hidden-clouds")
      local achieve = save["lan__luochong_achievement"] or {}
      local total = achieve.achieved_count or 0
      if total < 3 then
        achieve.achieved_count = total + 1
        save["lan__luochong_achievement"] = achieve
        player:saveGlobalState("hidden-clouds", save)
      end
    end
  end
end

-- 准备阶段
luochong:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(self.name) and 
           player.phase == Player.Start
  end,
  on_use = function(self, event, target, player, data)
    triggerLuochong(player, event)
  end,
})

-- 卖血
luochong:addEffect(fk.Damaged, {
  mute = true,
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(self.name)
  end,
  on_use = function(self, event, target, player, data)
    triggerLuochong(player, event)
  end,
})

-- 每轮开始时
luochong:addEffect(fk.RoundStart, {
  mute = true,
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(self.name)
  end,
  on_use = function(self, event, target, player, data)
    triggerLuochong(player, event)
  end,
})

--战功：一时之宠
luochong:addEffect(fk.GameFinished, {
  priority = 0.0001,
  can_refresh = function(self, event, target, player, data)
    local temp = player:getGlobalSaveState("hidden-clouds") or {}
    local tempAchieve = temp["lan__luochong_achievement"] or {}
    local save = player:getGlobalSaveState("glory_days_Achieve") or {}
    local saveAchieve = save["一时之宠"] or {}
    return tempAchieve.achieved_count == 3 and --hidden-clouds存档满三，向战功存档进一，不可重复
    (saveAchieve == {} or not saveAchieve.num or saveAchieve.num == 0)
  end,
  on_refresh = function(self, event, target, player, data)
    F.addAchievement(player.room, nil, nil, nil, "一时之宠", nil, nil, {player}, false, "夜隐浮云")
    local temp = player:getGlobalSaveState("hidden-clouds") or {}
    temp["lan__luochong_achievement"] = nil -- 清空hidden-clouds的落宠存档
    player:saveGlobalState("hidden-clouds", temp)
  end
})

return luochong