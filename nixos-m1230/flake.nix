{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    cachyos.url = "github:xddxdd/nix-cachyos-kernel";
    home.url = "github:nix-community/home-manager";
    home.inputs.nixpkgs.follows = "nixpkgs";
    drift.url = "github:malbiruk/driftwm";
    drift.inputs.nixpkgs.follows = "nixpkgs";
  };
  outputs = { nixpkgs, cachyos, home, drift, ... }: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./configuration.nix ./honor-magicbook.nix ./desktop.nix ./system.nix
        home.nixosModules.home-manager drift.nixosModules.default
        cachyos.nixosModules.cachyos-eac cachyos.nixosModules.epic-eac
        {
          nixpkgs.overlays = [ cachyos.overlays.pinned ];
          cachyos-eac.enable = true;
          cachyos-eac.enableBootloader = true;
          services.epic-eac.enable = true;
        }
      ];
    };
  };
}
