# Replace mason + lspconfig with miser.nvim (mise-managed tools)

## Intent
Let mise own every LSP/formatter binary the editor uses, and let miser.nvim
wire up LSPs, removing mason, mason-lspconfig, mason-tool-installer,
mason-nvim-dap and nvim-lspconfig. No loss of current functionality.

## Goals / non-goals
- Goal: same LSPs, formatters, keymaps, and per-filetype "install on first use".
- Goal: tool versions declared in mise config, not in Neovim config.
- Non-goal: replacing conform. Anti-goal: losing injected TOML formatting,
  `gq` via conform, prettierd, fish_indent/mojo formatting, LSP fallback.

## Approaches
1. **Hybrid (chosen):** mise installs everything; miser enables LSPs;
   conform keeps formatting (`auto_format = false` in miser).
2. All-miser: drop conform. Rejected — miser's post-write file formatter
   can't do injected/range/formatexpr/stdin formatting.

## Design
- **Tool declarations:** `~/.config/mise/conf.d/mise.neovim.toml` (setup
  repo), every tool `lazy = true` so mise shims install it the first time
  it is run — mirrors today's per-filetype lazy install. Shims are already
  on PATH via `mise activate fish`.
- Tools (from today's `ft_tools`): lua-language-server, marksman, ruff, ty,
  rust-analyzer, shfmt, taplo, basedpyright, vscode-langservers-extracted
  (jsonls, cssls), yaml-language-server, gh-actions-language-server,
  bash-language-server, fish-lsp, ts_query_ls, jinja-lsp, prettierd,
  hyprls, ruby-lsp, rubocop, debug (rdbg), nil, nixfmt. Backends picked
  per tool (aqua/npm/pipx/github/gem/cargo) during planning.
- **miser setup** (`lua/plugins/lsp.lua`), `lazy = false` so its bundled
  lspconfig is on rtp before ftplugins (mojo/qmlls `vim.lsp.enable` still
  work):
  - `auto_lsp = true`, `auto_format = false`.
  - `auto_install = false` — `mise install` would install the whole system
    mise config on every launch; lazy shims + existing mise-tool-update
    service cover it. `:Miser install` still available.
  - `task_keymaps.enabled = false` — `<leader>m` is MiniFiles.
  - `registry` entries mapping each mise tool name → lspconfig server name
    for tools miser doesn't know.
  - lua-language-server: override miser's built-in `on_init` with a no-op
    (lazydev already provides the Neovim library).
- **Removed:** mason.nvim, mason-tool-installer, mason-lspconfig,
  mason-nvim-dap (currently configures nothing: no handlers; dap-python uses
  `uv`), nvim-lspconfig, `ft_tools` table + FileType install autocmd.
  codelldb/debugpy dropped (unused).
- **Kept:** conform config unchanged; nvim-lspconfig's keymaps
  (`<leader>k`, `<leader>cil`) move to the miser spec; `<leader>cm` →
  `:Miser status`; none-ls loses its mason dependency; `after/lsp/*` untouched.

## Left to the builder
Exact mise backend per tool; verifying each server starts (`:checkhealth
vim.lsp`) and each formatter runs.

## Amendments during implementation
- Tools live in `conf.d/neovim/mise.neovim.toml`; `neovim` added to the
  `angel` env set in `miserc.toml`. Non-registry tools need `lazy_bins`;
  `ruby` and `uv` declared (lazy) for the gem/pipx backends.
- miser setup is deferred with `vim.schedule` (its 4 sync `mise` calls cost
  ~200 ms of startup); the bundled lspconfig is put on rtp synchronously,
  and miser's per-server `vim.lsp.enable` calls are batched into one to
  avoid duplicate ruby_lsp clients.
