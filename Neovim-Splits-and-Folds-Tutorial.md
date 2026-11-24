# Neovim のウィンドウ分割と折りたたみ

ウィンドウを上下・左右に分割して移動し、Lua コードを折りたたむ操作を試します。設定の概要は [Neovim セットアップのステップ 1.5](https://github.com/konabuta/dotfiles/wiki/Set-up-Neovim#15-splits-and-folds) にあります。

fish で次のコマンドを実行し、Lua の自動コマンド設定ファイルを読み取り専用で開きます。

```fish
nvim -R ~/.config/nvim/lua/config/autocmds.lua
```

最初に `Esc` を押してノーマルモードに戻ります。複数キーのショートカットは、キーを一つずつ間を空けずに押します。この設定では、次のキーを待つ時間は 500 ミリ秒です。`:` で始まるコマンドや `/` で始まる検索は、入力後に `Enter` を押します。

1. `Space` → `s` → `s` の順に押すと、新しいウィンドウが下に開きます。`Space` → `k` で上に、`Space` → `j` で下に移動します。`:only` を実行して、現在のウィンドウだけを残します。
2. `Space` → `s` → `v` の順に押すと、新しいウィンドウが右に開きます。`Space` → `h` で左に、`Space` → `l` で右に移動します。もう一度 `:only` を実行します。
3. `/nvim_create_autocmd` で自動コマンドを検索します。Lua のブロックは最初から展開されています。ブロックの先頭行で `zc` を押して 1 行に折りたたみ、`zo` で再び展開します。
4. `:set splitbelow? splitright? foldmethod? foldexpr? foldlevel?` を実行します。`splitbelow`、`splitright`、`foldmethod=expr`、`foldexpr=v:lua.vim.treesitter.foldexpr()`、`foldlevel=99` が表示されることを確認します。
5. `:q` で Neovim を終了します。

## ショートカットで分割できないとき

`Esc` を押してから `:belowright split` と入力し、`Enter` を押すと下に分割できます。右に分割するコマンドは `:belowright vsplit` です。分割したウィンドウの移動には `Ctrl-w` に続けて `h`、`j`、`k`、`l` が使えます。

`Space` → `s` → `s` が反応しない場合は、`:verbose nmap <Space>ss` を実行します。`<Cmd>split<CR>` が表示されれば、ショートカットは登録されています。マッピングがないと表示されたら、`:echo $MYVIMRC` で読み込まれた設定ファイルを確認します。

## 折りたためないとき

`zc` を押して折りたたみがないと表示されたら、`:set filetype?` で `filetype=lua` と表示されることを確認します。次に、自動コマンドの先頭行で `:echo foldlevel(line('.'))` を実行し、結果が 1 以上か確認します。
