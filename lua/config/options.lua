-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- 由 LazyVim Python extra 统一选择、安装并启用类型检查器，保留 Ruff。
vim.g.lazyvim_python_lsp = "basedpyright"

-- 保留 LazyVim 对本地 / SSH 的默认选择。仅在 Wayland 工具齐全时覆盖 provider。
if
  vim.fn.has("linux") == 1
  and (vim.env.WAYLAND_DISPLAY or "") ~= ""
  and vim.fn.executable("wl-copy") == 1
  and vim.fn.executable("wl-paste") == 1
then
  vim.g.clipboard = {
    name = "wl-clipboard",
    copy = {
      ["+"] = "wl-copy",
      ["*"] = "wl-copy",
    },
    paste = {
      ["+"] = "wl-paste --no-newline",
      ["*"] = "wl-paste --no-newline",
    },
    cache_enabled = 0,
  }
end

-- macOS：通过 SSH / tmux 使用时，默认 provider 是 pbcopy，只会写进远端 Mac 自己的
-- 剪贴板，本地（发起 ssh 的一端）拿不到。改为用 nvim 内置的 OSC52 provider 复制，
-- 由 tmux（需 set-clipboard on）→ tssh 一路带到本地系统剪贴板；
-- 粘贴仍用 pbpaste（tssh 不回应 OSC52 查询，等待查询会卡住 1s+）。
if vim.fn.has("mac") == 1 and (vim.env.TMUX ~= nil or vim.env.SSH_TTY ~= nil) then
  vim.opt.clipboard = "unnamedplus"
  local osc52 = require("vim.ui.clipboard.osc52")
  vim.g.clipboard = {
    name = "OSC52",
    copy = {
      ["+"] = osc52.copy("+"),
      ["*"] = osc52.copy("*"),
    },
    paste = {
      ["+"] = "pbpaste",
      ["*"] = "pbpaste",
    },
    cache_enabled = 0,
  }
end

-- 默认 shell：Windows 下用 PowerShell 7 (pwsh)
-- LazyVim 自带这个 helper，它会设置 vim.o.shell，并把 shellcmdflag/shellredir/
-- shellpipe/shellquote 一并配好（UTF-8 输入输出、$PSStyle.OutputRendering=plaintext
-- 去掉 ANSI 色码、exit $LastExitCode 保留退出码），所以 :! 和 system() 也能正确走 pwsh。
if vim.fn.has("win32") == 1 then
  LazyVim.terminal.setup("pwsh")
end

vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.omni_sql_no_default_maps = 1
