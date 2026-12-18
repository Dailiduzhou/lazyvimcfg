return {
  "Mythos-404/xmake.nvim",
  version = "^3",
  cmd = "Xmake",
  event = { "BufReadPre xmake.lua", "BufNewFile xmake.lua" },
  init = function()
    -- 插件启动后会在首次 LspAttach 同步探测目标，不能在普通项目中提前加载。
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("load_xmake_project", { clear = true }),
      pattern = { "c", "cpp", "objc", "objcpp", "cuda" },
      callback = function(ev)
        if package.loaded.xmake or vim.bo[ev.buf].buftype ~= "" then
          return
        end
        local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(ev.buf))
        local marker = vim.fs.find({ "xmake.lua", ".git" }, { path = dir, upward = true })[1]
        if marker and vim.fs.basename(marker) == "xmake.lua" then
          require("lazy").load({ plugins = { "xmake.nvim" } })
        end
      end,
    })
  end,
  opts = {},
}
