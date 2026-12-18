-- 不能让 Marksman 以整个 monorepo 为根：同名 README 会产生大量歧义链接诊断。
local workspaces = { ".git", "pnpm-workspace.yaml", "lerna.json", "turbo.json", "nx.json" }
local markers = vim.list_extend(vim.deepcopy(workspaces), {
  "package.json",
  "pyproject.toml",
  "Cargo.toml",
  "go.mod",
  "composer.json",
  "Gemfile",
  ".marksman.toml",
})
-- Linux 上用支持 --ro-overlay 的 bubblewrap；其他平台保留单文件模式。
local has_overlay = vim.fn.executable("bwrap") == 1

local function is_workspace(marker)
  local name = vim.fs.basename(marker)
  if name ~= "package.json" then
    return vim.tbl_contains(workspaces, name)
  end
  local ok, data = pcall(function()
    return vim.json.decode(table.concat(vim.fn.readfile(marker), "\n"))
  end)
  return ok and type(data) == "table" and data.workspaces ~= nil
end

local function root_dir(bufnr, on_dir)
  local file = vim.api.nvim_buf_get_name(bufnr)
  if file == "" or vim.bo[bufnr].buftype ~= "" or file:find("^%a[%w+.-]*://") then
    return
  end

  local dir = vim.fs.dirname(file)
  -- 所有标记同优先级，按距离查找，不能跨过 .git 去取上级 package.json。
  local marker = vim.fs.find(markers, { path = dir, upward = true })[1]
  if not marker then
    return on_dir() -- 散落的笔记不扫描整个家目录或 /tmp
  end
  local root = vim.fs.dirname(marker)
  if is_workspace(marker) then
    if dir == root then
      return
    end
    root = dir -- 非包文档按所在目录分组，不把整个 docs 合为一个工作区
  end

  if not has_overlay then
    -- 没有只读覆盖层时，仅使用已配置且不含 node_modules 的根，否则退回单文件。
    if not vim.uv.fs_stat(root .. "/.marksman.toml") or vim.uv.fs_stat(root .. "/node_modules") then
      return on_dir()
    end
  end
  on_dir(root)
end

local function start(dispatchers, config)
  local root = config.root_dir
  if not root or not has_overlay then
    return vim.lsp.rpc.start({ "marksman", "server" }, dispatchers, { cwd = root })
  end

  -- Marksman 要求根有 .marksman.toml，且不读上级 .gitignore，会递归跟随 pnpm 循环链接。
  -- 仅在该进程的只读视图里补齐标记和忽略规则，不改项目或 .git/info/exclude。
  local layer = vim.fn.tempname()
  vim.fn.mkdir(layer)
  if not vim.uv.fs_stat(root .. "/.marksman.toml") then
    vim.fn.writefile({}, layer .. "/.marksman.toml")
  end
  local ignore = root .. "/.ignore"
  local lines = vim.fn.filereadable(ignore) == 1 and vim.fn.readfile(ignore) or {}
  -- 非包目录只索引同级文档；打开 docs/ 下的文件也不会把整个子树加载进来。
  if not vim.fs.find(markers, { path = root, upward = true, stop = vim.fs.dirname(root) })[1] then
    table.insert(lines, 1, "*/*")
  end
  table.insert(lines, 1, "node_modules/")
  vim.fn.writefile(lines, layer .. "/.ignore")

  -- stylua: ignore
  local cmd = {
    "bwrap", "--die-with-parent", "--ro-bind", "/", "/", "--dev", "/dev",
    "--overlay-src", root, "--overlay-src", layer, "--ro-overlay", root,
    "--", "marksman", "server",
  }
  return vim.lsp.rpc.start(cmd, dispatchers, { cwd = root })
end

local function publish(err, params, ctx)
  -- Marksman 在 didOpen 时会重发诊断。不要为未打开的文档创建 buffer。
  local file = params and vim.uri_to_fname(params.uri)
  if not file or vim.fn.bufloaded(file) == 0 then
    return
  end
  local dir = vim.fs.dirname(file)
  params.diagnostics = vim.tbl_filter(function(diagnostic)
    -- 指向工作区外或未索引子目录的相对链接：只排除确实存在的文件，保留断链和锚点错误。
    local target = diagnostic.message:match("^Link to non%-existent document '([^/]+/.*)'$")
    if target and vim.fn.filereadable(dir .. "/" .. vim.uri_decode(target)) == 1 then
      return false
    end
    -- 歧义链接可能附带数百个位置；限制每次刷新时 bufferline 需要复制的数据量。
    local related = diagnostic.relatedInformation
    if related and #related > 20 then
      diagnostic.relatedInformation = vim.list_slice(related, 1, 20)
    end
    return true
  end, params.diagnostics)
  return vim.lsp.diagnostic.on_publish_diagnostics(err, params, ctx)
end

return {
  root_markers = {}, -- on_dir() 单文件模式不能再回退到 lspconfig 默认的 .git
  root_dir = root_dir,
  cmd = start,
  handlers = {
    ["textDocument/publishDiagnostics"] = publish,
  },
}
