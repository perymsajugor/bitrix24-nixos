# Bitrix24 for NixOS

A Nix flake that packages the **Bitrix24 desktop client** for NixOS and other Nix-based systems.

> ⚠️ Unofficial. Not affiliated with Bitrix24. The client is proprietary, so `allowUnfree = true` is required.

Only `x86_64-linux` is supported — that's the only platform upstream ships.

## Outputs

- `packages.x86_64-linux.bitrix24` — international build
- `packages.x86_64-linux.bitrix24-ru` — Russian region build
- `packages.x86_64-linux.default` — alias for `bitrix24`
- `overlays.default` — adds `bitrix24` and `bitrix24-ru` to `pkgs`

## Quick start

```bash
# Run without installing
nix run github:perymsajugor/bitrix24-nixos
nix run github:perymsajugor/bitrix24-nixos#bitrix24-ru

# Install into your profile
nix profile install github:perymsajugor/bitrix24-nixos#bitrix24

# Build from a local checkout
nix build .#bitrix24 && ./result/bin/bitrix24
```

## Overlay usage (recommended)

The overlay exposes `pkgs.bitrix24` and `pkgs.bitrix24-ru` as if they were part of `nixpkgs`.

### NixOS

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    bitrix24-flake.url = "github:perymsajugor/bitrix24-nixos";
  };

  outputs = { self, nixpkgs, bitrix24-flake, ... }: {
    nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ({ pkgs, ... }: {
          nixpkgs.overlays = [ bitrix24-flake.overlays.default ];
          environment.systemPackages = with pkgs; [ bitrix24 ];
        })
      ];
    };
  };
}
```

After this, `pkgs.bitrix24` is available in any NixOS module.

### Home Manager

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    home-manager.url = "github:nix-community/home-manager";
    bitrix24-flake.url = "github:perymsajugor/bitrix24-nixos";
  };

  outputs = { self, nixpkgs, home-manager, bitrix24-flake, ... }: {
    homeConfigurations."user@host" = home-manager.lib.homeManagerConfiguration {
      pkgs = import nixpkgs {
        system = "x86_64-linux";
        config.allowUnfree = true;
        overlays = [ bitrix24-flake.overlays.default ];
      };
      modules = [
        { home.packages = with pkgs; [ bitrix24 ]; }
      ];
    };
  };
}
```

### Ad-hoc shell

```bash
nix shell --impure --expr '
  let
    flake = builtins.getFlake "github:perymsajugor/bitrix24-nixos";
    pkgs = import <nixpkgs> {
      overlays = [ flake.overlays.default ];
      config.allowUnfree = true;
    };
  in pkgs.bitrix24
'
```

## Notes

- `allowUnfree = true` is required — the client is proprietary.
- `bitrix24-ru` is selected via `ru-region = true` in `pkgs/bitrix24.nix`.

## License

Packaging code: MIT. The Bitrix24 client itself is proprietary and governed by its own terms.
