{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    dux-greeter.url = "github:duxlabs-dev/dux-greeter";
    helium.url = "github:tomsch/helium-nix";

    dms = {
      url = "github:duxlabs-dev/dux-shell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mangowc = {
      url = "github:DreamMaoMao/mangowc";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, dux-greeter, dms, helium, mangowc, ... }@inputs: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };

      modules = [
        ./configuration.nix
        ./hardware-configuration.nix

        dms.nixosModules.dank-material-shell
        dux-greeter.nixosModules.default
        mangowc.nixosModules.mango

        ({ ... }: {
          programs.dms-greeter = {
            enable = true;
            compositor.name = "niri";
            configHome = "/home/aviral";
          };
        })
      ];
    };
  };
}
