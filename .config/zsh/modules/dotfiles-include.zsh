# Include a file or folder under $HOME in the dotfiles repo at ~/.git and stage it
dotfiles-include() {
  emulate -L zsh
  setopt extended_glob

  local target=${1:a} ignore=$HOME/.gitignore pointer="gitdir: $HOME/.git"
  if [[ $# -ne 1 || ! -e $target || $target != $HOME/* ]]; then
    print -u2 "usage: dotfiles-include <file or folder in $HOME>"
    return 1
  fi

  local dir=$target
  [[ -d $target ]] || dir=${target:h}
  local repo=$(git -C $dir rev-parse --show-toplevel 2>/dev/null)
  if [[ -n $repo && $repo != $HOME ]]; then
    print -u2 "dotfiles-include: $target belongs to the repo in $repo"
    return 1
  fi

  # Git only looks inside a folder that is itself included, so include each
  # parent folder but ignore the rest of its contents.
  local name=${target#$HOME/} parent= part rest included=
  name=${name//(#m)[\[\]\\*?]/\\$MATCH}
  local -a lines=("${(@f)$(<$ignore)}") parts=("${(@s:/:)name}")
  for part in $parts[1,-2]; do
    parent+=/$part
    rest="$parent/*"
    if (( ! $lines[(Ie)!$parent] )); then
      lines+=("!$parent" "$rest")
    elif (( ! $lines[(Ie)$rest] )); then
      included=1
      break
    fi
  done
  if [[ -z $included ]]; then
    rest="/$name/*"
    (( $lines[(Ie)!/$name] )) || lines+=("!/$name")
    lines=("${(@)lines:#$rest}")
  fi
  print -rl -- "${(@)lines}" > $ignore

  # Editors and the prompt find the repo through a .git file in the folder. Stage
  # the files before adding it, or Git takes the folder for a separate repo.
  [[ -f $target/.git && $(<$target/.git) == $pointer ]] && rm $target/.git
  git -C $HOME add -- .gitignore $target || return
  if [[ -d $target && -n $(git -C $HOME ls-files -- $target) ]]; then
    while [[ $dir != $HOME && ! -e $dir/.git ]]; do dir=${dir:h}; done
    [[ $dir == $HOME ]] && print -r -- $pointer > $target/.git
  fi

  git -C $HOME status --short -- .gitignore $target
}
