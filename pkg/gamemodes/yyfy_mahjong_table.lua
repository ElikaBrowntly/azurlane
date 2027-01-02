-- SPDX-License-Identifier: GPL-3.0-or-later
-- 只投影公开信息。不要把 state、实体牌 ID 或待牌表交给客户端。
local T = {}

local function face(id)
  return Fk:getCardById(id).name
end

function T.publish(room, s, active, wind, showDora, dora, names)
  local data = {
    felt = room.getSettings and room:getSettings("yyfy_mj_table") == "yyfy_mj_felt" or false,
    round = s.round, count = s.player_count, sticks = (s.kyotaku or 0) // 1000,
    honba = s.renchan_count or 0, left = #s.live, active = active.id,
    phase = s.duel_phase == "B" and "B" or "", seats = {}, indicators = {}, dora = {},
  }
  if data.felt and s.wall then
    data.wall = { capacity = s.wall.capacity, rear = s.wall.rear, removed = s.wall.removed }
  end
  if showDora then
    for t in pairs(dora) do data.dora[names[t]] = true end
    for i = 1, s.dora_count or 0 do
      if s.indicator[i] then table.insert(data.indicators, face(s.indicator[i])) end
    end
  end
  local taken = {}
  local order = {}
  for i, p in ipairs(s.players) do order[p.id] = i end
  for i, p in ipairs(s.players) do
    local seat = {
      id = p.id, name = p._splayer:getScreenName(), score = s.points[p.id],
      general = p.general, skill = s.talents and Fk:translate(s.talents[p.id]) or "",
      wind = wind(s, p) - 27, north = s.kita_count[p.id] or 0,
      hand = #p:getCardIds("h"), ready = s.riichi[p.id] == true,
      river = {}, groups = {},
    }
    for _, m in ipairs(s.melds[p.id]) do
      local group = { kind = m.type, tiles = {}, called = -1 }
      if m.from then taken[m.cards[1]] = true end
      for j, id in ipairs(m.cards or {}) do
        group.tiles[j] = m.type == "kan_closed" and (j == 1 or j == 4) and "back" or face(id)
      end
      -- 吃牌横放在左；碰杠按上家、对家、下家横放。加杠第四张叠在原牌上。
      if order[m.from] then
        local distance = (i - order[m.from]) % #s.players
        local last = m.type == "kan_open" and 3 or 2
        group.called = 0
        if m.type ~= "chi" then
          if #s.players == 2 or (#s.players == 4 and distance == 2) then
            group.called = 1
          elseif distance > 1 then
            group.called = last
          end
        end
        local called = table.remove(group.tiles, 1)
        table.insert(group.tiles, group.called + 1, called)
      end
      table.insert(seat.groups, group)
    end
    table.insert(data.seats, seat)
  end
  for _, seat in ipairs(data.seats) do
    local sideways = false
    for _, id in ipairs(s.discard_ids[seat.id]) do
      sideways = sideways or (s.table_riichi or {})[seat.id] == id
      if not taken[id] then
        table.insert(seat.river, {
          face = face(id), sideways = sideways,
          last = s.duel_phase == "B" and id == s.duel_last_reveal
            or (s.duel_phase ~= "B" and s.lastDiscard ~= nil and s.lastDiscard.id == id),
          skill = (s.skill_discards or {})[id] == true,
        })
        sideways = false
      end
    end
  end
  -- 以 JSON 保留嵌套副露、牌河的顺序，兼容浅转换的客户端。
  room:setBanner("@yyfy_mj_table_state", json and json.encode(data) or data)
end

return T
