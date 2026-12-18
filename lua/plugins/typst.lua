return {
  "chomosuke/typst-preview.nvim",
  ft = "typst", -- 仅在打开 .typ 文件时加载
  dependencies = {
    "nvim-tree/nvim-web-devicons", -- 可选：状态栏/菜单图标
  },
  -- 插件默认按平台打开浏览器，tinymist 自动分配空闲端口。
  opts = { port = 0 },
  keys = {
    { "<leader>pt", "<cmd>TypstPreviewToggle<cr>", desc = "Toggle Typst Preview" },
    { "<leader>pf", "<cmd>TypstPreview<cr>", desc = "Start Typst Preview" },
  },
}
