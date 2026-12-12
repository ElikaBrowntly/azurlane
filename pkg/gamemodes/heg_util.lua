-- SPDX-License-Identifier: GPL-3.0-or-later
-- 双阴国战自用的国战工具库。
--
-- 原先 new_hegemony_mode.lua 直接 require "packages.hegemony.util"，一旦服务器没有
-- 安装国战包 hegemony，整个 hidden-clouds 拓展都会因为找不到模块而加载失败。
-- 这里只内联本模式实际用到的那部分逻辑，使双阴国战完全不再依赖 hegemony 拓展包。

local H = {}

H.GameEvent = {}

------------------------ 本拓展的技能名 ------------------------

-- 双阴国战自带的规则技能与标记技能统一加 yyfy_ 前缀。
-- 原因：服务器可能同时安装国战包 hegemony，它在 heg_mode 包里也定义了
-- heg_rule / vanguard_skill& / yinyangfish_skill& / companion_skill& /
-- wild_skill& / battle_royal& 这些同名技能，不加前缀引擎会报
-- “Duplicate skill ... detected[package exist heg_mode, new package yyfy_gamemodes]”。
-- 加前缀后两者可以共存，且本模式始终使用自己这一套，行为不受服务器是否装国战包影响。

--- 规则技能名（GameMode.rule 用）
H.RULE_SKILL = "yyfy_heg_rule"

--- 鏖战技能名
H.BATTLE_ROYAL_SKILL = "yyfy_battle_royal&"

--- 国战标记对应的技能名
H.MARK_SKILLS = {
  vanguard = "yyfy_vanguard_skill&",
  yinyangfish = "yyfy_yinyangfish_skill&",
  companion = "yyfy_companion_skill&",
  wild = "yyfy_wild_skill&",
}

------------------------ 势力相关 ------------------------

--- 获取势力（野心家为 role）
---@param player Player
---@return string
function H.getKingdom(player)
  local ret = player.kingdom
  if ret == "wild" then
    ret = player.role -- 野心家改为 role（即建国势力）
  end
  return ret
end

--- 势力判断
---@param from Player
---@param to Player
---@param diff boolean? @ 判断是否不同
---@return boolean
function H.compareKingdomWith(from, to, diff)
  if from == to then
    return not diff
  end
  if from.kingdom == "unknown" or to.kingdom == "unknown" then
    return false
  end
  local ret = H.getKingdom(from) == H.getKingdom(to)
  if diff then ret = not ret end
  return ret
end

--- from 明置后与 to 的势力判断
---@param from Player @ 将明置的角色
---@param to Player @ 另一角色
---@param diff boolean? @ 判断是否不同
---@return boolean?
function H.compareExpectedKingdomWith(from, to, diff)
  local room = Fk:currentRoom()
  if from == to then
    return not diff
  end

  if H.compareKingdomWith(from, to) then
    return not diff
  end
  if to.kingdom == "unknown" then
    return not diff
  end
  if from.kingdom == "unknown" then
    local kingdom = from:getMark("__heg_kingdom")
    local i = 1
    local lord = false

    for _, p in ipairs(room.players) do
      if H.getKingdom(p) == kingdom then
        i = i + 1
        if string.find(p.general, "lord") then
          lord = true
        end
      end
    end

    if i > #room.players // 2 and not lord then
      return diff
    elseif kingdom == H.getKingdom(to) then
      return not diff
    end
  end
  return diff
end

--- 获取势力角色数列表，注意键 unknown 的值为 nil
---@param room AbstractRoom @ 房间
---@param include_dead? boolean @ 包括死人
---@return table<string, number> @ 势力与角色数映射表
function H.getKingdomPlayersNum(room, include_dead)
  local kingdomMapper = {}
  for _, p in ipairs(include_dead and room.players or room.alive_players) do
    local kingdom = H.getKingdom(p)
    if kingdom ~= "unknown" then
      kingdomMapper[kingdom] = (kingdomMapper[kingdom] or 0) + 1
    end
  end
  return kingdomMapper
end

