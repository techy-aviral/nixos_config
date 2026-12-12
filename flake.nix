
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    dux-greeter.url = "github:duxlabs-dev/dux-greeter";
    helium.url = "github:tomsch/helium-nix";

    mangowc = {
      url = "github:DreamMaoMao/mangowc";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, dux-greeter, helium, mangowc, ... }@inputs: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };

      modules = [
        ./configuration.nix
        ./hardware-configuration.nix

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

