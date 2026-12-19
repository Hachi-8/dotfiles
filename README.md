# dotfiles

macOS と WSL(Ubuntu など)で共通に使う設定。PC ごとにブランチは分けず、`main` だけを使う。

## Usage
1. このリポジトリを `~/dotfiles` に clone する
2. (仕事用 Mac など)非公開の `dotfiles-private` を `~/dotfiles-private` に clone し、使うまとまりの名前を `~/.dotfiles_profile` に書く(例: `echo work > ~/.dotfiles_profile`)
3. `./init.sh` を実行する
4. (macOS のみ)`brew bundle --file=~/dotfiles/Brewfile` でアプリを入れる

## OS ごとの違い
- `init.sh` が OS を見て出し分ける。AeroSpace・SketchyBar は macOS だけ
- WSL では、Windows 側の Alacritty に設定をコピーするか聞かれる

## PC ごとの設定
公開できないもの・その PC だけのものは、リポジトリに入れずに次のファイルに書く。あれば自動で読まれる。

- `~/.zprofile_local`, `~/.zshenv_local.zsh`, `~/.zshrc_local.zsh`: zsh
- `~/.alias_local`: エイリアス
- `~/.config/nvim/local.lua`: nvim(DB の接続先、Xdebug の設定など)
