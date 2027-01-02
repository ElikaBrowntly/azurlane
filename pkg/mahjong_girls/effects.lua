-- SPDX-License-Identifier: GPL-3.0-or-later
-- 每个技能文件返回带麻将钩子的技能骨架。此处仅维护选将和分发。
local E = { generals = {}, skills = {} }
local hooks = {}
local function register(general, skill)
  assert(general:match("^yyfy_mj__"), "麻将武将请使用 yyfy_mj__ 前缀")
  table.insert(E.generals, general)
  E.skills[general] = skill.name
  hooks[skill.name] = skill
end

register("yyfy_mj__sunquan", require "packages.hidden-clouds.pkg.mahjong_girls.skills.yyfy_mj_zhiheng")
register("yyfy_mj__MiyanagaSaki", require "packages.hidden-clouds.pkg.mahjong_girls.skills.yyfy_mj_rinshan")

function E.call(s, p, event, ...)
  local skill = s.talents and hooks[s.talents[p.id]]
  if skill and skill[event] then return skill[event](s, p, ...) end
end

function E.enabled(room)
  return #room.players == 4 and room:getSettings("yyfy_mj_talent") == true
end

function E.bind(room, state)
  -- 二人经典加入占位人机后也有四个座位，必须看实际开房人数。
  if state.player_count ~= 4 or not E.enabled(room) then return end
  state.talents = {}
  for _, p in ipairs(state.players) do
    state.talents[p.id] = E.skills[p.general]
  end
end

function E.prepareDeal(room, s, tileType)
  local reserved = {}
  for i, p in ipairs(s.players) do
    E.call(s, p, "prepareDeal", room, tileType, i, reserved)
  end
end

function E.beforeKan(s, p, ...)
  return E.call(s, p, "beforeKan", ...)
end

return E
