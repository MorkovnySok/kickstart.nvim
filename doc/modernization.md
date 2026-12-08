# Modernization report

## Scope and decisions

The baseline was `7f3df60`. On December 8, 2026 it was 77 commits ahead of
upstream Kickstart `4f379a4` and 107 behind. The configuration remains modular
and uses lazy.nvim. The test baseline used the plugin versions resolved by
lazy.nvim from the existing specs. There was no prior tracked lockfile to
recover versions from individual installations. The final lock retains every
baseline revision except the removed none-ls.nvim entry. See [upstream Kickstart](https://github.com/nvim-lua/kickstart.nvim/tree/4f379a430c3c7635dffd1f31ace88b34685bf973).

- Neovim 0.12.7 was the current stable release during testing. The minimum
  is 0.12.0. The bootstrap checks out lazy.nvim from the lock and Lazy
  installs the plugin revisions. Mason packages, SDKs, Java runtimes, and
  project dependencies have their own installation and version management.
- Native LSP gets common blink.cmp capabilities from a wildcard config.
  The local overrides live in `after/lsp/`. Mason auto-enable is off, so
  only the explicit server list activates through the generic LSP config.
  JDTLS continues to use nvim-jdtls with a separate workspace and server JVM.
- The baseline C# table was passed as unused plugin options. It described
  a LazyVim setup convention and the plugin's custom setup function never
  consumed it. OmniSharp now activates through Neovim and normalizes semantic
  token names when the server returns a legend.
- Highlight hooks are created once per buffer and removed when its last
  document-highlight client detaches. The existing LSP and AdInsure
  navigation mappings, diagnostic appearance, and toggles are retained.
  Diagnostic jumps now open a float. The LSP restart mapping uses the native
  command scoped to attached clients in the current buffer.
- Treesitter's `main` branch installs compatible parsers on first use.
  Concurrent requests share the install, callbacks verify the buffer and
  filetype, and indentation requires an `indents` query. The editor
  inherits the compiler environment. See [Kickstart PR 2169](https://github.com/nvim-lua/kickstart.nvim/pull/2169).
- Conform owns formatting, including StyLua and Prettier ranges. The
  async manual command uses the built-in stdin formatter. Save-time formatting
  stays synchronous with a 500 ms formatter budget so formatted content is
  written in the same save. ESLint fixes run before formatting and still run
  when autoformat is off.
- Gitsigns has full current-line blame on `<leader>hb`, file and repository
  hunk quickfix lists on `<leader>hq` and `<leader>hQ`, word diff on
  `<leader>tw`, and the `ih` text object. `<leader>gD` now previews the
  current hunk inline. Its previous buffer-wide deleted-line toggle used a
  deprecated Gitsigns API. See [upstream Gitsigns mapping history](https://github.com/nvim-lua/kickstart.nvim/commit/f7b845d8b6df409b0392ca117d092d5dffd2b538).

## Removed APIs and dependencies

| Removed or replaced | Current implementation |
| --- | --- |
| Global `vim.deprecate` override | Neovim's default deprecation reporting |
| `require('lspconfig')[server].setup()` and the custom `lspconfig.util.root_pattern` call | Native `vim.lsp.config`, `vim.lsp.enable`, and `vim.fs.root` |
| Mason v1 handlers and `automatic_installation` | Mason v2 provisioning with explicit native activation |
| `vim.diagnostic.goto_prev` and `goto_next` | `vim.diagnostic.jump` and `on_jump` |
| Old `vim.diagnostic.disable` and LSP method-signature fallbacks | Current diagnostic and client APIs |
| `:LspRestart` mapping target and `vim.loop` | `:lsp restart` and `vim.uv` |
| `nvim-treesitter.configs.setup` and global `CC` override | Treesitter main and its CLI compiler selection |
| `gitsigns.toggle_deleted` | `gitsigns.preview_hunk_inline` |
| none-ls.nvim and custom Prettier temporary-file runner | Conform's StyLua and Prettier formatters |

The Mini repository now uses `nvim-mini/mini.nvim` at the same locked
revision. The unused LazyVim reference was removed. LazyVim was never an
installed dependency.

## Language server decisions

### C#

| Area | OmniSharp | Roslyn Language Server |
| --- | --- | --- |
| Solution and project discovery | Ancestor `.slnx`, `.sln`, and `.csproj` rules in nvim-lspconfig | The Roslyn Neovim integration supports choosing among multiple solutions and broader solution search |
| Modern SDKs | OmniSharp 2.0 worked with a .NET 10 SDK-style project | Current integration targets .NET 10 or newer and uses Microsoft's Roslyn language server releases |
| Classic .NET Framework | Use the compatible OmniSharp 1.x desktop build and Windows full MSBuild with the appropriate targeting packs | Legacy project loading depends on project type and MSBuild. Validate against the actual solutions before switching |
| Completion, diagnostics, navigation and refactoring | Completion, diagnostics, local definition, and rename passed on Linux. External assembly navigation can require an extension | Provides these editor services and code actions. Parity for the existing solutions and extension requests needs project testing |
| Debugging | Separate DAP adapter and launch configuration | The plugin can run and debug tests. Verify separate project debugging and adapter requirements |
| Windows and WSL | Platform launchers available. SDK and MSBuild must be available to the Neovim process | Windows and Linux server builds are available. WSL uses the Linux SDK and cannot assume equivalent access to Windows desktop tooling |

Keep OmniSharp until the existing Windows and WSL solutions can be compared
under both servers. OmniSharp 2.0 removed its .NET Framework and Mono
implementations. C# debugging, classic .NET Framework projects and external
assembly jumps were outside the Linux fixture coverage. See [nvim-lspconfig's OmniSharp config](https://github.com/neovim/nvim-lspconfig/blob/master/lsp/omnisharp.lua), [OmniSharp 2.0 release notes](https://github.com/OmniSharp/omnisharp-roslyn/releases/tag/v2.0.0), and [roslyn.nvim](https://github.com/seblyng/roslyn.nvim).

### Lua and TypeScript

Upstream's direct Lua LS setup configures the Neovim runtime and workspace.
lazydev also adds dependencies based on project modules and the buffer's
contents, including the `vim.uv` type library, and supplies a blink.cmp source.
Keep it for Lua configuration development. See [lazydev.nvim](https://github.com/folke/lazydev.nvim).

Keep vtsls alongside Angular's language server. The TypeScript Go project
lists its LSP as in progress and its API as unready. An Angular migration
also needs to check template diagnostics, navigation and compatibility with
the TypeScript libraries used by the Angular Language Service. See [TypeScript Go status](https://github.com/microsoft/typescript-go#what-works-so-far).

## Startup performance

Linux x86-64, Neovim 0.12.7, preinstalled tools and parsers, and an empty
headless session. Each value is the median of 11 interleaved starts, measured
with `nvim --startuptime` at `NVIM STARTED`. Cold means a fresh
`XDG_CACHE_HOME` for each run. The OS filesystem cache was left alone.
Warm means the scenario had been started with that cache already.

| Configuration | Cold median and range (ms) | Warm median and range (ms) |
| --- | ---: | ---: |
| Baseline | 181.2 (153.5–322.6) | 106.3 (89.4–256.1) |
| Modernized | 177.6 (130.5–325.6) | 90.7 (80.3–249.7) |
| Modernized with early `vim.loader.enable()` | 181.0 (127.4–212.1) | 87.0 (75.9–113.0) |
| Modernized with deferred clipboard option | 170.5 (127.4–235.1) | 81.7 (74.4–98.8) |

The modernized warm median was lower in this run. The ranges overlap
substantially. Lazy already enables Neovim's module cache, and moving
clipboard configuration to a scheduled callback also moves work beyond the
startup cutoff. An early startup command also observed an empty clipboard
option in the deferred variant. Both experiments were left out of the
configuration. Clipboard integration on Windows and WSL was unavailable for
testing.

An additional interactive `:Lazy profile` sample reported 211.01 ms before
and 156.57 ms after. This is Lazy's CPU-time metric through `UIEnter`,
separate from the wall-clock trials above.

## Optional consolidation

| Candidate | Workflow and maintenance considerations | Recommendation |
| --- | --- | --- |
| Telescope → Snacks Picker | Telescope provides work pickers, custom layouts, previews, mappings, UI select and fzf-native. A port would have to reproduce those behaviors before retiring adapters and extensions. | Evaluate in a separate branch with fixture searches, custom picker mappings, and latency measurements |
| lazygit.nvim → Snacks Lazygit | Both run the external LazyGit application in Neovim. Check the existing `:LazyGit*` commands, current-file filters, and `<leader>gs` before removing the wrapper. | A small candidate for an independent trial |
| nvim-tree → Snacks Explorer | Compare filesystem actions, Git indicators, tree follow behavior, and `<leader>ew` and `<leader>ef`. Oil separately edits directories as buffers. | Keep nvim-tree and Oil pending a workflow comparison |
| Terminal mappings → Snacks Terminal | A toggleable Neovim terminal could be useful. Shell-launch shortcuts and tmux pane navigation need separate behavior checks. | Keep the current mappings and tmux integration |
| nvim-web-devicons → mini.icons | Oil, Snacks and Mini's statusline support MiniIcons. Telescope and nvim-tree expect the devicons interface. The mock adapter needs a startup-order and appearance check. mini.nvim is already installed. | Retain devicons until glyphs, highlights and both consumers can be checked |

Per-feature performance of these optional replacements was unmeasured.

## Validation

The checks used Linux x86-64 with disposable source fixtures and isolated
Neovim profiles. The regular configuration started without errors on
0.12.7, and the 0.12.0 test started vtsls and exercised the diagnostic float
and LSP attach and detach hooks.

| Check | Result |
| --- | --- |
| Plugins and tools | A new profile bootstrapped, installed and restored all 53 plugin SHAs without changing the lockfile. A separate `:MasonToolsInstallSync` run provisioned all 11 configured tools |
| Deprecation reporting | Exercising the baseline with reporting re-enabled revealed the legacy lspconfig and diagnostic-jump warnings. The modernized `:checkhealth vim.deprecated` reported no deprecated functions |
| Language client setup | TypeScript attached one vtsls outside Angular projects. The Angular fixture used vtsls and angularls with accurate workspace detection and navigated from a template into TypeScript |
| TypeScript and JavaScript | Completion, type diagnostics, definition and rename passed in TypeScript. JavaScript ESLint diagnostics, quick-fix actions and first-save fixes before Prettier passed |
| Lua | Lua LS returned a local completion and passed definition and rename. lazydev loaded for Lua |
| HTML and CSS | HTML and CSS servers returned completion candidates. CSS reported an unknown property |
| JSON | JSON LS loaded SchemaStore, validated an invalid package name and returned property completions |
| Astro | The Astro server attached and returned completion candidates. Project-local Prettier and the Astro plugin formatted on save |
| C# | OmniSharp 2.0 with .NET 10 attached and passed diagnostics, completion, local definition and rename |
| Java | JDTLS on Java 25 used a separate Java 21 project JDK. Maven completion, diagnostics, definition and rename passed. A Gradle Kotlin DSL project passed diagnostics, definition and rename with Gradle pointed at the Java 21 toolchain. Same-named projects used different workspaces. JDTLS navigated into a Quarkus dependency |
| Treesitter | A clean parser directory downloaded and highlighted TypeScript in the first session. Two buffers shared one install, a changed filetype and a wiped buffer were skipped, indentation was unset on changing filetype, and `CC` was preserved |
| Editor workflows | Diagnostic floats, document-highlight cleanup with multiple clients, normal save and async visual-range formatting, persistent settings, Gitsigns quickfix, and a synthetic AdInsure definition target passed |
| Health and source checks | Full `:checkhealth` and interactive `:Lazy profile` ran. All tracked Lua parsed, and StyLua passed for the changed code. Existing formatting in the rest of the AdInsure module was left intact |

The full health report included environment warnings for a missing clipboard
provider and optional tools, and for the unused Rust completion binary and
LuaRocks support. blink.cmp intentionally uses its Lua fuzzy matcher.

Windows and WSL, private AdInsure projects, classic .NET Framework solutions,
and graphical clipboard operations were unavailable. Java debug/test bundles,
Quarkus properties completion, and C# debug adapters were outside the
fixture checks.
