return {
  "akinsho/bufferline.nvim",
  opts = function()
    -- 合并同一批诊断等事件的刷新请求，保留 LazyVim 原有的 setup 和会话恢复逻辑。
    local ui = require("bufferline.ui")
    local pending = false

    local function redraw()
      -- 重绘返回前不能解锁，否则渲染期间的 refresh 又会排入下一次重绘。
      local ok, err = pcall(vim.cmd.redrawtabline)
      pending = false
      if not ok then
        error(err, 0)
      end
    end

    function ui.refresh()
      if pending then
        return
      end
      pending = true
      vim.schedule(redraw)
    end
  end,
}
