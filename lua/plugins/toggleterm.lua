-- 每个方向复用一个终端，普通模式下才使用 <leader> 前缀。
local function toggle(direction)
  local terminal
  return function()
    terminal = terminal or require("toggleterm.terminal").Terminal:new({ direction = direction })
    terminal:toggle()
  end
end

return {
  "akinsho/toggleterm.nvim",
  cmd = {
    "ToggleTerm",
    "ToggleTermToggleAll",
    "ToggleTermSetName",
    "ToggleTermSendCurrentLine",
    "ToggleTermSendVisualLines",
    "ToggleTermSendVisualSelection",
    "TermExec",
    "TermNew",
    "TermSelect",
  },
  keys = {
    { "<leader>tf", toggle("float"), desc = "Toggle floating terminal" },
    { "<leader>th", toggle("horizontal"), desc = "Toggle horizontal terminal" },
    { "<leader>tv", toggle("vertical"), desc = "Toggle vertical terminal" },
  },
  opts = {
    float_opts = { border = "rounded" },
    start_in_insert = true,
    -- 只给 ToggleTerm 创建的 buffer 设置按键，不拦截普通终端的空格、ESC 或 q。
    on_create = function(term)
      local function hide()
        term:close()
      end
      vim.keymap.set("n", "q", hide, { buffer = term.bufnr, desc = "Hide terminal" })
      vim.keymap.set("t", "<F12>", hide, { buffer = term.bufnr, desc = "Hide terminal" })
    end,
  },
}
