return {
  "neovim/nvim-lspconfig",
  opts = {
    servers = {
      marksman = require("config.marksman"),
      vtsls = {
        settings = {
          typescript = {
            tsserver = {
              maxTsServerMemory = 8192,
            },
          },
        },
      },
      basedpyright = {
        settings = {
          basedpyright = {
            analysis = {
              autoSearchPaths = true,
              typeCheckingMode = "standard",
              useLibraryCodeForTypes = true,
            },
          },
        },
      },
    },
    setup = {
      -- 在 extra 合并完成后修正新版 clangd 要求带值的参数，其余配置交给 LazyVim。
      clangd = function(_, opts)
        for i, arg in ipairs(opts.cmd or {}) do
          if arg == "--function-arg-placeholders" then
            opts.cmd[i] = "--function-arg-placeholders=true"
          elseif arg == "--fallback-style=llvm" then
            opts.cmd[i] = "--fallback-style=LLVM"
          end
        end
      end,
    },
  },
}
