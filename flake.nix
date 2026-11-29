{
  description = "Official-source desktop applications for x86_64-linux";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = {nixpkgs, ...}: let
    system = "x86_64-linux";
    pkgs = import nixpkgs {
      inherit system;
      config.allowUnfree = true;
    };
  in {
    devShells.${system}.update = pkgs.mkShell {
      packages = [pkgs.nix-update];
    };

    packages.${system} = {
      inherit
        (pkgs)
        appflowy
        bitwarden-desktop
        distroshelf
        ferdium
        obsidian
        onlyoffice-desktopeditors
        ticktick
        ;

      jupyterlab-desktop = pkgs.callPackage ./packages/jupyterlab-desktop.nix {};
      podman-desktop = pkgs.callPackage ./packages/podman-desktop.nix {};
      zcode = pkgs.callPackage ./packages/zcode.nix {};
    };
  };
}
