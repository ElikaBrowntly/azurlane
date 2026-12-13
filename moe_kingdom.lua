-- SPDX-License-Identifier: GPL-3.0-or-later
-- “萌”势力兼容层。
--
-- 本拓展有一部分武将（白鹰/皇家/重樱/投稿2）的势力为“萌”。
-- 这个势力原本由萌包 moepack 注册（翻译、势力图、神/魔势力映射），
-- 服务器上如果没有启用萌包，就会出现势力缺失相关的报错。
--
-- 拓展加载时做一次探测：
--   * 确认 moepack 会被加载 -> 我们的武将直接使用 "moe"，可以和萌包的武将同盟/搭配；
--   * 否则（没有该目录、被禁用、或者读不到禁用列表）-> 使用本拓展自带的 "yyfy_moe"，
--     翻译和势力图都在本包里，不依赖任何其它拓展。
--
-- 注意包是按目录名字节序加载的（hegemony < hidden-clouds < moepack），
-- 所以不能只看 Fk.packages["moepack"]，要看服务器磁盘和禁用列表。

local M = {}

--- 读取本机（服务器/客户端）被禁用的扩展目录名
---@return string[]? @ 读不到返回 nil
local function getDisabledPacks()
  local ok, raw = pcall(function()
    return fk.GetDisabledPacks()
  end)
  if not ok or type(raw) ~= "string" then return nil end

  local ok2, list = pcall(function()
    return json.decode(raw)
  end)
  if not ok2 or type(list) ~= "table" then return nil end
  return list
end

--- 判断本机是否真的会加载 moepack
---@return boolean
local function moepackWillBeLoaded()
  -- 已经加载过（以防将来加载顺序变化）
  if Fk.packages and Fk.packages["moepack"] then
    return true
  end

  -- 目录里是否存在 moepack
  local ok, exists = pcall(function()
    return FileIO.exists("packages/moepack/init.lua")
  end)
  if not ok or not exists then
    return false
  end

  -- 是否被本机禁用
  local disabled = getDisabledPacks()
  if disabled == nil then
    -- 读不到禁用列表 = 无法确认萌包会真的加载，这时使用本拓展自带的势力，
    -- 保证萌势力的翻译、势力图一定存在，不会出现“势力不存在”。
    return false
  end
  for _, name in ipairs(disabled) do
    if name == "moepack" then
      return false
    end
  end

  return true
end

M.has_moepack = moepackWillBeLoaded()
M.name = M.has_moepack and "moe" or "yyfy_moe"

pcall(function()
  fk.qInfo("[hidden-clouds] moe kingdom = " .. M.name ..
    (M.has_moepack and " (moepack enabled)" or " (fallback to yyfy_moe)"))
end)

return M
