-- SPDX-License-Identifier: GPL-3.0-or-later
-- 夜隐浮云·麻将模式定义
-- 规则：雀魂/立直麻将（三赤、有击飞、无古役、无番缚、有振听、有食断、有立直）
-- 四人局初始每人 25000 点；三人局（三麻）初始每人 35000 点、返し点 40000 点。
-- 半庄两圈（东场 4 局 + 南场 4 局，round>8）结束后按点数判胜。
-- 三麻：去掉 2~8 万共 108 张、无吃、可拔北，北为特殊牌，不作为任何人的自风。
-- 庄家随机东起（主公），逆时针行牌，门风随庄家旋转、场风东/南，均计入起胡役。
-- 占位牌由 yyfy_mahjong_tiles 提供，具体牌面由作者后续补充。

local Talents = require "packages.hidden-clouds.pkg.mahjong_girls.effects"
local desc_yyfy_mahjong = [[
  # 夜隐浮云·麻将

  牌桌外观可选「雀魂风格」或「线下牌桌」，不改变规则。点击桌布按钮可选择本地图片，仅自己可见。

  四人可额外开启「天才麻将少女」，每人独立选将，可重复，沿用所选规则预设。
  - 切牌：点击手牌使其上浮，再点同一张确认。点其他可用牌可改选。
  - 制衡：你的回合限一次，立直前，摸牌（含庄家起手第十四张、岭上）后，可点手牌上方的「制衡」，再选牌确认弃一摸一。再次点按钮取消，不开启则正常切牌。弃牌进河、计振听，仅能荣和。补摸不能连续制衡，活牌山为空时不能发动。
  - 岭上开花：每局起手保证一组暗刻。你的杠不破坏门前清，吃和未升级的碰仍破坏门前清。开杠前已听且杠后仍听，可将岭上牌视为得点最高的和牌张自摸。按视为的牌计算宝牌，未替换实体牌。

  <font color='red' >基于雀魂（立直麻将）规则的二人 / 三人 / 四人民间麻将。</font>

  一. 用牌

  - 万筒索数牌 1~9 各 4 张（其中红五仅 1 张，其余 3 张），字牌東南西北白發中各 4 张，共 136 张。
  - 三麻：去掉 2~8 万共 28 张，共 108 张；红五为 0p / 0s。北为特殊牌，可留手也可拔北。

  二. 基本规则

  - 四人局每人 25000 点，三麻每人 35000 点，按点数结算（有击飞：点数为负立即结束，0 分不击飞；此时不足 1000 分不能立直）。
  - 庄家起手 14 张，闲家 13 张；碰、杠、吃、立直、胡均在被切牌时询问。
  - 三赤：红五作赤宝牌计 1 番。有食断：副露后仍可断幺。无古役、无番缚（0 番按 1 番结算）。
  - 有振听：牌河含有自己听牌时不荣（可自摸）。有立直（含一发）。
  - 开杠摸岭上牌时从活牌山末端补山。杠宝牌、杠里宝牌及流局条件依所选规则；雀魂规明杠和加杠延迟翻牌，ML 规即时翻牌。
  - 流局听牌结算：1 人听其余各给 1000；2 人听两个没听者各给听牌者 1500；3 人听没听者给其他人各 1000。
  - 半庄共 8 局（东场 4 局 + 南场 4 局），结束后按点数排出 1-4 位；同分按东一局初始位次排序。
  - 有西入（地方规则开关）：南四过庄后若无人达到返し点（四麻 30000 / 三麻 40000），则由最初庄家续坐西一局（门风仍东、场风转西），此后每局结束有人达返し点立即终局（无刷分），最多打到北四强制结束。
  - 有地方规则：两立直（第一巡无人鸣牌时立直，2 番）、四风连打（第一巡四家打出同一风牌则流局）、流局满贯（流局时弃牌全幺九且未被鸣者视为满贯自摸）、一炮双响。
  - 随机选一人东起为庄（主公），其余为反贼；逆时针行牌。庄家和牌或流局时庄家听牌则连庄，否则下家为新庄。

  三. 三麻（三人麻将）

  - 只有东、南、西三家，座次排列与四麻相同；北不是任何人的自风。庄家决定与连庄方式同四麻。
  - 无吃，副露只有碰、杠。手中持有北时，摸牌后可「拔北」：相当于补花，从岭上补一张；若自摸，可成立岭上开花。
  - 拔北算鸣牌，会破坏一发，并使此后他人的地和、九种九牌、两立直无法出现；但不算副露，不破坏门前清，也不计入手牌（断幺九、清一色等役不计北）。
  - 每拔一张北 +1 番，显示为「拔北宝牌」；留在手牌中未拔的北不计。若宝牌指示牌为西，则每有一张西指示牌，手牌中的北与拔出的北都额外 +1 番（计入「宝牌」栏）。
  - 手牌听北者可以荣和别家的拔北牌，但不视为抢杠。碰牌后不能立即拔北（未摸牌）；杠后摸了岭上牌则可以拔北。
  - 起始 35000 点，返し点 40000 点。

  三·五. 二人麻将（经典模式）

  - 两名玩家坐对家，南家 / 北家由两个人机充当（武将随机为男士兵 / 女士兵）；人机只摸起手牌，不参与摸牌、切牌与结算。
  - 最初庄家由双方各掷两枚骰子决定（点数大者坐庄，平局重掷）；之后庄家胡牌或听牌可连庄，被闲家自摸、放铳、流局未听则过庄。
  - 庄家自风为东，闲家自风为西；不能吃，副露只能碰 / 杠对家的舍牌。
  - 半庄共 4 局（东场 2 局 + 南场 2 局），两人各坐两次庄。尾亲庄家胡牌 / 听牌时，未达 30000 点或落后对家则连庄，两项均达成则结算半庄；尾亲流局且庄家未听时检测西入，庄家放铳则结束半庄。
  - 自摸损（可选）：开启时自摸只由对家支付四麻中的一份（如闲家自摸 8000，庄家付 4000）；关闭时对家需支付四麻自摸总额（如 8000），荣和金额不变。
  - 对决模式见下节。

  三·六. 二人麻将（对决模式 · 九州双人麻将）

  - 来自《天和街浪子》中由原田克美提出的二人麻将规则。场上只有两名玩家，轮流摸牌；只能自摸、不能荣和，因此没有振听。
  - 初始每人 50000 点，击飞有效（点数低于 0 立即终局）；终局时剩余供托归点数最高者。半庄共 4 局（东场 2 局 + 南场 2 局）；掷骰定首庄。按漫画规则，非尾亲时只要子家不和牌，亲家就不变（亲家和牌或流局均连庄、本场 +1）；子家自摸才换庄。尾亲的终局判定见下。
  - 阶段A：正常摸、切、吃、碰、杠（可以吃对家的舍牌；暗杠一定可以，碰后可加杠）。门清（含暗杠）在自己的摸牌后、切牌前询问「立直并宣言听牌 / 宣言听牌 / 默听」；选择立直或宣言听牌后，只能打出一张能保持听牌的牌（其余牌变灰），玩家选哪张就按哪张的听牌进入阶段B；选择默听则正常切牌，不出现限制选牌界面。非门清状态仍在切牌后询问，且只有「宣言听牌 / 默听」两个选项；若非门清状态下所有待牌都无役，则不允许宣言听牌。双方各打满 18 张牌仍无人宣言时，阶段A流局。
  - 阶段B：宣言者为攻方，对方为守方。守方每次猜两张攻方可能听牌的牌（包括无役的听牌张；猜过的牌不可再猜，猜牌表中会变黑）；只要猜中其中一张，本局流局，攻方亮牌证明听牌，收取 1000 点听牌料；按漫画，亲家不变（连庄、本场 +1）。
  - 若没猜中，攻方从牌山连摸 5 张：摸到能和的牌可选择自摸、开暗杠/加杠，或扣下不公布继续摸；摸到不能和但能开杠的牌可选择开杠，否则必须亮出。开杠后从岭上补一张并翻杠宝牌（岭上牌不计入这 5 张）。5 张内没有和牌则守方再次猜两张，如此循环，直到攻方自摸、守方猜中或牌山摸尽。牌山摸尽时攻方亮牌并收 1000 点听牌料。
  - 阶段A中若双方都默听而流局，双方均不支付罚符；只一方听牌时，未听者支付 1000 点听牌料。
  - 尾亲结束时：庄家未和牌且未作为听牌者（被闲家自摸、阶段B猜中、荒牌等）则直接终局结算；庄家听牌（仍在阶段A，或作为攻方进入阶段B并亮牌）或庄家和牌时，比较庄闲点数：庄家点数不高于闲家则连庄，否则终局结算。
  - 对决模式下，立直、宝牌、里宝牌均照常启用；阶段A允许吃对家的舍牌；自摸由对家支付四麻自摸的总额（不受经典模式"自摸损"选项影响）。

  四. 役与番（计分与雀魂一致）

  - 1番1000 / 2番2000 / 3番3900 / 4-5番8000 / 6-7番12000 / 8-10番16000 / 11-12番24000 / 13番32000。
  - 荣胡时庄家被荣为子家的 1.5 倍；自摸按 300/500、500/1000 等子/庄分付。
  - 天和、地和、国士无双、大三元、大四喜、小四喜、四暗刻、字一色、九莲宝灯等役满按 13 番记（32000/48000）；国士无双十三面、四暗刻单骑、纯正九莲宝灯为两倍役满（64000/96000）。
  - 立直棒 1000 点随和牌由赢家获得。
]]

