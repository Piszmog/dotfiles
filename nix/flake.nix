{
  description = "Pro Darwin system flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    nix-homebrew.inputs.brew-src.follows = "brew-src";

    brew-src = {
      url = "github:Homebrew/brew";
      flake = false;
    };
  };

  outputs =
    inputs@{
      self,
      nix-darwin,
      nixpkgs,
      nix-homebrew,
      ...
    }:
    let
      username = "randell";

      configuration = { pkgs, lib, ... }: {
        nixpkgs.config.allowUnfreePredicate =
          pkg:
          builtins.elem (lib.getName pkg) [
            "discord"
            "obsidian"
          ];

        # List packages installed in system profile. To search by name, run:
        environment.systemPackages = [
          pkgs.age
          pkgs.alacritty
          pkgs.delve
          pkgs.discord
          pkgs.esphome
          pkgs.exiftool
          pkgs.fd
          pkgs.ffmpeg
          pkgs.gh
          pkgs.ghostty-bin
          pkgs.glow
          pkgs.go
          pkgs.go-migrate
          pkgs.golangci-lint
          pkgs.goreleaser
          pkgs.jq
          pkgs.just
          pkgs.k6
          pkgs.lazygit
          pkgs.libwebp
          pkgs.neovim
          pkgs.nim
          pkgs.nodejs_24
          pkgs.nph
          pkgs.obsidian
          pkgs.odin
          pkgs.ollama
          pkgs.pnpm
          pkgs.python313
          pkgs.python313Packages.pip
          pkgs.ripgrep
          pkgs.scroll-reverser
          pkgs.shellcheck
          pkgs.sqlc
          pkgs.sqlite
          pkgs.sqlitebrowser
          pkgs.starship
          pkgs.tailwindcss_4
          pkgs.tea
          pkgs.tree
          pkgs.tree-sitter
          pkgs.turso-cli
          pkgs.uv
          pkgs.wget
          pkgs.zig
        ];

        fonts.packages = [ pkgs.monaspace ];

        homebrew = {
          enable = true;
          brews = [
            "bend"
            "cliclick"
            "piszmog/tools/gtpm"
            "piszmog/tools/lopper"
          ];
          casks = [
            "anomalyco/tap/hex"
            "firefox"
            "orbstack"
            "pallotron-yubiswitch"
            "via"
          ];
          onActivation.cleanup = "uninstall";
          onActivation.autoUpdate = true;
          onActivation.upgrade = true;
        };

        system.primaryUser = username;
        launchd.user.envVariables = {
          PI_CODING_AGENT_DIR = "/Users/${username}/.config/pi";
          CLAUDE_CONFIG_DIR = "/Users/${username}/.config/claude";
        };

        system.defaults = {
          dock.autohide = true;
          dock.persistent-apps = [
            "/Applications/Brave Browser.app"
            "/Applications/Rex.app"
          ];
          finder.FXPreferredViewStyle = "clmv";
          loginwindow.GuestEnabled = false;
          NSGlobalDomain.AppleICUForce24HourTime = true;
          NSGlobalDomain.AppleInterfaceStyle = "Dark";
        };

        # Necessary for using flakes on this system.
        nix.settings.experimental-features = [
          "nix-command"
          "flakes"
        ];

        # Allow the primary user to override daemon settings without sudo.
        nix.settings.trusted-users = [ username ];

        # Keep the switch clonable from a git worktree without warnings.
        nix.settings.warn-dirty = false;

        # Store maintenance.
        nix.gc.automatic = true;
        nix.gc.options = "--delete-older-than 30d";
        nix.optimise.automatic = true;

        # Create /etc/zshrc that loads the nix-darwin environment.
        programs.fish.enable = true;

        # Set Git commit hash for darwin-version.
        system.configurationRevision = self.rev or self.dirtyRev or null;

        # Used for backwards compatibility, please read the changelog before changing.
        # $ darwin-rebuild changelog
        system.stateVersion = 7;

        # The platform the configuration will be used on.
        nixpkgs.hostPlatform = "aarch64-darwin";
      };
    in
    {
      # Build darwin flake using:
      # $ darwin-rebuild build --flake .#pro
      darwinConfigurations."pro" = nix-darwin.lib.darwinSystem {
        modules = [
          configuration
          nix-homebrew.darwinModules.nix-homebrew
          {
            nix-homebrew = {
              enable = true;
              enableRosetta = false;
              user = username;
            };
          }
        ];
      };

      formatter.aarch64-darwin = nixpkgs.legacyPackages.aarch64-darwin.nixfmt;
    };
}
