return {
  {
    "fahmiauliarahman/goctl.nvim",
    ft = "goctl",
    init = function()
      vim.filetype.add({ extension = { api = "goctl" } })
    end,
    opts = {
      format_on_save = true,
      -- 只使用 goctl 的格式化结果；插件的逐行正则会误改字符串和注释。
      remove_struct_keyword = false,
      enable_keymaps = true,
      enable_snippets = false, -- 不加载 LuaSnip，下面由 blink 读取插件自带的 JSON。
    },
  },
  {
    "saghen/blink.cmp",
    optional = true,
    opts = function(_, opts)
      opts.sources.providers = vim.tbl_deep_extend("keep", opts.sources.providers or {}, { snippets = { opts = {} } })
      local snippets = opts.sources.providers.snippets.opts
      snippets.search_paths = snippets.search_paths or { vim.fn.stdpath("config") .. "/snippets" }
      table.insert(snippets.search_paths, LazyVim.get_plugin_path("goctl.nvim", "snippets"))
    end,
  },
}
