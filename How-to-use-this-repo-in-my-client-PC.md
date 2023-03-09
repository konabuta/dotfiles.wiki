## What to manage
- fish
- nvim
- tmux
- git

## Installation steps
1. Create directory `dotfiles` under my home directory.
```shell
cd ~
mkdir dotfiles
cd dotfiles
gti init
```

2. Create symbolic link
If I have a (original) file `~/.config/nvim/init.lua`, copy this file under `~/dotfiles/`, delete this original file, and create symbolic link like the following command.

```shell
cd ~
cp ~/.config/nvim/init.lua` ~/dotfiles/.config/nvim/init.lua
rm ~/.config/nvim/init.lua
cd ~
ln -s ~/dotfiles/.config/nvim/init.lua ~/.config/nvim/init.lua
```



## Reference
- https://qiita.com/yutkat/items/c6c7584d9795799ee164
- https://qiita.com/ganyariya/items/d9adffc6535dfca6784b
- https://www.atlassian.com/git/tutorials/dotfiles