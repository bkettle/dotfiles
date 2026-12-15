{ ... }:
{
  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "Ben Kettle";
        email = "theyellowtoaster@gmail.com";
        useConfigOnly = true;
      };

      alias = {
        s = "status";
        st = "status -sb";
        sta = "status";
        p = "pull";
        pulp = "pull -j16"; # pull and fetch submodules in parallel
        pullrb = "pull --rebase";
        c = "commit";
        co = "checkout";
        cob = "checkout -b";
        sh = "stash";
        root = "rev-parse --show-toplevel"; # used by the `cdgr` shell alias

        lol = "log --graph --all --oneline --color";
        lolmine = "log --graph --oneline --color";
        gr = "log --graph --format=line";
        gra = "log --graph --format=line --all";

        update-submodules = "submodule update --init --recursive";
        upgrade-submodules = "submodule update --init --remote";
      };

      pretty = {
        line = "%C(auto)%h %<|(60,trunc)%s  %C(green)%ad %C(magenta)<%ae>%C(auto)%d";
        detail = "%C(auto)%h %s%n  %C(yellow)by %C(blue)%an %C(magenta)<%ae> [%G?] %C(green)%ad%n %C(auto)%d%n";
      };

      init.defaultBranch = "main";
      submodule.recurse = true;
      credential.helper = "store";
      push = {
        default = "upstream";
        autoSetupRemote = true;
      };
    };

    ignores = [
      "Justfile"
      "**/.claude/settings.local.json"
    ];

    # Machine-specific settings (e.g. a work email) that aren't version
    # controlled. home-manager puts includes last, so this file wins.
    includes = [ { path = "~/.gitconfig_local"; } ];
  };
}
