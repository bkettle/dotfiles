# Shell functions shared by zsh and bash. Plain aliases go in ./aliases.nix.

# Create a directory and cd into it
mcd() {
  mkdir "${1}" && cd "${1}"
}

# git fuzzy checkout - from https://stackoverflow.com/questions/36513310/how-to-get-a-gits-branch-with-fuzzy-finder
gfc() {
  local branches branch
  branches=$(git branch -vv --sort=-committerdate) &&
  branch=$(echo "$branches" | fzf +m) &&
  git checkout $(echo "$branch" | awk '{print $1}' | sed "s/.* //")
}
