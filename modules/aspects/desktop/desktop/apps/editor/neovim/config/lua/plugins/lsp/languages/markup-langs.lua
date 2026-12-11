-- [nfnl] fnl/plugins/lsp/languages/markup-langs.fnl
local _3_
do
  local _1_ = require("lib.plugins")
  local _2_ = require("lib.keys")
  local spec_24_auto = {}
  for __25_auto, attrs_26_auto in ipairs({_1_.lazy(false), {build = "cargo build --release"}}) do
    for key_27_auto, value_28_auto in pairs(attrs_26_auto) do
      spec_24_auto[key_27_auto] = value_28_auto
    end
  end
  spec_24_auto[1] = "joaovl5/follow-md-links.nvim"
  _3_ = spec_24_auto
end
local _6_
do
  local _4_ = require("lib.plugins")
  local _5_ = require("lib.keys")
  local spec_24_auto = {}
  for __25_auto, attrs_26_auto in ipairs({_4_.lazy(false), _4_.opts({preview = {icon_provider = "mini"}})}) do
    for key_27_auto, value_28_auto in pairs(attrs_26_auto) do
      spec_24_auto[key_27_auto] = value_28_auto
    end
  end
  spec_24_auto[1] = "OXY2DEV/helpview.nvim"
  _6_ = spec_24_auto
end
local function _9_(...)
  local _7_ = require("lib.plugins")
  local _8_ = require("lib.keys")
  local spec_24_auto = {}
  local function _10_()
    local pr = require("markview.presets")
    return {experimental = {fancy_comments = true}, markdown = {headings = pr.headings.simple, horizontal_rules = pr.horizontal_rules.dashed, tables = pr.tables.rounded, block_quotes = pr.block_quotes.obsidian, list_items = {shift_width = 1}}}
  end
  for __25_auto, attrs_26_auto in ipairs({_7_.lazy(false), _7_.opts(_10_)}) do
    for key_27_auto, value_28_auto in pairs(attrs_26_auto) do
      spec_24_auto[key_27_auto] = value_28_auto
    end
  end
  spec_24_auto[1] = "OXY2DEV/markview.nvim"
  return spec_24_auto
end
return {_3_, _6_, _9_(...)}
