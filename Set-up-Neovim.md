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
- `cursorline` **on**. No wrap, `scrolloff` **10**, `slidecrolloff` **8**.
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

#### Settings

`options.lua` controls where new windows open and how folds are computed.

| Option | Value | Effect |
| --- | --- | --- |
| `splitbelow` | `true` | Opens new horizontal splits below the current window. |
| `splitright` | `true` | Opens new vertical splits to the right of the current window. |
| `foldmethod` | `expr` | Uses `foldexpr` to compute fold levels. |
| `foldexpr` | `v:lua.vim.treesitter.foldexpr()` | Uses Tree-sitter syntax to find foldable blocks in files with a parser and fold queries. |
| `foldlevel` | `99` | Starts with ordinary folds expanded so the file is visible when opened. |

#### Tutorial

Open the Lua autocommand configuration in read-only mode from fish.

```fish
nvim -R ~/.config/nvim/lua/config/autocmds.lua
```

Use Normal mode for the key sequences below. Press Enter after each command starting with `:`.

1. Press `Space` → `s` → `s`. The new window opens below. Press `Space` → `k` to move up, then `Space` → `j` to move down. Run `:only` to return to one window.
2. Press `Space` → `s` → `v`. The new window opens to the right. Press `Space` → `h` to move left, then `Space` → `l` to move right. Run `:only` again.
3. Search for the autocommand with `/nvim_create_autocmd`. The Lua block should already be expanded. Press `zc` on its first line to collapse it to one line, then press `zo` to expand it again.
4. Run `:set splitbelow? splitright? foldmethod? foldexpr? foldlevel?`. Expect `splitbelow`, `splitright`, `foldmethod=expr`, `foldexpr=v:lua.vim.treesitter.foldexpr()`, and `foldlevel=99`.
5. Run `:q` to exit.

If `zc` reports that there is no fold, run `:set filetype?` and check that it shows `filetype=lua`. Then check that `:echo foldlevel(line('.'))` returns a positive number on the autocommand's first line.
