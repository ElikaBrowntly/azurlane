-- SPDX-License-Identifier: GPL-3.0-or-later
local skill = { name = "yyfy_mj_zhiheng" }
if fk.CreateSkill then skill = fk.CreateSkill(skill) end

function skill.canExchange(s, p)
  return s.exchange_user ~= p.id and not s.riichi[p.id] and #s.live > 0
end

-- 单次请求同时接受普通切牌和主动制衡。超时、托管空回复不发动技能。
function skill.askDiscard(s, p, params)
  local req = Request:new(p, "AskForUseActiveSkill")
  req.focus_text = params.skill_name
  req:setData(p, { "choose_cards_skill", "#yyfy_mj_exchange_or_discard", false, {
    num = 1, min_num = 1, skillName = params.skill_name, pattern = params.pattern or ".|.|.|hand",
  } })
  local reply = req:getResult(p)
  if type(reply) ~= "table" then return end
  local selected = type(reply.card) == "table" and reply.card.subcards
  local id = reply.exchangeId or (type(selected) == "table" and selected[1])
  if type(id) ~= "number" or not table.contains(p:getCardIds("h"), id) then return end
  return id, reply.exchangeId ~= nil
end

function skill.exchangeCard(room, s, p, chosen)
  if not skill.canExchange(s, p) then return end
  local ids = p:getCardIds("h")
  if chosen then return table.contains(ids, chosen) and chosen or nil end
  local pick = room:askToCards(p, {
    min_num = 1, max_num = 1, cancelable = true,
    skill_name = "yyfy_mj_zhiheng", prompt = "#yyfy_mj_zhiheng",
  })
  if pick and table.contains(ids, pick[1]) then return pick[1] end
end

-- 弃牌进入通常的振听记录，响应窗口只保留荣和。直接补取活牌，不递归触发摸牌技能。
function skill.exchange(state, p, room, chosen, api)
  local M, cardTypeOf = api.engine, api.tileType
  local id = skill.exchangeCard(room, state, p, chosen)
  if not id then return end
  state.exchange_user = p.id
  local result = M.SkillDiscard(room, state, p, id, skill.name, "#yyfy_mj_exchange")
  if result then return result end
  local nextId = table.remove(state.live, 1)
  room:moveCardTo(nextId, Card.PlayerHand, p, fk.ReasonJustMove, "yyfy_mj_zhiheng", nil, false, p)
  state.new_draw_id[p.id], state.last_drawn[p.id] = nextId, cardTypeOf(nextId)
  return "replaced"
end

return skill
