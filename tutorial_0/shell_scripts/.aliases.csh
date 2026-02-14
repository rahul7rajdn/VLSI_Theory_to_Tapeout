### Example aliases ###
# add more as you see fit

# tool setup
alias dc_shell 'dc_shell -topo'
alias dve    'dve -full64'

# navigation
alias .      'pwd'
alias ..     'cd ..'
alias ...    'cd ../..' 

# list
alias lh     'ls -haltr'
alias ll     'ls -l --color=auto'
alias lla    'ls -al --color=auto'
alias l      'll --color=auto' 

# search
alias grpe   'grep'
alias gr     'grep --color -rn . -e ' # gr "ATB" --include=\*.blk 

# view
alias m      'more'
alias o      'less' 

# edit
alias g      'gvim'
alias gd     'gvim -d' 

# misc
alias now    'date +"%Y_%m_%d_%H_%M_%S"'
alias h      'history'
