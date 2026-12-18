return {
  {
    "mfussenegger/nvim-dap",
    -- 用 opts 扩展已有配置，保留 LazyVim 的 Mason、断点图标和 launch.json 支持。
    opts = function()
      if vim.fn.executable("gdb") == 0 then
        return
      end
      local dap = require("dap")
      dap.adapters.gdb = {
        type = "executable",
        command = "gdb",
        args = { "-i", "dap" },
      }
      for _, lang in ipairs({ "c", "cpp", "rust" }) do
        dap.configurations[lang] = dap.configurations[lang] or {}
        table.insert(dap.configurations[lang], {
          name = "Run executable (GDB)",
          type = "gdb",
          request = "launch",
          program = function()
            return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
          end,
          cwd = "${workspaceFolder}",
          stopAtBeginningOfMainSubprogram = false,
        })
      end
    end,
  },
  {
    "mason-org/mason.nvim",
    -- nvim-dap-python 使用 Mason 提供的 debugpy-adapter。
    opts = { ensure_installed = { "debugpy" } },
  },
}
