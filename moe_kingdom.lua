-- SPDX-License-Identifier: GPL-3.0-or-later
-- “萌”势力兼容层。
--
-- 本拓展有一部分武将（白鹰/皇家/重樱/投稿2）的势力为“萌”。
-- 这个势力原本由萌包 moepack 注册（翻译与神/魔势力映射），
-- 服务器上如果没有萌包，就会出现势力缺失相关的报错。
--
-- 因此这里在拓展加载时做一次探测：
--   * 本机会加载 moepack  -> 我们的武将直接使用 "moe"，可以和萌包的武将同盟/搭配；
--   * 否则                -> 使用本拓展自带的 "yyfy_moe"，由 hidden-clouds 自己注册。
--
-- 注意包是按目录名字节序加载的（hegemony < hidden-clouds < moepack），
-- 所以不能只看 Fk.packages["moepack"]，要看服务器磁盘上是否真的会加载它。

local M = {}

--- 判断本机（服务器/客户端）是否会加载 moepack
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

  -- 本地禁用列表里是否停用了 moepack
  local ok2, disabled = pcall(function()
    return json.decode(fk.GetDisabledPacks())
  end)
  if ok2 and type(disabled) == "table" then
    for _, name in ipairs(disabled) do
      if name == "moepack" then
        return false
      end
    end
  end

  return true
end

M.has_moepack = moepackWillBeLoaded()
M.name = M.has_moepack and "moe" or "yyfy_moe"

return M
