See [Set up Neovim, step 1.5](https://github.com/konabuta/dotfiles/wiki/Set-up-Neovim#15-splits-and-folds) for the settings used in this tutorial.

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