--- 获取与某角色势力相同的角色数
---@param room AbstractRoom @ 房间
---@param player? Player @ 角色，与此角色相同的势力
---@param kingdom? string @ 势力，与 player 参数至少要填写一个
---@param include_dead? boolean @ 包括死人
---@return integer
function H.getSameKingdomPlayersNum(room, player, kingdom, include_dead)
  assert(player or kingdom, "must provide player or kingdom")
  if player then kingdom = H.getKingdom(player) end
  if kingdom == "unknown" then return 0 end
  local ret = 0
  for _, p in ipairs(include_dead and room.players or room.alive_players) do
    if H.getKingdom(p) == kingdom then
      ret = ret + 1
    end
  end
  return ret
end

------------------------ 野心家相关 ------------------------

--- 野心家势力
H.wildKingdoms = {
  "heg_qin", "heg_qi", "heg_chu", "heg_yan", "heg_zhao", "heg_hanr",
  "heg_jin", "heg_han", "heg_xia", "heg_shang", "heg_zhou", "heg_liang",
}

--- 野心家武将钦点势力（本拓展没有对应武将，留空以备后用）
H.kingdomMapper = {}

--- 添加野心家武将钦点势力
---@param general string
---@param kingdom string
function H.addWildKingdomMap(general, kingdom)
  H.kingdomMapper[general] = kingdom
end

--- 野心家选择国家
---@param player ServerPlayer
---@param generalName string
---@return string? @ 建立的国家
function H.wildChooseKingdom(player, generalName)
  local room = player.room
  local allKingdoms = room:getBanner("all_kingdoms")
  table.insertTable(allKingdoms, { "unknown", "hidden" })

  local choice
  local all_choices = table.clone(H.wildKingdoms)
  local choices = table.clone(all_choices)
  for _, p in ipairs(room.players) do
    table.removeOne(choices, p.role)
  end
  if player.general == generalName and
      H.kingdomMapper[generalName] and H.kingdomMapper[generalName] ~= player.role then -- 野心家钦定
    if table.contains(choices, H.kingdomMapper[generalName]) then
      choice = H.kingdomMapper[generalName]
    else
      choice = room:askToChoice(player, {
        choices = choices,
        skill_name = H.RULE_SKILL,
        prompt = "#wild-choose",
        cancelable = false,
        all_choices = all_choices,
      })
    end
  elseif table.contains(allKingdoms, player.role) then
    choice = room:askToChoice(player, {
      choices = choices,
      skill_name = H.RULE_SKILL,
      prompt = "#wild-choose",
      cancelable = false,
      all_choices = all_choices,
    })
  end

  if choice then
    player.role = choice
    room:setPlayerProperty(player, "role_shown", true)
    room:broadcastProperty(player, "role")

    room:sendLog {
      type = "#WildChooseKingdom",
      from = player.id,
      arg = choice,
      arg2 = "wild",
    }
  end
  return choice
end

--- 询问加入建国
---@param player ServerPlayer
---@param generalName string
---@param isActive boolean
---@return boolean @ 是否成功加入
function H.AskForBuildCountry(player, generalName, isActive)
  local room = player.room
  if not (player.general == generalName and H.kingdomMapper[generalName]) then return false end
  local choices = { "heg_rule_join_country:" .. player.id .. "::" .. player.role, "Cancel" }
  for _, p in ipairs(room:getAlivePlayers()) do
    if p:getMark("__heg_join_wild") == 0 and p.kingdom ~= "wild" and not string.find(p.general, "lord") and
        (not isActive or p.general ~= "anjiang") then
      local choice = room:askToChoice(p, {
        choices = choices,
        skill_name = H.RULE_SKILL,
        prompt = "#wild_join-choose",
      })
      if choice ~= "Cancel" then
        room:setPlayerProperty(p, "role_shown", true)
        room:setPlayerProperty(p, "role", player.role)
        room:sendLog {
          type = "#WildChooseKingdom",
          from = p.id,
          arg = player.role,
          arg2 = "wild",
        }
        room:setPlayerProperty(p, "kingdom", "wild")
        room:setPlayerMark(p, "__heg_join_wild", 1)
        room:setPlayerMark(player, "__heg_construct_wild", 1)
        room:sendLog {
          type = "#SuccessBuildCountry",
          from = player.id,
          arg = player.role,
          arg2 = p.general,
        }
        room:recover({
          who = p,
          num = 1,
          recoverBy = player,
          skillName = H.RULE_SKILL,
        })
        if p:getHandcardNum() < 4 and not p.dead then
          p:drawCards(4 - p:getHandcardNum(), H.RULE_SKILL)
        end
        return true
      end
    end
  end
  return false
end

------------------------ 武将牌相关 ------------------------

