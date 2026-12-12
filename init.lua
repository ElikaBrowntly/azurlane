local contribution = require "packages.hidden-clouds.pkg.contribution"
local contribution2 = require "packages.hidden-clouds.pkg.contribution2"
local lan = require "packages.hidden-clouds.pkg.lanwanle"
local fate = require "packages.hidden-clouds.pkg.fate"
local RoyalNavy = require "packages.hidden-clouds.pkg.RoyalNavy"
local SakuraEmpire = require "packages.hidden-clouds.pkg.SakuraEmpire"
local EagleUnion = require "packages.hidden-clouds.pkg.EagleUnion"
local yyfy_token = require "packages.hidden-clouds.pkg.yyfy_token"
local yugioh = require "packages.hidden-clouds.pkg.yugioh"
local skin = require "packages.hidden-clouds.pkg.hidden-clouds_skin"
local modes = require "packages.hidden-clouds.pkg.gamemodes"
-- 麻将占位牌包：必须作为本拓展的包一起返回，才能被登记到 Fk.pkg2ext。
-- 否则客户端的打包检查会把它当成“服务器未提供的卡牌扩展”而报错。
local mahjong_tiles = require "packages.hidden-clouds.pkg.gamemodes.yyfy_mahjong_tiles"

-- 自定义势力的注册：命运（fate）小包与“萌”势力一样，让神/魔将也能选到这些势力。
local fateKingdoms = {
  "yyfy_moon", "yyfy_Saber", "yyfy_Archer", "yyfy_Lancer", "yyfy_Rider",
  "yyfy_Caster", "yyfy_Assassin", "yyfy_Berserker", "yyfy_Foreigner", "yyfy_MoonCancer",
}

-- “萌”势力：服务器上有 moepack 时沿用它的 "moe"，否则使用本拓展自带的 "yyfy_moe"。
-- 两种情况都把势力注册进神/魔势力表，保证神将、魔将可以选到“萌”。
local moeKingdom = require "packages.hidden-clouds.moe_kingdom"
local moeKingdoms = { "yyfy_moe" }
if moeKingdom.name == "moe" then
  table.insert(moeKingdoms, 1, "moe")
end

Fk:loadTranslationTable {
  ["moe"] = "萌",
  ["yyfy_moe"] = "萌",
}

for _, godLike in ipairs({ "god", "evil" }) do
  Fk:appendKingdomMap(godLike, fateKingdoms)
  Fk:appendKingdomMap(godLike, moeKingdoms)
end

return {
  mahjong_tiles,
  contribution,
  contribution2,
  lan,
  fate,
  yugioh,
  RoyalNavy,
  SakuraEmpire,
  EagleUnion,
  yyfy_token,
  skin,
  modes
}
