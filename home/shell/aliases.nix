# Shared by zsh and bash. Shell functions are in ./functions.sh.
{
  # confirm before overwriting or deleting
  cp = "cp -i";
  mv = "mv -i";
  rm = "rm -i";

  df = "df -h";
  free = "free -m";
  la = "ls -alh --color=auto";
  nh = "nohup";
  ssh = "TERM=xterm-color ssh";
  j = "just";

  g = "git";
  gs = "git status";
  gitu = "git add . && git commit && git push";
  # cd to the root of the current git repo
  cdgr = ''cd "$(git root)"'';
}
