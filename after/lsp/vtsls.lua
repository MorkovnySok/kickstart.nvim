return {
  root_dir = function(bufnr, on_dir)
    -- Prefer the package manager workspace in a monorepo. A tsconfig or
    -- jsconfig also identifies projects opened without a lockfile or Git.
    local root = vim.fs.root(bufnr, {
      { 'package-lock.json', 'yarn.lock', 'pnpm-lock.yaml', 'bun.lockb', 'bun.lock' },
      { 'tsconfig.json', 'jsconfig.json' },
      '.git',
    })
    local deno = vim.fs.root(bufnr, { 'deno.json', 'deno.jsonc' })
    local deno_lock = vim.fs.root(bufnr, 'deno.lock')
    if (deno and (not root or #deno >= #root)) or (deno_lock and (not root or #deno_lock > #root)) then
      return
    end
    on_dir(root or vim.fn.getcwd())
  end,
}
