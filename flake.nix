{
  description = "Bitrix24 desktop client for NixOS";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in {
      packages.${system} = {
        bitrix24 = pkgs.callPackage ./pkgs/bitrix24.nix {};
        bitrix24-ru = pkgs.callPackage ./pkgs/bitrix24.nix { ru-region = true; };
        default = self.packages.${system}.bitrix24;
      };

      overlays.default = final: prev: {
        bitrix24 = self.packages.${final.stdenv.hostPlatform.system}.bitrix24;
        bitrix24-ru = self.packages.${final.stdenv.hostPlatform.system}.bitrix24-ru;
      };
    };
}