--- 获取明置的武将牌数
---@param player Player
---@return integer
function H.getGeneralsRevealedNum(player)
  local num = 0
  if player.general ~= "anjiang" then num = num + 1 end
  if player.deputyGeneral and player.deputyGeneral ~= "anjiang" then num = num + 1 end
  return num
end

--- 是否明置所有武将牌
---@param player Player
---@return boolean
function H.allGeneralsRevealed(player)
  local num = H.getGeneralsRevealedNum(player)
  if player.deputyGeneral and player.deputyGeneral ~= "" then
    return num == 2
  else
    return num == 1
  end
end

-- 君主将：普通将 --> 君主将。本拓展没有君主将，留空以便日后扩展。
H.lordGenerals = {} ---@type table<string, string>

--- 获取所属势力的君主，可能为 nil
---@param room AbstractRoom
---@param player Player
---@return Player? @ 君主
function H.getHegLord(room, player)
  local kingdom = H.getKingdom(player)
  return table.find(room.alive_players, function(p)
    return p.kingdom == kingdom and not not string.find(p.general, "lord")
  end)
end

--- 询问亮将
---@param player ServerPlayer @ 被询问亮将的玩家
---@param params table @ 各种变量
---@return string @ 返回选择的选项（"m"、"d"、"md"、"Cancel"）
function H.askToRevealGenerals(player, params)
  local room = player.room
  if H.allGeneralsRevealed(player) then
    return "Cancel"
  end
  local skill_name = params.skill_name or H.RULE_SKILL
  local flag = params.flag or "md"
  local cancelable = params.cancelable == nil and true or params.cancelable
  local revealAll = params.revealAll == nil and true or params.revealAll

  local all_choices = {
    "revealMain:::" .. player:getMark("__heg_general"),
    "revealDeputy:::" .. player:getMark("__heg_deputy"),
    "revealAll",
    "Cancel",
  }
  local choices = {}
  if string.find(flag, "m") and player.general == "anjiang" and not player:prohibitReveal() then
    table.insert(choices, "revealMain:::" .. player:getMark("__heg_general"))
  end
  if string.find(flag, "d") and player.deputyGeneral == "anjiang" and not player:prohibitReveal(true) then
    table.insert(choices, "revealDeputy:::" .. player:getMark("__heg_deputy"))
  end
  if #choices == 2 and flag == "md" and revealAll then
    table.insert(choices, "revealAll")
  end
  if cancelable then
    table.insert(choices, "Cancel")
  end
  if #choices == 0 then
    return "Cancel"
  end

  local choice = room:askToChoice(player, {
    choices = choices,
    skill_name = skill_name,
    prompt = "#HegRevealGenerals",
    all_choices = all_choices,
    cancelable = false,
  })

  if choice:startsWith("revealMain") then
    player:revealGeneral(false)
    return "m"
  elseif choice:startsWith("revealDeputy") then
    player:revealGeneral(true)
    return "d"
  elseif choice == "revealAll" then
    player:revealGenerals()
    return "md"
  end
  return "Cancel"
end

--- 观看武将牌
---@param player ServerPlayer
---@param target ServerPlayer
---@param skillName string
---@param isMain? boolean @ 是否观看主将
---@param isDeputy? boolean @ 是否观看副将
---@param prompt? string
---@return string @ 返回被观看的武将
function H.viewGeneral(player, target, skillName, isMain, isDeputy, prompt)
  local generals = {
    isMain and target:getMark("__heg_general") or target.general,
    isDeputy and target:getMark("__heg_deputy") or target.deputyGeneral,
  }
  prompt = prompt or ("#ViewGeneral::" .. target.id .. ":" .. skillName .. ":" ..
      ((isMain and Fk:translate("mainGeneral") or "") .. (isDeputy and Fk:translate("deputyGeneral") or "")))
  local room = player.room
  room:askToCustomDialog(player, {
    skill_name = skillName,
    component = {
      -- 使用本拓展自带的 QML，不再引用 packages/hegemony/qml
      url = "packages/hidden-clouds/qml/KnownBothBox.qml",
      model = {
        url = "packages/utility/qml/models/ChooseGeneralsAndChoiceModel.qml",
        prop = {
          cards = generals,
          all_cards = generals,
          disable_cards = {},
          min = 0,
          max = 0,
          prompt = prompt,
          ok_options = { "OK" },
          cancel_options = {},
        },
      },
    },
  })
  room:sendLog {
    type = "#ViewGeneralLog",
    from = player.id,
    to = { target.id },
    arg = (isMain and Fk:translate("mainGeneral") or "") .. (isDeputy and Fk:translate("deputyGeneral") or ""),
  }
  return isMain and target:getMark("__heg_general") or target:getMark("__heg_deputy")