local W = require "ui_emu.preferences"
local RULES = require "packages.hidden-clouds.pkg.gamemodes.yyfy_mahjong_rules"

-- 按键：4 人用"游戏规则"三预设；3 人不可选（整项隐藏，回退雀魂规则）；
-- 2 人用"经典模式 / 对决模式"（对决模式为九州双人麻将），经典模式并可开关"自摸损"。
local function applyRoomRules(room)
  local n = #room.players
  if n == 2 then
    RULES.applyPreset("yyfy_mj_rule_jousou")
    RULES.twoPlayerMode = true
    RULES.duelMode = room:getSettings("yyfy_mj_rule_preset_2p") == "yyfy_mj_rule_duel"
    local wear = room:getSettings("yyfy_mj_self_wear")
    RULES.selfWear = (wear == nil) and true or (wear and true or false)
    if RULES.duelMode then
      RULES.selfWear = false
      RULES.tobi = true
      RULES.duelAllowRiichi = true
      RULES.duelAllowChi = true
      RULES.duelDraws = 5
      RULES.duelPenalty = 1000
      RULES.duelStartScore = 50000
      RULES.duelTurns = 18
      RULES.seiu = false
      RULES.nineTerminals = false
      RULES.nagashiMangan = false
      RULES.fourWindAbort = false
      RULES.fourRiichiAbort = false
      RULES.fourKanAbort = false
      RULES.fiveKanAbort = false
    end
  elseif n == 3 then
    RULES.applyPreset("yyfy_mj_rule_jousou")
    RULES.twoPlayerMode = false
    RULES.duelMode = false
    RULES.selfWear = true
  else
    -- 4 人（或更多）：使用创建房间时选择的“游戏规则”预设，未选择时回退雀魂规则
    RULES.applyPreset(room:getSettings("yyfy_mj_rule_preset") or "yyfy_mj_rule_jousou")
    RULES.twoPlayerMode = false
    RULES.duelMode = false
    RULES.selfWear = true
  end
