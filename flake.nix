{
  description = "Ben's Nix configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  # Layout:
  #   home/     home-manager modules: dotfiles and user programs, every OS
  #   darwin/   nix-darwin modules: system settings shared by every Mac
  #   hosts/    optional, one file per machine that differs from the defaults
  outputs =
    {
      nixpkgs,
      home-manager,
      nix-darwin,
      ...
    }:
    let
      # macOS with nix-darwin: manages the system and runs home-manager for
      # `user`. `name` is the key in darwinConfigurations.
      mkDarwin =
        name:
        {
          user,
          host ? { },
        }:
        nix-darwin.lib.darwinSystem {
          specialArgs = { inherit user; };
          modules = [
            ./darwin
            host
            home-manager.darwinModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                # Rename files that are in the way (e.g. old dotbot links)
                # instead of refusing to switch.
                backupFileExtension = "before-home-manager";
                users.${user}.imports = [
                  ./home
                  (
                    { config, ... }:
                    {
                      dotfiles.rebuild.command = "sudo /run/current-system/sw/bin/darwin-rebuild switch --flake '${config.dotfiles.path}#${name}'";
                    }
                  )
                ];
              };
            }
          ];
        };

      # home-manager on its own: Linux (not NixOS), or a Mac without
      # nix-darwin. Uses the same ./home modules.
      mkHome =
        name:
        {
          system,
          user,
          homeDirectory,
          host ? { },
        }:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          modules = [
            ./home
            host
            (
              { config, ... }:
              {
                dotfiles.rebuild.command = "home-manager switch --flake '${config.dotfiles.path}#${name}' --impure";
              }
            )
            {
              home.username = user;
              home.homeDirectory = homeDirectory;
              # Lets GPU apps (Ghostty) find the distro's graphics drivers.
              targets.genericLinux.enable = pkgs.lib.mkDefault pkgs.stdenv.hostPlatform.isLinux;
              # Where a multi-user install keeps `nix` itself. home-manager's
              # Linux setup only adds ~/.nix-profile/bin, so without this the
              # `nix` command depends on the distro's shell files loading Nix.
              home.sessionPath = pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
                "/nix/var/nix/profiles/default/bin"
              ];
            }
          ];
        };

      # Reading the environment needs --impure; say so instead of failing
      # with a confusing error.
      impure =
        value:
        if value == "" || value == null then
          throw "this configuration reads the current machine; run it with --impure"
        else
          value;
    in
    {
      # After the first switch, every machine has a `nix-rebuild` command that
      # applies the right configuration (see home/nix-rebuild.nix).

      # Any machine, no setup: takes the platform, user and home directory
      # from wherever it runs. First time:
      #   nix run home-manager/master -- switch --flake github:bkettle/dotfiles#default --impure
      homeConfigurations.default = mkHome "default" {
        system = impure (builtins.currentSystem or null);
        user = impure (builtins.getEnv "USER");
        homeDirectory = impure (builtins.getEnv "HOME");
      };

      # Macs managed by nix-darwin. First time, name the one to apply:
      #   sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake "$HOME/.dotfiles#work-mac"
      # `host` is optional: a file in ./hosts with what that Mac does differently.
      darwinConfigurations = builtins.mapAttrs mkDarwin {
        work-mac = {
          user = "ben.kettle";
        };
        personal-mac = {
          user = "ben";
          host = ./hosts/personal-mac.nix;
        };
      };
    };
}
