# Nix Desktop Apps

A flake exposing ten desktop applications for x86_64-linux. The package sources are official upstream releases or source repositories; no AUR recipes are used.

## Packages

- appflowy
- bitwarden-desktop (Bitwarden)
- distroshelf
- ferdium
- jupyterlab-desktop
- obsidian
- onlyoffice-desktopeditors
- podman-desktop
- ticktick
- zcode (Z.AI)

Seven packages use Nixpkgs nixos-unstable definitions, which fetch from the respective official upstream sources. JupyterLab Desktop, Podman Desktop, and ZCode use their official Linux x86_64 downloads directly. The flake allows unfree packages for applications that require it.

## Use from another flake

Add this repository as an input and select a package. Replace OWNER with the GitHub account that owns this repository.

    inputs.nix-desktop-apps.url = "github:OWNER/nix-desktop-apps";

    environment.systemPackages = [
      inputs.nix-desktop-apps.packages.x86_64-linux.obsidian
    ];

Package outputs are available as packages.x86_64-linux.<name>.

## Automatic updates

GitHub Actions runs daily at 08:00 UTC and supports manual dispatch. Independent jobs refresh the nixos-unstable input and check the latest stable JupyterLab Desktop, Podman Desktop, and ZCode GitHub releases. Each job evaluates its changes and builds changed package derivations before opening or refreshing its own pull request.

Nixpkgs-backed package versions follow nixos-unstable, so their updates depend on Nixpkgs incorporating upstream releases. The custom JupyterLab Desktop, Podman Desktop, and ZCode packages are checked against their official upstream release tags directly.

Enable **Allow GitHub Actions to create and approve pull requests** in the repository's Actions settings so the updater can open pull requests.
