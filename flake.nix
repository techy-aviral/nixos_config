{
	inputs = {
		nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
		dux-greeter.url = "github:duxlabs-dev/dux-greeter";
		helium.url = "github:tomsch/helium-nix";
	
	};

			outputs = { self, nixpkgs, dux-greeter, helium, ... }@inputs: {
  nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    specialArgs = { inherit inputs; };
    modules = [
      ./configuration.nix
      ./hardware-configuration.nix
      dux-greeter.nixosModules.default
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
