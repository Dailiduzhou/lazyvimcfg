-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")
-- 0.13 起 autoread 原生监听文件变化。旧版本仅在停顿时检查当前文件，
-- FocusGained / TermLeave / TermClose 由 LazyVim 统一处理。
if vim.fn.has("nvim-0.13") == 0 then
  vim.api.nvim_create_autocmd("CursorHold", {
    group = vim.api.nvim_create_augroup("check_current_file", { clear = true }),
    callback = function(ev)
      local buf = ev.buf
      local now = vim.uv.now()
      if vim.bo[buf].buftype ~= "" or vim.api.nvim_buf_get_name(buf) == "" then
        return
      end
      if vim.b[buf].last_checktime and now - vim.b[buf].last_checktime < 1000 then
        return
      end
      vim.b[buf].last_checktime = now
      vim.cmd.checktime(tostring(buf))
    end,
  })
end

-- 阻止 LSP 附加到 diffview/fugitive 等非真实文件缓冲区，
-- 否则 gopls 会因 DocumentURI scheme 不是 file 而报 -32700。
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("lazyvim_lsp_detach_virtual_buffers", { clear = true }),
  callback = function(args)
    local bufname = vim.api.nvim_buf_get_name(args.buf)
    if bufname:find("^diffview://") or bufname:find("^fugitive://") then
      vim.schedule(function()
        pcall(vim.lsp.buf_detach_client, args.buf, args.data.client_id)
      end)
    end
  end,
})
