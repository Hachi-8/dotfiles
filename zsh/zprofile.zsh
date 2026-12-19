if [ -f $HOME/.zprofile_local ]; then
  source $HOME/.zprofile_local
fi

# go install・composer global で入れたコマンド(無い PC では何もしない)
export GOPATH=$HOME/go
export PATH=$PATH:$GOPATH/bin
export PATH=$PATH:$HOME/bin
export PATH=$PATH:$HOME/.config/composer/vendor/bin

# Added by OrbStack: command-line tools and integration
# This won't be added again if you remove it.
source ~/.orbstack/shell/init.zsh 2>/dev/null || :
