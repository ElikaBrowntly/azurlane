-- SPDX-License-Identifier: GPL-3.0-or-later
local skill = { name = "yyfy_mj_rinshan" }
if fk.CreateSkill then skill = fk.CreateSkill(skill) end

-- 首轮每人连续发四张。在活牌山中交换位置，保留实体牌和王牌山。
function skill.prepareDeal(s, p, room, tileType, i, reserved)
  local wall = s.live
  local byType, choices = {}, {}
  for j, id in ipairs(wall) do
    if not reserved[j] then
      local t = tileType(id)
      byType[t] = byType[t] or {}
      table.insert(byType[t], j)
      if #byType[t] == 3 then table.insert(choices, t) end
    end
  end
  local positions = byType[room:tableRandomPick(choices)]
  for k = 1, 3 do
    local target = (i - 1) * 4 + k
    local src = positions[k]
    wall[target], wall[src] = wall[src], wall[target]
    for l = k + 1, 3 do
      if positions[l] == target then positions[l] = src end
    end
    reserved[target] = true
  end
end

-- 只改变整手牌的门清资格，不把明杠算成暗刻或暗杠。
function skill.preservesMenzen(s, p, meld)
  return meld.type == "kan_open" or meld.type == "kan_added"
end

-- 自摸开杠取本巡摸牌前的十三张；大明杠取响应弃牌时的手牌。
function skill.beforeKan(s, p, open, tileType, waits)
  local tiles = {}
  for _, id in ipairs(p:getCardIds("h")) do
    if open or id ~= s.new_draw_id[p.id] then table.insert(tiles, tileType(id)) end
  end
  s.rinshanEligible = next(waits(tiles, s.melds[p.id])) ~= nil and p.id or nil
end

function skill.bestDraw(s, p, tileType, waits, evaluate)
  if s.rinshanEligible ~= p.id then return end
  s.rinshanEligible = nil
  local id, base = s.new_draw_id[p.id], {}
  if not id then return end
  for _, cid in ipairs(p:getCardIds("h")) do
    if cid ~= id then table.insert(base, tileType(cid)) end
  end
  local options = waits(base, s.melds[p.id])
  local best, top, han
  for t = 0, 33 do
    if options[t] then
      local tiles = table.simpleClone(base)
      table.insert(tiles, t)
      local info = { tsumo = true, rinshan = true, winTile = t, evalTiles = tiles }
      if t ~= tileType(id) then info.virtualId = id end
      local points, h = evaluate(info)
      if points and (not best or points > top or points == top and h > han) then
        best, top, han = info, points, h
      end
    end
  end
  return best
end

function skill.onRinshan(state, turn, room, api)
  if state.rinshanEligible ~= turn.id then return end
  local M, cardTypeOf = api.engine, api.tileType
  -- 延迟翻杠宝时先判断杠后是否仍听，实际比较须包含新指示牌。
  if state.pending_kan_dora then
    local rest = {}
    for _, id in ipairs(turn:getCardIds("h")) do
      if id ~= state.new_draw_id[turn.id] then table.insert(rest, cardTypeOf(id)) end
    end
    if next(M.GetWaits(rest, state.melds[turn.id])) then
      state.pending_kan_dora = false
      M.RevealKanDora(room, state)
      api.publish(room, state, turn)
    end
  end
  local best = M.BestRinshan(state, turn)
  if best and (turn.id < 0 or room:askToSkillInvoke(turn, {
    skill_name = "yyfy_mj_rinshan", prompt = "#yyfy_mj_rinshan:::" .. api.names[best.winTile],
  })) then
    if not M.SettleWin(room, state, turn, best) then return "ended" end
    return "win"
  end
end

return skill