end

-- 麻将模式人机选将池：优先使用雀魂扩展（MahjongSoul_hs）中的武将。
-- 仅当服务器安装并在本房间启用了该扩展包时才生效，否则回退到所有可用武将。
local function getMahjongSoulGeneralPool()
  local target_package = "MahjongSoul_hs"
  local pkg = Fk.packages[target_package]
  if not pkg or pkg.type ~= Package.GeneralPack then return {} end

  -- 通过扩展包索引确认该包确实随扩展安装（兼容不同的扩展加载方式）
  local installed = false
  for _, extension in ipairs(Fk.extension_names) do
    for _, package_name in ipairs(Fk.extensions[extension] or {}) do
      if package_name == target_package then
        installed = true
        break
      end
    end
    if installed then break end
  end
  if not installed then return {} end

  local pool = {}
  for _, g in ipairs(pkg.generals) do
    if Fk:canUseGeneral(g.name) then
      table.insert(pool, g.name)
    end
  end
  return pool
end

local yyfy_mahjong_getLogic = function()
  local yyfy_mahjong_logic = GameLogic:subclass("yyfy_mahjong_logic")

  function yyfy_mahjong_logic:prepareGlobalSkills()
    self:addTriggerSkill(Fk.skills["game_rule"] --[[@as TriggerSkill]])
    for _, trig in ipairs(Fk.global_trigger) do
      if trig:getSkeleton().name ~= "mobile_effect" then
        self:addTriggerSkill(trig)
      end
    end
  end

  function yyfy_mahjong_logic:initialize(room)
    GameLogic.initialize(self, room)
    -- 应用创建房间时选择的"游戏规则"预设（未选择时回退到雀魂规则）
    applyRoomRules(room)
    -- 二人 2 人（1 庄 + 1 闲，南家 / 北家人机在开局时另行加入）、
    -- 三麻 3 人（1 庄 + 2 闲）、四麻 4 人（1 庄 + 3 闲）
    self.role_table = {
      nil,
      { "lord", "rebel" },
      { "lord", "rebel", "rebel" },
      { "lord", "rebel", "rebel", "rebel" },
    }
    self.room.settings._game.luckTime = 0
  end

  function yyfy_mahjong_logic:assignRoles()
    local room = self.room
    local n = #room.players
    local roles = self.role_table[n]
    room:shuffleTable(roles)

    for i = 1, n do
      local p = room.players[i]
      p.role = roles[i]
    end
  end

  function yyfy_mahjong_logic:chooseGenerals()
    local room = self.room ---@type Room
    local players = room.players
    room:setCurrent(players[1])
    local all_generals = table.map(Fk:getAllGenerals(), function(g) return g.name end) or { "liubei" }
    -- 人机选将：优先从雀魂扩展的武将中随机，未安装/未启用时回退到全部武将
    local ai_generals = getMahjongSoulGeneralPool()
    if #ai_generals == 0 then ai_generals = all_generals end

    for _, p in ipairs(players) do
      if Talents.enabled(room) then
        local choice = p.id > 0 and room:askToChoice(p, {
          choices = table.simpleClone(Talents.generals), skill_name = "yyfy_mahjong_girls",
          prompt = "#yyfy_mj_pick", cancelable = false,
        }) or room:tableRandomPick(Talents.generals)
        p.general = Talents.skills[choice] and choice or Talents.generals[1]
      elseif p.id > 0 then
        p.general = p._splayer:getAvatar() or "liubei"
      else
        p.general = room:tableRandomPick(ai_generals)
      end
      room:broadcastProperty(p, "general")
      room:broadcastProperty(p, "deputyGeneral")
      room:setPlayerProperty(p, "role_shown", true)
      room:broadcastProperty(p, "role")
    end
  end

  function yyfy_mahjong_logic:attachSkillToPlayers()
    local room = self.room
    for _, p in ipairs(room.players) do
      room:handleAddLoseSkills(p, "yyfy_mj_pon", nil, false, true)
      room:handleAddLoseSkills(p, "yyfy_mj_kan", nil, false, true)
      room:handleAddLoseSkills(p, "yyfy_mj_chi", nil, false, true)
      room:handleAddLoseSkills(p, "yyfy_mj_riichi", nil, false, true)
      room:handleAddLoseSkills(p, "yyfy_mj_ron", nil, false, true)
      room:handleAddLoseSkills(p, "yyfy_mj_tsumo", nil, false, true)
      -- 三麻拔北（四麻不会触发，保留技能无副作用）
      room:handleAddLoseSkills(p, "yyfy_mj_kita", nil, false, true)
      if Talents.enabled(room) and Talents.skills[p.general] then
        room:handleAddLoseSkills(p, Talents.skills[p.general], nil, false, true)
      end
    end
  end

  return yyfy_mahjong_logic
