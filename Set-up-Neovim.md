## The workflow
- Read the spec and implement only the step I name. Add nothing beyond it.
- Check your work lightly:
  - Neovim starts without errors: `nvim --headless +qa`
  - New keymaps exist: `:verbose map <key>`
- Don't build test projects or drive the UI. I check the behavior myself after the restart.


## 0. Prerequisites
### 0.1 NeoVim
- Neovim 0.12 or newer
  - The config relies on built-ins that landed in 0.12: `vim.pack`, `vim.lsp.enable`, and the ui2 message UI.

### 0.2 CLI tools

- `git`: `vim.pack` clones plugins with it.
- `tree-sitter` CLI + C compiler: _nvim-treesittter_'s main branch builds parsers locally.
- `curl` and `tar`: Parser and _blink.cmp_f binary downloads.
- Node.js + npm: _Mason_ installs most language servers through npm.
- `ripgrep` and `fd`: Back the text search and the file finder. 
- `lazygit` and `git-delta`: The git UI and its diff renderer.
- ImageMagick provides `magick`, which Snacks uses to convert images for preview. The dotfiles Brewfile includes it. To install it on its own, run `brew install imagemagick`.

### 0.3 Font

- A Nerd Font, PlemlJP Console NF.
  - Icons appear in the tabline, statusline, completion menu, and file explorer, so a plain font shows boxes

### 0.4 Git
- The config folder is a git repository.
- `.gitignore` lists `nvim-pack-lock.json`


## 1. Foundation
### 1.1 Layout

- `~/.config/nvim`: the config root folder
  - `init.lua`: enables `vim.loader` for fastter startup, then requires theses files directly, in order:
  1. `utils`, assigned to the global `Config`
  2. `config.options`, `.keymaps`, `.autocmds`, `.commands`, `.workarounds`
  3. plugins
- `lua`: my config lives here
  - `utils`: shared helpers
    - `init.lua`: returns a table or helper modules, empty for now. Later steps add modules like `utils/editor.lua`, exposed as `editor`.
  - `config/`: plain Neovim settings, one file per name above
  - `plugins/`
    - `init.lua`: will install every plugin in one `vim.pack.add` call, then require each group file.
    - Each plugin group gets its own file next to it later (e.g., `ui.lua`), which configures its plugins with `require("<plugin>").setup({ ... })`.
    - `keymaps.lua`: every keymap that uses a plugin, required last so all plugins are set up first. Group files hold no keymaps.
  - Lua files are indenteded with tabs, formatted by stylua with its defaults.


### 1.2 Leader and basics

- Leader and local leader are **Space**.
- Mouse is **off**. Keyboard-only.
- Clipboard is `unnamedplus`, so yank and paste go through the system clipboard.
- Indent is **2 spaces**: `tabstop`, `shiftwidth`, and `softtabstop` are all **2**, with `expandtab` and `smartindent` **on**.
- `-` counts as part of a word, so `foo-bar` is one word.
  - Fits CSS classes and kebeb-case names.

### 1.3 Look of the buffer

