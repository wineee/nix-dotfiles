{
  inputs,
  config,
  pkgs,
  username,
  ...
}:

let
  makeQtPluginPathArgs = plugins:
    "--prefix QT_PLUGIN_PATH : \"${builtins.concatStringsSep ":" (builtins.map (p: "${p}/lib/qt-6/plugins") plugins)}\"";

  wrapQtApps = apps: wrapArgs:
    builtins.map (app:
      pkgs.symlinkJoin {
        name = "${app.pname or app.name}-wrapped";
        paths = [ app ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          if [ -d $out/bin ]; then
            for p in $out/bin/*; do
              if [ -f "$p" ] || [ -L "$p" ]; then
                wrapProgram "$p" \
                  ${wrapArgs}
              fi
            done
          fi
        '';
      }
    ) apps;
in
{
  home.username = username;
  home.homeDirectory = "/home/${username}";

  home.packages =
    with pkgs;
    [
      jetbrains-mono
      nerd-fonts.jetbrains-mono
      fira-code-symbols

      patchelf
      just
      lnav
      gh
      trzsz-ssh
      binsider

      # cli (from system)
      neovim
      fastfetch
      htop
      ugrep
      ripgrep
      yazi
      fd
      libtree
      tldr
      duf
      ncdu
      pstree
      cloc
      eza
      systemctl-tui
      apitrace
      uftrace

      # wayland (from system)
      grim
      hyprpicker
      wl-clipboard
      lswt
      wlrctl

      # dev
      nodejs
      nil
      neocmakelsp
      hugo
      rustup
      go
      bun
      goreleaser
      dotnet-sdk_10
      dotnet-runtime_10
      android-tools


      #debian-devscripts
      kiro
      #code-cursor
      codex
      #claude-code
      opencode
      pi-coding-agent
      (inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.omp)
      (inputs.deepseek-harness.packages.${pkgs.stdenv.hostPlatform.system}.default)
      
      # nix
      nix-index
      nix-update
      nix-du
      nix-tree
      comma
      nixfmt
      nixpkgs-review
      cachix
      (inputs.system-manager.packages.${system}.default)

      telegram-desktop
      #dms-shell
      ghostty
      contour
      pineapple-pictures
      vlc
      fractal

      labwc
      kdePackages.kwin
    ]
    ++ (wrapQtApps
      (with pkgs; [
        kdePackages.konsole
        kdePackages.kate
      ])
      (makeQtPluginPathArgs (with pkgs; [
        kdePackages.breeze
        kdePackages.fcitx5-qt
      ]))
    )
    ++ (with inputs.rew.packages.${pkgs.stdenv.hostPlatform.system}; [
      wayland-debug
      #wldbg
      #xcursor-viewer
      #wlhax
      #git-commit-helper
    ]);

  fonts.fontconfig.enable = true; # Allow fontconfig to discover fonts in home.packages
  programs.fish.enable = true;

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "rewine";
        email = "luhongxu@deepin.org";
      };
      alias = {
        co = "checkout";
        ci = "commit";
        cia = "commit --amend";
        s = "status";
        st = "status";
        b = "branch";
        p = "pull --rebase";
        pu = "push";
        d = "diff";
      };
      init.defaultBranch = "main";
      push.autoSetupRemote = true;
      core.compression = 0;
      http.postBuffer = 1048576000;
      protocol."https".allow = "always";
      url."https://github.com/".insteadOf = [
        "gh:"
        "github:"
      ];
    };
    lfs.enable = false;
    #signing = {
    #  key = null; # gpg --full-generate-key
    #  signByDefault = true;
    #};
  };

  programs.delta = {
    enable = true;
    # Explicitly enable delta's git integration (automatic enablement is deprecated)
    enableGitIntegration = true;
  };

  programs.bat.enable = true;
  programs.fzf.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  home.sessionVariables = {
    EDITOR = "nvim";
  };

  home.sessionPath = [
    "$HOME/.cargo/bin"
  ];

  home.shellAliases = {
    g = "git";
    "..." = "cd ../..";
  };

  home.stateVersion = "26.05";

  programs.home-manager.enable = true;
}