end

------------------------ 国战标记 ------------------------

--- 国战标记类型
---@alias HegMarkType "vanguard" | "yinyangfish" | "companion" | "wild"

--- 添加国战标记
---@param player ServerPlayer @ 角色
---@param markName string|HegMarkType @ 标记种类
---@param number? integer @ 数量，默认为1
function H.addHegMark(player, markName, number)
  local room = player.room
  local skill = H.MARK_SKILLS[markName]
  if not skill then return end
  number = number or 1
  room:addPlayerMark(player, "@!!" .. markName, number)
  room:handleAddLoseSkills(player, skill)
end

--- 移除国战标记
---@param room Room @ 房间
---@param player ServerPlayer @ 角色
---@param markName string|HegMarkType @ 标记种类
---@param number? integer @ 数量，默认为1
function H.removeHegMark(room, player, markName, number)
  local skill = H.MARK_SKILLS[markName]
  if not skill then return end
  number = number or 1
  room:removePlayerMark(player, "@!!" .. markName, number)
  if player:getMark("@!!" .. markName) == 0 then
    room:handleAddLoseSkills(player, "-" .. skill)
  end
end

------------------------ 鏖战 ------------------------

-- 进入鏖战：使用经典鏖战规则（【桃】只能当【杀】或【闪】使用或打出）。
-- 原先会按 old_battle_royal 设置切换到需要九鼎奇珍牌的“新鏖战”，
-- 那部分依赖 hegemony 的 nine_variations 牌包，这里统一使用经典鏖战。
---@param room Room
function H.enterBattleRoyalMode(room)
  room:doBroadcastNotify("ShowToast", Fk:translate("#EnterBattleRoyalMode"))
  room:sendLog { type = "#EnterBattleRoyalModeLog" }
  room:setTag("BattleRoyalMode", true)
  room:setBanner("@[:]BattleRoyalDummy", "BattleRoyalMode")
  for _, p in ipairs(room.alive_players) do
    room:handleAddLoseSkills(p, H.BATTLE_ROYAL_SKILL, nil, false)
  end
end

------------------------ 合纵 ------------------------

-- 合纵牌库。没有国战牌包时为空表，prepareDrawPile 不会贴任何标记。
H.allianceCards = {}

--- 向合纵库中加载一张卡牌
---@param card table @ 要加载的卡牌
function H.addCardToAllianceCards(card)
  table.insertIfNeed(H.allianceCards, card)
end

--- 向扩展包添加一张可合纵的牌
---@param extension Package
---@param name string
---@param suit integer
---@param number integer
function H.addAllianceCardSpec(extension, name, suit, number)
  extension:addCardSpec(name, suit, number)
  H.addCardToAllianceCards { name, suit, number }
end

Fk:loadTranslationTable {
  ["@!!vanguard"] = "先驱",
  [":@!!vanguard"] = "出牌阶段，你可以弃一枚“先驱”，将手牌摸至4张，然后观看一名其他角色的一张暗置武将牌。",
  ["@!!yinyangfish"] = "阴阳鱼",
  [":@!!yinyangfish"] = "出牌阶段，你可以弃一枚“阴阳鱼”，摸一张牌；弃牌阶段开始时，你可以弃一枚“阴阳鱼”，此回合手牌上限+2。",
  ["@!!companion"] = "珠联璧合",
  [":@!!companion"] = "出牌阶段，你可以弃一枚“珠联璧合”，摸两张牌；你可以弃一枚“珠联璧合”，视为使用【桃】。",
  ["@!!wild"] = "野心家",
  [":@!!wild"] = "你可以弃一枚“野心家”，执行“先驱”、“阴阳鱼”或“珠联璧合”的效果。",

  ["#HegRevealGenerals"] = "国战规则：请选择要明置的武将",
  ["#ViewGeneral"] = "%arg：观看 %dest 的 %arg2",
  ["#ViewGeneralLog"] = "%from 观看了 %to 的 %arg",
  ["#wild_join-choose"] = "加入建国",
}

return H