- **Hybrid** line numbers: `number` + `relativenumber` **on**, so the cursor line shows its real number.
- `cursorline` **on**, `scrolloff` **10**, `sidescrolloff` **8**.
- Line wrapping is off by default. For Markdown (`markdown`), plain text (`text`), and Git commit messages (`gitcommit`), a `FileType` autocmd in `lua/config/autocmds.lua` enables `wrap`, `linebreak`, and `breakindent`. Long lines wrap to the window width at word boundaries where possible, and continuation lines keep the original indentation.
- `signcolumn` **always on**.
  - Text doesn't jump when git or diagnostic marks appear.
  - `cmdheight` **0** and one global statuline (`laststatus` **3**).
    - Maximizes vertical space.
  - **Rounded** borders on every float (`winborder`).
  - Popup menu: at most **10** rows, slightly see-through (`pumheight` **10**, `plumblend` **10**).
  - Matching brackets flash briefly (`showmatch` **on**, `matchtime` **2**(.
  - `title` **on**, so the terminal tab shows the file name.
  - Dianonal `/`.in empty diff areas.


### 1.4 Search, fles, undo
- `ignorecase` + `smartcase` **on**: case-insensitive until a capital letter is typed.
- `path` adds `**`, so `:find` searchs subfolders.
- `:` completion: `wildmode` is `ongest:full`, `full`. `wildignore` skips `*/node_modules/*`, `*.o`, `*.obj`, `*.pyc`, `*.class`, `*.jar`.
- `swapfile` and `writeback` **off**. Persistent undo (`undofile` **on**) lives in `~/.cache/nvim/undofir`.
  - Undo survives closing the file. Swap files only get in the way.
- Snapper timing: `updatetime` **300**, `timeoutlen` **500**, `ttimeoutlen` **0**.
  - Faster CursorHold events, and key sequences resolve without lag.

### 1.5 Splits and folds
- New splits open **below** and to the **right**
- Folds com from **Treesitter** with `foldlevel` **99**.
  - Everything starts unfolded, and folds can still be closed by syntax.


### 1.6 Messages
- Neovim 0.12's experimental ui2 handles messages. Turn it on at the end of `config/options.lua`.
  - Short messages: corner popup up to **30%** of the screen tall, gone after **5 seconds**.
  - Long output (erros, listings like `:ls`, `:verbose`, shell commands and their output, progress): a scrollable pager up to **half** the screen.
  - Search count, search pattern, completion, `:` completion list, and confirm prompts stay in the command line.
  - Output of a command I type goes to the command line too, whatever its kind. It expands over the bottom of the screen until the next type, and `Enter` move it into to the pager.
  - tiny-cmdline.nvim shows the `:` command line as a floating box centered left to right, **20%** from the top. It's set up in `plugins/ui.lua`.
    - With 'cmdheight` 0 the command line needs somewhere to appear, and near the top is where the eyes already are.


### 1.7 Autocmds
- Yanked text flashes briefly.
- Only the active window shows the cursorline.


### 1.8 Core Keymaps
| Keys | Action | Notes |
| --- | --- | --- |
| `x` | Deletes without copying | |
| `<leader>d` / `<leader>c` / `<leader>p` | Delete, change, and paste without touching the yank register | The yanked text stays safe while editing around it. |
| `dw` | Deletes the word backwards without copying | |
| `+` / `-` | Increment and decrement numbers | |
| `<C-a>` | Selects all | |
| `te` | Opens a new tab | |
| `Tab` / `Shift-Tab` | Cycle tabs | |
| `ss` / `sv` | Split | Short, home-row window control. |
| `sh` / `sj` / `sk` / `sl` | Move between windows | Short, home-row window control. |
| `<C-m>` | Jumps forward in the jump list | |
| `<leader>o` / `<leader>O` | Open a line below or above without continuing a comment (`o<Esc>^Da`) | |


### 1.9 Close hidden buffers
- `<leader>bd' closes every hidden buffer, except unsaved ones.


## 2. look & feel
### 2.1 Colorscheme
- solarized-osaka, `vivid` style, **transparent** background.
  - The terminal's bulr show though, and the palette matches the Ghostty theme.

### 2.2 Icons
- mini.icon, also mocking nvim-web-devicons.
  - One icon source for every plugin.

### 2.3 Tabline
- Custom tabline in `utils/tabline.lua`, shown only where there are 2 ore more tabs.
- Each tab shows the active window's file name with its icon, padded with 3 spaces, between slanted separators. Both edges slant outward going down, wo each tab is a trapezoid, wider at the bottom, lie:
  - tab-style
  - Active tab: bold `base4` text on `yellow`. Inactive: `base0` on `base02` from the _solarized-osaka` palette. The icon takes the tab's text color.
  - The separators take the tab's color on a trasparent background, and so does the empty area fter the last tab.
- Names longer than 20 characters are cut to 17 oplus `...` Unsaved tabs shows `[+]` before the icon.
- Terminal shows `[Terminal]` and empty buffers `[No Name]`, with no icon.


### 2.4 Statusline
- lualine, one global bar, theme `auto`.
  - a: mode
  - b: git branch
  - c: project root name (only when it differs from cwd), filetype icon, prety file path
  - x: macro recording register, diagnostics, git diff counts
  - y: progress
  - z: line:column
- The project root is found by searching upward for `.git`, `lua`, `package.json`, `Makefile`, `Cargo.toml`, `go.mod`, or `pyproject.toml`.
- Refreshes on cursor move and macro start/stop.
  - The recording indicator replaces the hidden command line.
- The result would look like: https://res.cloudinary.com/zenn/image/fetch/s--OFBImn2F--/c_limit%2Cf_auto%2Cfl_progressive%2Cq_auto%2Cw_1200/https://storage.ghost.io/c/d0/bc/d0bc0a46-ecd4-4f66-8377-998e00d2e3f7/content/images/2026/11/image-1.png?_a=BACMTiAE


### 2.5 Window Labels
- incline.nvim shows a filename tag with an icon in the top-right corner of each window, plus `[+]` when unsaved.
  - With a single global statusline, each split still needs to say which file it holds.
- The tag hides when the cursor reaches it line.
  
### 2.6 Snacks
- snacks.nvim provides notifier, indent guides, statuscolumn, and word highlighting.
  - I'll turn on more of it in later steps, like this picker and the lazygit intergration.
- Words: the word under the cursor is highlighted everywhere. `]]` / `[[` jump between occurrences.
- Smooth scroll is **off**.
  - Scrolling should feel instant.

## Navigation
### 3.1 Picker
- snacks.nvim picker.

| Keys | Action | Notes |
| --- | --- | --- |
| `;f` | Finds files, including hidden ones | Dotfiles like `.github/` and `.env.example` are part of real projects. |
| `;r` | Live-greps, including hidden files | |
| `;;` | Reopens the last picker | |
| `\\` | Lists open buffers | Jumps to a window that already shows the buffer. |
| `;e` | Lists diagnostics | |
| `;n` | Shows notification history | |
| `;h` | Lists git hunks | |


### 3.2 File explorer
- oil.nvim replaces netrw and shows hidden files.
  - The directory is a buffer, so renaming, moving, and deleting files is plain text editing followed by `:w`.
- Columns: icon, permissions, size, modified time.
- Renaming a file asks the LSP to update imports and saves those edits automatically.
- In the tabline (2.3), an oil tab shows its diretory (`~/foo`) with no icon. Paths longer than 20 characters are cut from the left ... plus the last `17`.

| Keys | Action | Notes |
| --- | --- | --- |
| `sf`| Opens oil as a centered float with a live preview | At most `200` columns wide, with rounded corners.|
| `h` | Goes to the parent directory||
| `q` | Closes oil || 

**Preview a file in Oil**

Press `sf` in normal mode and use `j` or `k` to move between files. The preview follows the cursor.

- On a PNG, JPEG, or WebP file, Snacks draws the image inside the preview pane. On iTerm2 3.7, the configuration sends image data directly using the Kitty graphics protocol.
- On a Markdown file, `render-markdown.nvim` formats headings and tables in the preview pane. Long Markdown lines wrap to the pane width with the same indentation as in the editor. Open the file with `Enter` to edit it with the same formatting. Use `:RenderMarkdown toggle` to switch between the formatted view and the source.

## 4. Syntax
### 4.1 Treesitter
- nvim-treesitter, main branch.
- Ensure 38 parsers: astro, bash, c, cmake, cpp, css, diff, fish, gitignore, go, grephql, html, http, java, javascript, jsdoc, json, lua, luadoc, luap, markdown, markdown_inline, php, printf, python, query, regex, rust, scss, sql, svelte, toml, tsx, typescript, vim, vimdoc, xml, yaml.
- A FileType autocmd starts highlighting and Treesitter indent whenever a parser exsits. 
- `:TSUpdate` runs on the `PackChanged` event.
  - Parsers stay in sync with the plugin version.

### 4.2 Small highlights
- todo-comments.nvim highlights `TODO`, `FIXME`, and the like, with defaults.
- nvim-highlight-colors paints hex, rgb, hsl, ANSI, and CSS variable colors as backgrounds. Tailwind is off.
  - Neovim's LSP document colors are turned off, so colors aren't painted twice.


## 5. Code smart
### 5.1 Language servers
- Mason + mason-tool-installer install on start, nver auto-update:
  - Servers: lua-language-server, vtsls, eslint-lsp, oxlint, tailwindcss-language-server, css-lsp, rust-analyzer, copilot-language-server
  - Formatters: prettier, prettierd, oxfmt, stylua, shfmt
- nvim-lspconfig supplies defaults. Servers are turned on with `vim.lsp.enable`: eslint, oxlint, lua_ls, cssls, vtsls, tailwindcss, rust_analyzer.
- Every server gets file-rename support (`didRename`/`willRename`)

### 5.2 Diagnostics look
- Underlined, not update while typing, sorted by severity.
- Inline text: `● message`, with the source only when there are several.
- Gutter icons come from the shared icon set.

### 5.3 Per-server settings
- Per-server settings live in `after/lsp/<name>.lua`.
  - Neovim 0.12 merges these automatically, so there's no setup boilerplace.
- vtsls:
  - Uses the workspace TypeScript and updates improts on file move.
  - Server-side fuzzy mathching and function-call completion.
  - Inlay hints are short: no variable types, **30** characters max.
- lua_l: knows the Neovim runtime, shows param-type hints, silences a few noisy checks.
- cssls: ignores empty rules.
- oxlint: starts with `oxlint --lsp`.

### 5.4 Completion
- blink.cmp, version `^1`, `enter` preset: Enter accepts.
- Every language server from 5.1 also gets blink.cmp's completion capabilities.
- Auto-brackets after functions. Docs pop up after **200ms**.
- Menu items are colorized by Treesitter, with kind icons from the shared icon set.
- Ghost text is **off**.
  - Copilot already shows inline suggestions, and two ghost texts would clash.
- In the command line, the menu opens by itself for `:` commands only, with nothing preselected.

### 5.5 Pairs
- mini.pairs with defaults, in insert and command mode.

### 5.6 Formatting
- conform.nvim formats on save with a **1000ms** timeout, falling back to the LSP.
- Web file (js, tx, jsx, tsx, json, css, less, html, markdown, mdx, yaml): oxfmt, then prettierd, then prettier, using the first available.
  - oxfmt runs only when the projec t has an oxfmt config, like `.oxfmtrc.json` or a Vite+ `vite.config.ts`, so projects using prettier keep their own formatter.
- lua: stylua. sh: shfmt. fish: fish_indent
- `:ToggleFormatter` turns format-on-save off or back on for the current buffer, with a notification. The command lives in `config/commands.lua`.


### 5.7 LSP keymaps
| Keys | Action | Notes |
| --- | --- | --- |
| `gd` | Goes to the definition | Through the picker, like `gD`, `gy`, and `gr`. |
| `gD` | Goes to the declaration | |
| `gy` | Goes to the type definition | |
| `gr` | Lists references | |
| `gI` | Goes to the source definition in TypeScript, the implementation in other languages | Skips the `.d.ts` to reach the real code. |
| `;c` | Lists incoming calls | |
| `K` | Shows hover docs | |
| `gK` / `<C-k>` (insert) | Show signature help | |
| `<C-j>` | Jumps to the next diagnostic with a float | |
| `<leader>ca` | Shows code actions | |
| `<leader>cr` | Renames the symbol | |
| `<leader>cR` | Renames the file with import updates | |
| `<leader>f` | Formats now | |
| `<leader>cl` | Shows LSP info | |


## 6. Git
### 6.1 Signs and blame

- gitsigns.nvim with defaults.

| Keys | Action | Notes |
| --- | --- | --- |
| `<leader>gb` | Blames the line |  |
| `<leader>gB` | Blames the buffer |  |
| `<leader>go` | Opens the file as of the commit that last touched the line, in a new tab | Shows the context of an old change without leaving the editor. |
| `<leader>gs` | Stages the buffer, or unstages it if nothing is left to stage |  |
| `<leader>gh` | Stages or unstages the hunk |  |

### 6.2 Diff overlay
- mini.diff from the work (`craftzdog/mini.diff`, branch `feat/grouping`).
- The fork groups changes into whole hunks, the way `git diff` shows them.

| Keys | Action |
| --- | --- |
| `<leader>gd` | Toggles the overlay |
| `]c` / `[c` | Jump between hunks |

### 6.3 Diff view

- codediff.nvim for side-by-side diffs and history. I use it when my agent makes a lot of changes in the codebase.
- Explorer: **tree** view, **50** columns wide, opens files as the cursor moves, shows +/- line stats.
- Compact mode: only changes plus **8** context lines, with folds synced across panes.

| Keys | Action |
| --- | --- |
| `<leader>dv` | Toggles the diff view |
| `<leader>dh` | Shows the current file's history |
| `<leader>dH` | Shows the repo history |


### 6.4 Lazygit
- `;g` opens lazygit in a float through *snacks.nvim*, with the theme synced and the active border in the WarningMsg color.
- Pressing `e` on a file closes lazygit and opens the file in the window it was launched from, through `$NVIM` and `nvim --server --remote`.
  - `;g` remembers the current window. - `e` quits lazygit, focuses that window with `--remote-send`, then opens the file, so the cursor ends up in the file.
  - Not a new tab and not a nested Neovim. Outside Neovim, it just runs `nvim <file>`.
  - The edit command is written in fish syntax.

- Lazygit's own config lives in `~/.config/lazygit/config.yml`, outside the Neovim config. *snacks.nvim* loads it together with the synced theme. It holds:
  - Diffs render with `delta --dark --paging=never --syntax-theme="Solarized (dark)"`.
  - `gui.sidePanelWidth: 0.25` gives the left panel a quarter of the window width, leaving more room for the diff.
  - Mouse events are off and auto-fetch is off.
  - `C` in the files panel commits with commitizen (`git cz`).


### 6.5 Link
- gitlinker.nvim: `:GitLink` copies a GitHub URL fr the current line, or the selected range.



## 7. AI

### 7.1 Copilot

copilot.lua with auto-trigger on, enabled in Markdown and help too.

- Notes and docs benefit from suggestions as much as code does.
- Requires `:Copilot auth` once.
- On macOS, the terminal needs Option as Alt.

The keys work in insert mode:

| Keys | Action |
| --- | --- |
| `<C-l>` | Accepts the suggestion |
| `Alt-l` | Accepts a word |
| `Alt-Shift-l` | Accepts a line |
| `Alt-]` / `Alt-[` | Cycle suggestions |
| `<C-]>` | Dismisses the suggestion |


## 8. Agentic coding

### 8.1 Copy paths for agents

| Keys | Action | Notes |
| --- | --- | --- |
| `<leader>yf` | Copies the current file's path relative to cwd with `#L<line>` | e.g. `lua/craftzdog/config/options.lua#L12` |
| `<leader>yp` | Copies the absolute path the same way |  |

- Both show the copied text in a notification.
  - Pasting the path into an agent's prompt points it at the exact line.

### 8.2 Helper keymaps

| Keys | Action | Notes |
| --- | --- | --- |
| `<leader>cc` (visual) | Copies the selection as a Markdown code block with `filename="…"` and `line=…` attributes | The same format Inkdrop uses for code-block attributes. Short language names (`tsx`, `jsx`, `ts`, `js`). |
| `<leader>j` | Opens the project's `package.json` in a centered **80%** float. `q` or `Esc` closes it. |  |