end

local yyfy_mahjong_mode = fk.CreateGameMode {
  name = "yyfy_mahjong",
  -- 二人 / 三人 / 四人麻将（升序：加号增加人数、减号减少人数）
  playerNums = { 2, 3, 4 },
  logic = yyfy_mahjong_getLogic,
  rule = "#yyfy_mahjong_rule&",
  is_counted = function(self, room)
    return #room.players >= 2
  end,
  whitelist = function(self, pkg)
    if pkg.type ~= Package.CardPack then return true end
    return pkg.name == "yyfy_mahjong_tiles"
  end,
  surrender_func = function(self, playedTime)
    return { text = "yyfy_mahjong_surrender", passed = false }
  end,
  get_adjusted = function(self, player)
    return {}
  end,
  build_draw_pile = function(self)
    local room = Fk:currentRoom()
    -- 牌山完全由本模式现场印。yyfy_mahjong_tiles 里的 136 张牌只用于给引擎登记牌名/牌面，
    -- 不能再作为普通牌堆加进来，否则牌山会变成双倍（引擎按 136 / 108 张设计）。
    local draw, void = {}, {}
    local function printNTimes(name, n, number)
      for _ = 1, n do table.insert(draw, room:printCard(name, Card.NoSuit, number or 1).id) end
    end
    -- 数牌：1~9 各 4 张，其中 5 的若干张换作红五（0 结尾）；点数 = 牌面数字（红五=5）
    -- 赤宝牌数量（RULES.redFives）：0 = 无赤；1 = 三赤（各花色 1 张）；2 = 四赤（筒子 2 张）
    -- 三麻：去掉 2~8 万（共 28 张），牌堆共 108 张；红五只保留 0p / 0s。
    -- 开局时再次按房间设置应用预设，确保与玩家最终选择一致
    applyRoomRules(room)
    local sanma = #room.players == 3
    for _, s in ipairs{ "m", "p", "s" } do
      for i = 1, 9 do
        -- 三麻没有 2~8 万
        if not (sanma and s == "m" and i >= 2 and i <= 8) then
          if i == 5 then
            local redCount = RULES.redFives or 1
            local red
            if sanma then
              if redCount <= 0 then red = 0
              else red = (redCount == 2 and s == "p") and 2 or 1 end
            else
              if redCount <= 0 then red = 0
              elseif redCount == 1 then red = 1
              else red = (s == "p") and 2 or 1 end
            end
            printNTimes(("yyfy_5%s"):format(s), 4 - red, 5)
            printNTimes(("yyfy_0%s"):format(s), red, 5)
          else
            printNTimes(("yyfy_%d%s"):format(i, s), 4, i)
          end
        end
      end
    end
    -- 字牌：東南西北白發中各 4 张（三麻的北既可留手，也可拔北）
    for _, h in ipairs{ "ton", "nan", "sha", "pei", "haku", "hatsu", "chun" } do
      printNTimes("yyfy_" .. h, 4, 1)
    end
    return draw, void
  end,
  ui_settings = {
    W.SwitchRow {
      _settingsKey = "yyfy_mj_talent",
      title = "yyfy_mj_talent",
      value = function(settings) return settings._mode and settings._mode.yyfy_mj_talent == true or false end,
      visible = function(settings) return settings.playerNum == 4 end,
    },
    W.ComboRow {
      _settingsKey = "yyfy_mj_table",
      title = "yyfy_mj_table",
      model = { "yyfy_mj_soul", "yyfy_mj_felt" },
    },
    -- 4 人：三套预设（3 人时整项隐藏）
    W.ComboRow {
      _settingsKey = "yyfy_mj_rule_preset",
      title = "yyfy_mj_rule_preset",
      model = { "yyfy_mj_rule_jousou", "yyfy_mj_rule_ml", "yyfy_mj_rule_a1" },
      visible = function(settings) return settings.playerNum == 4 end,
    },
    -- 2 人：经典模式 / 对决模式（九州双人麻将）
    W.ComboRow {
      _settingsKey = "yyfy_mj_rule_preset_2p",
      title = "yyfy_mj_rule_preset",
      model = { "yyfy_mj_rule_classic", "yyfy_mj_rule_duel" },
      value = function(settings)
        local saved = settings._mode and settings._mode["yyfy_mj_rule_preset_2p"]
        return (saved == "yyfy_mj_rule_duel") and "yyfy_mj_rule_duel" or "yyfy_mj_rule_classic"
      end,
      visible = function(settings) return settings.playerNum == 2 end,
    },
    -- 2 人经典模式：自摸损（对决模式下隐藏）
    W.SwitchRow {
      _settingsKey = "yyfy_mj_self_wear",
      title = "yyfy_mj_self_wear",
      value = function(settings)
        local saved = settings._mode and settings._mode["yyfy_mj_self_wear"]
        if saved == nil then return true end
        return saved and true or false
      end,
      visible = function(settings)
        if settings.playerNum ~= 2 then return false end
        local mode = settings._mode and settings._mode["yyfy_mj_rule_preset_2p"]
        return mode ~= "yyfy_mj_rule_duel"
      end,
    },
  },
}

