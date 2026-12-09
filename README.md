# Neovim configuration

A personal, modular configuration derived from Kickstart. Core options and
persistent settings live in `lua/custom/core/`, plugin specs in
`lua/custom/plugins/`, language server overrides in `after/lsp/`, and
AdInsure integrations in `lua/custom/adinsure/`.

## Requirements

- Neovim **0.12.0 or newer**. Use the current stable release for daily use.
  See the [Neovim releases](https://github.com/neovim/neovim/releases).
- Git, curl, tar, unzip, and ripgrep. Telescope also benefits from `fd`.
- Tree-sitter CLI **0.26.1 or newer** and a C compiler for parser installation.
  Use the native CLI release or your system package manager. See
  [nvim-treesitter requirements](https://github.com/nvim-treesitter/nvim-treesitter#requirements).
- Node.js and npm for the JavaScript-based Mason tools. Check the Node version
  required by your Angular or Astro project.
- A Nerd Font for icons. To disable them, set `vim.g.have_nerd_font` to
  `false` in `lua/custom/core/options.lua`.

On Linux or WSL, install GCC and make to build Telescope's optional fzf-native
extension. On Windows, `make` or `mingw32-make` enables that extension.
Treesitter uses the compiler selected by its CLI. If you need to select GCC
on Windows, set `$env:CC = 'gcc'` in the PowerShell session that starts Neovim.

Neovim uses the system clipboard through `unnamedplus`. Use a clipboard
provider appropriate to your session, such as `wl-clipboard` under Wayland,
`xclip` under X11, or `win32yank.exe` in WSL. Run
`:checkhealth vim.provider` to inspect what Neovim detected. File-opening
commands that call `wslview` require `wslu` in WSL.

## Installation

Back up an existing config before cloning. For a separate profile, choose a
different destination name and start Neovim with `NVIM_APPNAME` set to that name.

Linux and WSL

```sh
git clone https://github.com/MorkovnySok/kickstart.nvim.git "${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
nvim
```

Windows PowerShell

```powershell
git clone https://github.com/MorkovnySok/kickstart.nvim.git "$env:LOCALAPPDATA\nvim"
nvim
```

First startup installs the plugin revisions in `lazy-lock.json`. Run
`:Lazy restore` after pulling changes to restore the recorded revisions.
Use `:Lazy update <plugin>` for a targeted update and review the resulting
lockfile diff before committing it.

Mason installs the configured language tools separately. Use
`:MasonToolsInstallSync` to wait for the requested tools and reopen buffers
that were opened before their servers became available. The plugin lockfile
pins plugins. Mason tools and language runtimes are managed independently.
Treesitter installs parsers when a filetype first needs them. Use `:TSInstall`
to retry an installation in the current session or `:TSUpdate` after updating
the plugin.

## Language setup

### TypeScript, JavaScript, Angular and Astro

vtsls prefers the package-manager workspace, then a TypeScript or JavaScript
project config, then a Git root. It skips nearer Deno projects. Angular uses
the `angular.json` or `nx.json` workspace and recognizes
`*.component.html` as Angular templates. Install your project's dependencies
so Angular, TypeScript, ESLint and Astro can resolve its local packages.

ESLint applies available fixes before Conform formats on save. Prettier
uses the real buffer path for project config, parser and ignore rules and
retains the editor's 120-column and single-quote options. In an Astro project,
install `prettier-plugin-astro` and include it in your Prettier configuration.
Conform can use LSP formatting when an external formatter is unavailable.
Use `<leader>lf` to format a buffer or a characterwise or linewise visual selection and `<leader>ua`
to toggle persistent format-on-save.

### C#

Install the .NET 10 SDK and any SDK or workloads required by your project.
Mason installs `roslyn-language-server` when `dotnet` is on Neovim's
`PATH`. Run `:MasonToolsInstallSync` to wait for it, or install just the
server with `:MasonInstall roslyn-language-server`. Run `dotnet restore`
in your project and reopen the C# buffer when the server is installed.

Roslyn automatically opens the ancestor `.sln`, `.slnx`, or `.csproj`
workspace. Use `gd` for definitions, `<leader>lr` for rename,
`<leader>la` for fixes and refactorings, and `<leader>uh` to toggle
inlay hints. Use `<leader>lf` for formatting.

In WSL, install the Linux SDK and server inside WSL. Classic .NET Framework
projects still need validation with their Windows MSBuild and targeting
packs. Razor-specific tooling and a C# debug adapter require separate
configuration. See [Microsoft's Roslyn language server](https://github.com/dotnet/roslyn/blob/main/src/LanguageServer/Microsoft.CodeAnalysis.LanguageServer/README.md).

### Java

Extract an [Eclipse JDT LS distribution](https://github.com/eclipse-jdtls/eclipse.jdt.ls#installation)
into `stdpath('data')/jdtls/eclipse.jdt.ls`. The extracted directory should
contain `plugins/` and the platform's `config_*` directory. Find the base
path with `:echo stdpath('data')`.

Current JDT LS builds require Java 25. Set `JDTLS_JAVA_HOME` to the server
JDK, install a portable JDK in `stdpath('data')/jdtls/jdk-25`, or put a
suitable `java` on `PATH`. To register a separate Java 21 project runtime,
set `JDTLS_PROJECT_JDK_21`. On Windows the default is
`C:/Program Files/Java/jdk-21` when it exists. Use paths on the same side of
the Windows and WSL boundary as Neovim.

For Lombok projects, put a compatible `lombok.jar` in
`stdpath('data')/jdtls/` to load it as a Java agent.

Gradle builds must be able to discover the JDK selected by their toolchain.
JDT LS uses Maven and Gradle project markers and keeps separate workspaces
under `stdpath('data')/jdtls-workspaces/`. Existing projects will be indexed
into the new path-based workspace names. Java language features also apply
to Quarkus Java code. Quarkus properties completion and Java debugging
require their respective extension bundles in `ftplugin/java.lua`.

## Troubleshooting

Use `:checkhealth`, `:checkhealth vim.lsp`, `:Lazy`, `:Mason`, or
`:ConformInfo`. `<leader>lR` restarts language clients attached to the
current buffer. Diagnostic jumps with `[d` and `]d` open a float.
`<leader>gD` previews the current Git hunk inline.

See the [modernization report](doc/modernization.md) for the validation
matrix, startup measurements, and optional migration decisions.

## Git review and merges

- `Space sc` filters changed files in Telescope. `Enter` opens the file and
  `Tab` stages or unstages it.
- `Space sb` opens the branch picker. `Enter` switches branches and
  `Ctrl-o` opens the changes introduced by the current branch since it
  diverged from the selected branch.
- `Space sC` opens the commit picker. `Enter` opens the selected commit's
  changes in Diffview. `Space gf` opens the current file's history.
- `Space gd` opens Diffview with a file panel and side-by-side changes.
  During a merge or rebase, select a conflicted file to see OURS and THEIRS
  above the editable result. Use `[x` and `]x` to jump between conflicts,
  `Space co` or `Space ct` to take one side of a conflict, and `g<C-x>` to
  cycle layouts.
  Save the result and use `s` in the file panel to stage it.

For a GitHub pull request, check it out with `gh pr checkout <number>` in the
repository. Then use `Space sb` and `Ctrl-o` on its base branch, or run
`:DiffviewOpen origin/main...HEAD` when `origin/main` is the base.
`Space gB` opens the current file or visual selection on the remote.

## Optional Windows context menu
``` powershell
New-Item -Path 'Registry::HKEY_CLASSES_ROOT\*\shell\VIM\command' -Force | Out-Null;
Set-ItemProperty -Path 'Registry::HKEY_CLASSES_ROOT\`*\shell\VIM' -Name '(default)' -Value 'Open in VIM' -Force | Out-Null;
Set-ItemProperty -Path 'Registry::HKEY_CLASSES_ROOT\`*\shell\VIM' -Name 'Icon' -Value 'C:\Windows\System32\wsl.exe,0' -Force | Out-Null;
Set-ItemProperty -Path 'Registry::HKEY_CLASSES_ROOT\`*\shell\VIM\command' -Name '(default)' -Value "powershell nvim '%1'" -Force | Out-Null;
```
