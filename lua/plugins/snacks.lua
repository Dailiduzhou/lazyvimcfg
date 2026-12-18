return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  -- Diffview owns these mappings. Remove the competing LazyVim/Snacks
  -- picker mappings so their final owner does not depend on load order.
  keys = {
    { "<leader>gd", false },
    { "<leader>gD", false },
  },
  opts = {
    picker = {
      actions = {
        explorer_cd = function(picker, item)
          local path = item and item.file

          if path and vim.fn.isdirectory(path) == 1 then
            vim.api.nvim_set_current_dir(path)
            picker:set_cwd(path)
            picker:find()
          else
            vim.notify("请选择一个目录", vim.log.levels.WARN)
          end
        end,
      },

      sources = {
        explorer = {
          win = {
            list = {
              keys = {
                ["."] = "explorer_cd",
              },
            },
          },
        },
      },
    },
  },
}