Fk:addMiniGame {
  name = "yyfy_mj_result",
  qml_path = "packages/hidden-clouds/qml/YyfyMahjongResultBox",
  -- 只读展示，不返回结果，因此不需要 model
}

Fk:loadTranslationTable {
  ["yyfy_mahjong"] = "麻将（二/三/四人）",
  [":yyfy_mahjong"] = desc_yyfy_mahjong,
  ["yyfy_mahjong_surrender"] = "麻将模式下不可投降",
  ["yyfy_mahjong_tiles"] = "夜隐浮云·麻将牌",
  ["#yyfy_mahjong_rule&"] = "夜隐浮云·麻将",
  ["yyfy_mj_rule_preset"] = "游戏规则",
  ["yyfy_mj_rule_jousou"] = "雀魂规则",
  ["yyfy_mj_rule_ml"] = "ML规则",
  ["yyfy_mj_rule_a1"] = "A-1规则",
  ["yyfy_mj_rule_classic"] = "经典模式",
  ["yyfy_mj_rule_duel"] = "对决模式",
  ["yyfy_mj_self_wear"] = "自摸损",
  [":yyfy_mj_self_wear"] = "二人经典模式专用：开启时自摸只由对家支付四麻中的一份（如闲家自摸 8000，庄家只付 4000）；关闭时对家需支付四麻自摸总额（如 8000），荣和金额不变。",
  ["#yyfy_mj_dice"] = "掷骰定庄：%arg 坐庄",

  ["yyfy_mj_pon"] = "碰",
  ["yyfy_mj_kan"] = "杠",
  ["yyfy_mj_kan_act"] = "杠",
  ["yyfy_mj_kakan_act"] = "杠",
  ["yyfy_mj_kita"] = "拔北",
  ["yyfy_mj_chi"] = "吃",
  ["yyfy_mj_riichi"] = "立直",
  ["yyfy_mj_ron"] = "荣和",
  ["yyfy_mj_tsumo"] = "自摸",

  ["yyfy_mj_no_act"] = "不操作",
  ["yyfy_mj_kyuushu_abort"] = "九种九牌流局",
  ["yyfy_mj_claim_wait"] = "不操作",
  ["yyfy_mj_claim"] = "副露",
  ["yyfy_mj_meld"] = "副露",
  ["yyfy_mj_discard"] = "已打出",
  ["yyfy_mj_play"] = "打牌",

  ["@yyfy_mj_points"] = "点数",
  ["@yyfy_mj_dora"] = "宝牌",
  ["@yyfy_mj_round"] = "",
  ["@yyfy_mj_dealer"] = "庄家",
  ["@yyfy_mj_riichi"] = "立直",
  ["@@yyfy_newDraw-inhand"] = "新摸",
  ["@@yyfy_dora-inhand"] = "宝牌",
  ["@@yyfy_dora"] = "宝牌",

  [":yyfy_mj_pon"] = "用两张相同的牌，副露任意其他家打出的同一张牌，组成一个明刻。如手里的1万1万去碰对家的1万。",
  [":yyfy_mj_kan"] = "四张相同的牌可以杠，分为①明杠：手里有暗刻（三张相同牌），别家打出第四张；②暗杠：自家摸到四张相同牌；③加杠：已通过“碰”副露到明刻，且自家摸到第四张相同牌。只有暗杠不计入副露，保持门前清状态。",
  [":yyfy_mj_chi"] = "用两张相邻或仅差1的数牌，副露上家打出的相邻数牌，使其能组成一个顺子。如手里的3饼4饼吃上家2饼或者5饼；手里6索8索吃上家7索。",
  [":yyfy_mj_riichi"] = "在门前清（未进行任何副露）状态下达到听牌状态，可以支付1000分立直，宣告听牌，此后不能改变听牌型；但奖励玩家在胡牌时多计入1番，且可以翻开里宝牌。",
  [":yyfy_mj_ron"] = "在有役且未振听情况下，别家打出自家听牌待牌，可以胡牌，结束该本场，该家向你支付分数。",
  [":yyfy_mj_tsumo"] = "在有役情况下，自己摸到自家听牌待牌，可以自摸，结束该本场，所有人向你支付分数。",
  [":yyfy_mj_kita"] = "三麻专用：手中持有北时，在摸牌后可拔北。拔北相当于补花，从岭上补一张牌；北不计入手牌与副露，每拔一张 +1 番（拔北宝牌），岭上自摸可成立岭上开花。听北者可荣和别家的拔北牌（不视为抢杠）。",

  ["#yyfy_mj_round"] = "第 %arg 局开始，庄家为 %arg2",
  ["#yyfy_mj_renchan"] = "%arg 连庄！",
  ["#yyfy_mj_dealer_change"] = "换庄：%arg → %arg2",
  ["#yyfy_mj_dora_log"] = "宝牌指示牌翻出：%arg",
  ["#yyfy_mj_ura_log"] = "里宝牌翻出：%arg",
  ["#yyfy_mj_claim_cancel"] = "%arg 取消了副露",
  ["#yyfy_mj_discard_tsumogiri"] = "%arg 摸切了 %arg2",
  ["#yyfy_mj_discard_tegiri"] = "%arg 手切了 %arg2",
  ["#yyfy_mj_riichi_log"] = "%arg 立直！",
  ["#yyfy_mj_kita_log"] = "%arg 拔北",
  ["#yyfy_mj_kan_log"] = "%arg %arg2了 %arg3",
  ["#yyfy_mj_claim_log"] = "%arg %arg2了 %arg3",
  ["#yyfy_mj_win"] = "%arg 和牌！%arg2 番 %arg3 点",
  ["#yyfy_mj_yaku"] = "和牌役：%arg",
  ["#yyfy_mj_exhaustive"] = "本局流局",
  ["#yyfy_mj_fly"] = "%arg 点数为负被击飞，游戏结束！",
  ["#yyfy_mj_missing_tile"] = "缺少麻将牌卡组，无法开始游戏！",
  ["#yyfy_mj_four_kan"] = "四杠散了，本局流局",
  ["#yyfy_mj_four_wind"] = "四风连打，本局流局",
  ["#yyfy_mj_four_riichi"] = "四家立直，本局流局",
  ["#yyfy_mj_five_kan"] = "五杠流局，本局流局",
  ["#yyfy_mj_triple_ron"] = "三家和了，本局流局",
  ["#yyfy_mj_kyuushu"] = "%arg 宣告九种九牌，本局流局",
  ["#yyfy_mj_nagashi"] = "%arg 流局满贯！",

  ["#yyfy_mj_discard_prompt"] = "点选手牌，再点同一张打出",
  ["#yyfy_mj_kyuushu_prompt"] = "起手已有九种以上幺九牌，是否宣告九种九牌流局？",
  ["#yyfy_mj_tsumo_prompt"] = "自摸！是否和牌？",
  ["#yyfy_mj_chiihou_prompt"] = "地和！是否和牌？",
  ["#yyfy_mj_ron_prompt"] = "荣！是否和牌？",
  ["#yyfy_mj_chankan_prompt"] = "抢杠！是否和牌？",
  ["#yyfy_mj_pon_prompt"] = "是否碰？",
  ["#yyfy_mj_damingkan_prompt"] = "是否大明杠？",
  ["#yyfy_mj_chi_prompt"] = "是否吃？",
  ["#yyfy_mj_chi_choose_prompt"] = "请选择用来吃牌的两张牌",
  ["#yyfy_mj_pon_choose_prompt"] = "请选择用来碰牌的两张牌",
  ["#yyfy_mj_claim_prompt"] = "请选择要发动的副露操作",
  ["#yyfy_mj_riichi_prompt"] = "是否立直：付出代价但胡牌时获得奖励？",
  ["#yyfy_mj_riichi_confirm_prompt"] = "确定立直吗？点击取消将放弃立直",
  ["#yyfy_mj_riichi_discard_prompt"] = "立直：点选手牌，再点同一张确认（之后不可改听）",
  ["#yyfy_mj_act_prompt"] = "请选择操作",
  ["#yyfy_mj_kita_prompt"] = "手中持有北，是否拔北（从岭上补一张）？",

  ["yyfy_mj_duel_guess"] = "猜牌",
  ["yyfy_mj_duel_declare_riichi"] = "立直并宣言听牌",
  ["yyfy_mj_duel_declare_tenpai"] = "宣言听牌",
  ["yyfy_mj_duel_declare_no"] = "默听（不宣言）",
  ["yyfy_mj_duel_tsumo"] = "自摸和牌",
  ["yyfy_mj_duel_decline"] = "扣下继续",
  ["yyfy_mj_duel_kan_closed"] = "暗杠",
  ["yyfy_mj_duel_kan_added"] = "加杠",
  ["yyfy_mj_duel_reveal"] = "亮出",
  ["#yyfy_mj_duel_declare_prompt"] = "听牌了：是否宣言听牌？（宣言后不可改听，立刻进入阶段B）",
  ["#yyfy_mj_duel_declare_pre_prompt"] = "可以立直或宣言听牌：选择后请打出一张能保持听牌的牌；也可以默听。",
  ["#yyfy_mj_duel_declare_pre_no_riichi_prompt"] = "可以宣言听牌：选择后请打出一张能保持听牌的牌；也可以默听。",
  ["#yyfy_mj_duel_declare_discard_prompt"] = "宣言听牌：点选手牌，再点同一张确认（之后不可改听）",
  ["#yyfy_mj_duel_declare_tenpai"] = "%arg 宣言听牌！",
  ["#yyfy_mj_duel_guess_prompt"] = "请猜测两张对手可能听牌的牌（已猜过的牌不可再选）",
  ["#yyfy_mj_duel_guess_hit"] = "%arg 猜中 %arg2！",
  ["#yyfy_mj_duel_guess_miss"] = "%arg 猜 %arg2 未中，%arg3 开始连续摸牌",
  ["#yyfy_mj_duel_wait_reveal"] = "%arg 听牌：%arg2",
  ["#yyfy_mj_duel_penalty"] = "%arg 听牌成立，收取 %arg2 点听牌料",
  ["#yyfy_mj_duel_exhaustive"] = "阶段B牌山摸尽，本局流局",
  ["#yyfy_mj_duel_reveal"] = "%arg 亮出 %arg2",
  ["#yyfy_mj_duel_tsumo_prompt"] = "摸到和牌：是否自摸？也可以扣下不公布继续摸",
  ["#yyfy_mj_duel_tsumo_kan_prompt"] = "摸到和牌且可以开杠：是否自摸？也可以开杠或扣下继续",
  ["#yyfy_mj_duel_kan_prompt"] = "摸到可以开杠的牌：是否开杠？不开杠则亮出",

  ["yyfy_mj_dora"] = "宝牌",
  ["yyfy_mj_ura"] = "里宝牌",
  ["yyfy_mj_dora_indicator"] = "宝牌指示牌",
  ["yyfy_mj_ura_indicator"] = "里宝指示牌",
  ["yyfy_mj_yakuman"] = "役满",
  ["yyfy_mj_yakuman_multi"] = "倍役满",
  ["yyfy_mj_aka"] = "赤宝牌",
  ["yyfy_mj_riichi_caption"] = "已立直。。。",
  ["yyfy_mj_riichi_waits"] = "听牌：",
  ["yyfy_mj_han"] = "番",
  ["yyfy_mj_fu"] = "符",
  ["yyfy_mj_total_han"] = "合计 ",
  ["yyfy_mj_result_tsumo"] = "自摸",
  ["yyfy_mj_result_ron"] = "荣和",

  -- 左上角常驻状态栏（只对本人显示）
  -- 该 banner 的 mark 名留空，使左上角只显示正文（如"2向听"/"已立直 3索6索"）
  ["@yyfy_mj_status"] = "",
  ["yyfy_mj_status_riichi"] = "已立直",
  ["yyfy_mj_status_tenpai"] = "听牌",
  ["yyfy_mj_status_shanten"] = "向听",
  ["yyfy_mj_status_furiten"] = "振听",
  ["yyfy_mj_status_noyaku"] = "无役",
  ["yyfy_mj_status_maybenoyaku"] = "可能无役",
  ["yyfy_mj_riichi_declare_hint"] = "立直宣言",
  ["yyfy_mj_no_wait"] = "不听",

  ["yyfy_yaku_riichi"] = "立直",
  ["yyfy_yaku_daburu_riichi"] = "两立直",
  ["yyfy_yaku_ippatsu"] = "一发",
  ["yyfy_yaku_tsumo"] = "门前清自摸和",
  ["yyfy_yaku_pinhu"] = "平和",
  ["yyfy_yaku_yakuhai"] = "役牌",
  ["yyfy_yaku_shousangen"] = "小三元",
  ["yyfy_yaku_sanshoku"] = "三色同顺",
  ["yyfy_yaku_sanshoku_tri"] = "三色同刻",
  ["yyfy_yaku_ittsu"] = "一气通贯",
  ["yyfy_yaku_toitoi"] = "对对和",
  ["yyfy_yaku_sanankou"] = "三暗刻",
  ["yyfy_yaku_ryanpeikou"] = "两杯口",
  ["yyfy_yaku_iipeikou"] = "一杯口",
  ["yyfy_yaku_tanyao"] = "断幺九",
  ["yyfy_yaku_honitsu"] = "混一色",
  ["yyfy_yaku_chinitsu"] = "清一色",
  ["yyfy_yaku_chanta"] = "混全带幺九",
  ["yyfy_yaku_junchan"] = "纯全带幺九",
  ["yyfy_yaku_rinshan"] = "岭上开花",
  ["yyfy_yaku_haitei"] = "海底捞月",
  ["yyfy_yaku_houtei"] = "河底捞鱼",
  ["yyfy_yaku_chankan"] = "抢杠",
  ["yyfy_yaku_sankantsu"] = "三杠子",
  ["yyfy_yaku_chiitoi"] = "七对子",
  ["yyfy_yaku_dora"] = "宝牌",
  ["yyfy_yaku_kita"] = "拔北宝牌",
  ["yyfy_yaku_ura"] = "里宝牌",
  ["yyfy_yaku_aka"] = "红宝牌",
  -- 古役（RULES.oldYaku）
  ["yyfy_yaku_tsubame"] = "燕返",
  ["yyfy_yaku_kanshouhou"] = "杠上炮",
  ["yyfy_yaku_shaniirotou"] = "十二落抬",
  ["yyfy_yaku_gomonchii"] = "五门齐",
  ["yyfy_yaku_renkoku"] = "三连刻",
  ["yyfy_yaku_isshoku_saidoujun"] = "一色三同顺",
  ["yyfy_yaku_ippin_tsukizuki"] = "一筒摸月",
  ["yyfy_yaku_kyuupin_sukui"] = "九筒捞鱼",

  ["yyfy_yk_kokushi"] = "国士无双",
  ["yyfy_yk_daisangen"] = "大三元",
  ["yyfy_yk_daisuushi"] = "大四喜",
  ["yyfy_yk_shousuushi"] = "小四喜",
  ["yyfy_yk_suuankou"] = "四暗刻",
  ["yyfy_yk_tenhou"] = "天和",
  ["yyfy_yk_chiihou"] = "地和",
  ["yyfy_yk_tsuuiisou"] = "字一色",
  ["yyfy_yk_kokushi_juusan"] = "国士无双十三面",
  ["yyfy_yk_suuankou_tanki"] = "四暗刻单骑",
  ["yyfy_yk_chuuren"] = "九莲宝灯",
  ["yyfy_yk_junsei_chuuren"] = "纯正九莲宝灯",
  -- 古役役满（RULES.oldYaku）
  ["yyfy_yk_daisharin"] = "大车轮",
  ["yyfy_yk_daichikurin"] = "大竹林",
  ["yyfy_yk_daisuurin"] = "大数邻",
  ["yyfy_yk_ishigamisan"] = "石上三年",
  ["yyfy_yk_daishichisei"] = "大七星",
  -- 人和（RULES.renhou）
  ["yyfy_yk_renhou"] = "人和",
}

-- 复用 LunarLtk 房间、客户端和请求处理。核心按桌游逐个 postLoad，
-- 这里仅提供页面，避免重复初始化基础引擎。
local base = Fk.boardgames.lunarltk
Fk:addBoardGame {
  name = "yyfy_mahjong",
  engine = setmetatable({ postLoad = function() end }, { __index = base.engine }),
  room_klass = base.room_klass,
  client_klass = base.client_klass,
  ui_settings = base.ui_settings,
  page = { url = "packages/hidden-clouds/qml/YyfyMahjongRoom.qml" },
}
yyfy_mahjong_mode.game_name = "yyfy_mahjong"
Fk:loadTranslationTable {
  ["yyfy_mj_table"] = "牌桌外观",
  ["@yyfy_mj_table_state"] = "牌桌",
  ["yyfy_mj_talent"] = "天才麻将少女",
  ["yyfy_mj_soul"] = "雀魂风格",
  ["yyfy_mj_felt"] = "线下牌桌",
}

return yyfy_mahjong_mode
