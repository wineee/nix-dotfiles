{
  description = "Home Manager configuration for Me QwQ";

  inputs = {
    nixpkgs.url = "nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-utils.url = "github:numtide/flake-utils";
    system-manager = {
      url = "github:numtide/system-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-system-graphics = {
      url = "github:soupglasses/nix-system-graphics";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rew = {
      url = "github:wineee/nur-packages";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      flake-utils,
      system-manager,
      nix-system-graphics,
      rew,
      ...
    }@inputs:
    let
      username = let u = builtins.getEnv "USER"; in if u == "" then "rewine" else u;
      # 家目录按实际环境推导（本 flake 已用 --impure，getEnv 可用）。
      # 不能假设它等于 /home/$USER：这台 UOS 上 passwd 里 ut004971 的家目录是
      # /home/ut004971@uos，用 /home/$USER 会导致 home-manager 激活时的
      # sanity check（checkPathEq HOME）直接把 switch 中断。
      homeDirectory =
        let
          h = builtins.getEnv "HOME";
        in
        if h == "" then "/home/${username}" else h;
    in

    flake-utils.lib.eachDefaultSystemPassThrough (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };
      in
      {
        homeConfigurations.${username} = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          modules = [ ./home.nix ];
          extraSpecialArgs = { inherit inputs username homeDirectory system; };
        };

        apps.${system} = {
          home = {
            type = "app";
            program = toString (pkgs.writeShellScript "hm-switch" ''
              exec ${home-manager.packages.${system}.home-manager}/bin/home-manager switch --flake . --impure "$@"
            '');
          };
          system = {
            type = "app";
            program = toString (pkgs.writeShellScript "sys-switch" ''
              exec sudo ${system-manager.packages.${system}.default}/bin/system-manager switch --flake . "$@"
            '');
          };
        };

        systemConfigs.default = system-manager.lib.makeSystemConfig {
          modules = [
            nix-system-graphics.systemModules.default
            ./system.nix
          ];
          specialArgs = { inherit inputs system; };
        };
      }
    );
}
