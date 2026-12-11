-- [nfnl] fnl/plugins/highlighting.fnl
local _local_1_ = require("lib/nvim")
local v_2fautocmd = _local_1_["v/autocmd"]
local v_2fcontains_3f = _local_1_["v/contains?"]
local v_2flater = _local_1_["v/later"]
local function detect_jinja(name)
  local function _2_(buf)
    local base = name:match("^(.*[^/])%.jinja$")
    local ft
    if base then
      ft = vim.filetype.match({filename = base})
    else
      ft = nil
    end
    local lang
    if ft then
      lang = vim.treesitter.language.get_lang(ft)
    else
      lang = nil
    end
    vim.b[buf]["jinja_base_parser"] = nil
    local _5_
    if (lang ~= "jinja") then
      _5_ = lang
    else
      _5_ = nil
    end
    vim.b[buf]["jinja_base_lang"] = _5_
    return nil
  end
  return "jinja", _2_
end
vim.filetype.add({extension = {kbd = "kanata"}, pattern = {[".*%.jinja"] = {detect_jinja, {priority = 1}}}})
local function _7_()
  local p = require("nvim-treesitter.parsers")
  p.kanata = {install_info = {branch = "master", url = "https://github.com/postsolar/tree-sitter-kanata"}}
  p.comment = {install_info = {branch = "main", url = "https://github.com/OXY2DEV/tree-sitter-comment", queries = "queries/"}}
  p.asciidoc = {install_info = {branch = "master", url = "https://github.com/bovinemagnet/tree-sitter-asciidoc", queries = "tree-sitter-asciidoc/queries/", location = "tree-sitter-asciidoc", requires = {"asciidoc_inline"}}}
  p.asciidoc_inline = {install_info = {branch = "master", url = "https://github.com/bovinemagnet/tree-sitter-asciidoc", queries = "tree-sitter-asciidoc_inline/queries/", location = "tree-sitter-asciidoc_inline"}}
  return nil
end
v_2fautocmd("User", {pattern = "TSUpdate", callback = _7_})
vim.treesitter.language.register("kanata", "kanata")
local function blend_channel(bg, place, tint)
  return (place * math.floor((((math.floor((bg / place)) % 256) + tint) / 2)))
end
local function set_jinja_background()
  local _let_8_ = vim.api.nvim_get_hl(0, {name = "Normal", link = false})
  local bg = _let_8_.bg
  local function _9_()
    if bg then
      return {bg = (blend_channel(bg, 65536, 12) + blend_channel(bg, 256, 24) + blend_channel(bg, 1, 58))}
    else
      return {}
    end
  end
  return vim.api.nvim_set_hl(0, "@jinja.region", _9_())
end
local function jinja_tag_range(matches, _pattern, _source, _10_, metadata)
  local _ = _10_[1]
  local body = _10_[2]
  local open = _10_[3]
  local close = _10_[4]
  local start_row, start_col = matches[open][1]:range()
  local body_row, body_col, body_end_row, body_end_col = matches[body][1]:range()
  local _row, _col, end_row, end_col = matches[close][1]:range()
  metadata[open] = {range = {start_row, start_col, body_row, body_col}}
  metadata[close] = {range = {body_end_row, body_end_col, end_row, end_col}}
  return nil
end
local function prepare_jinja_base(buf)
  local vars = vim.b[buf]
  local base = vars.jinja_base_lang
  if (base and (base ~= vars.jinja_base_parser) and vim.treesitter.language.add(base)) then
    vars["jinja_base_parser"] = base
    local parser = vim.treesitter.get_parser(buf, "jinja", {error = false})
    if parser then
      return parser:invalidate(true)
    else
      return nil
    end
  else
    return nil
  end
end
local function start_treesitter(buf, lang)
  if vim.api.nvim_buf_is_valid(buf) then
    if (lang == "jinja") then
      prepare_jinja_base(buf)
    else
    end
    local ok, err = pcall(vim.treesitter.start, buf, lang)
    if not ok then
      return vim.notify(("Failed to start Tree-sitter for " .. lang .. ":\n" .. tostring(err)), vim.log.levels.ERROR)
    else
      return nil
    end
  else
    return nil
  end
end
local function install_and_start(ts, buf, lang, missing)
  local function _16_(err, installed)
    if err then
      vim.notify(("Failed to install Tree-sitter parsers for " .. table.concat(missing, ", ") .. ".\n" .. tostring(err)), vim.log.levels.ERROR)
    else
    end
    local function _18_()
      if (vim.api.nvim_buf_is_loaded(buf) and (lang == vim.treesitter.language.get_lang(vim.bo[buf].filetype)) and (installed or vim.treesitter.language.add(lang))) then
        return start_treesitter(buf, lang)
      else
        return nil
      end
    end
    return v_2flater(_18_)
  end
  return ts.install(missing):await(_16_)
end
local function setup()
  local ts = require("nvim-treesitter")
  local available = ts.get_available()
  set_jinja_background()
  v_2fautocmd("ColorScheme", {callback = set_jinja_background})
  vim.treesitter.query.add_directive("jinja-tag-range!", jinja_tag_range)
  local function _20_(_match, _pattern, source, _predicate, metadata)
    if (type(source) == "number") then
      metadata["injection.language"] = vim.b[source].jinja_base_parser
      return nil
    else
      return nil
    end
  end
  vim.treesitter.query.add_directive("jinja-base-language!", _20_)
  local function _22_(ev)
    local lang = vim.treesitter.language.get_lang(ev.match)
    if v_2fcontains_3f(available, lang) then
      local missing = {}
      if not v_2fcontains_3f(ts.get_installed("parsers"), lang) then
        table.insert(missing, lang)
      else
      end
      if (lang == "jinja") then
        local base = vim.b[ev.buf].jinja_base_lang
        if (base and v_2fcontains_3f(available, base) and not vim.treesitter.language.add(base)) then
          table.insert(missing, base)
        else
        end
      else
      end
      if next(missing) then
        return install_and_start(ts, ev.buf, lang, missing)
      else
        return start_treesitter(ev.buf, lang)
      end
    else
      return nil
    end
  end
  return v_2fautocmd("FileType", {callback = _22_})
end
return {{"nvim-treesitter/nvim-treesitter", branch = "main", build = ":TSUpdate", config = setup, lazy = false}, {dir = "~/src/my/tools/nvim/cmts.nvim", name = "cmts.nvim"}, {"m-demare/hlargs.nvim", event = "VeryLazy", opts = {}}}
