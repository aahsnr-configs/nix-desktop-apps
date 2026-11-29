{
  lib,
  fetchzip,
  buildFHSEnv,
  makeDesktopItem,
}: let
  version = "1.31.0";

  src = fetchzip {
    url = "https://github.com/podman-desktop/podman-desktop/releases/download/v${version}/podman-desktop-${version}-x64.tar.gz";
    hash = "sha256-mAWHHEpeQSSxvAp6fkEcKBQhR1Gp3HBU2Qit2e1AWqg=";
  };

  desktopItem = makeDesktopItem {
    name = "podman-desktop";
    desktopName = "Podman Desktop";
    genericName = "Container Management";
    exec = "podman-desktop %U";
    icon = "podman-desktop";
    categories = ["Development"];
  };
in
  buildFHSEnv {
    pname = "podman-desktop";
    inherit version;

    passthru.src = src;

    targetPkgs = pkgs:
      with pkgs; [
        alsa-lib
        at-spi2-atk
        at-spi2-core
        atk
        cairo
        cups
        dbus
        expat
        fontconfig
        freetype
        gcc-unwrapped.lib
        glib
        gtk3
        libGL
        libdrm
        libgbm
        libnotify
        libsecret
        libxkbcommon
        nspr
        nss
        pango
        podman
        stdenv.cc.cc.lib
        systemdLibs
        wayland
        libx11
        libxcomposite
        libxcursor
        libxdamage
        libxext
        libxfixes
        libxi
        libxrandr
        libxrender
        libxscrnsaver
        libxtst
        libxcb
      ];

    runScript = "/opt/podman-desktop/podman-desktop";

    extraBuildCommands = ''
      test -x ${src}/podman-desktop
      mkdir -p "$out/opt/podman-desktop"
      cp -a ${src}/. "$out/opt/podman-desktop/"
    '';

    extraInstallCommands = ''
      mkdir -p "$out/share/applications"
      cp -r ${desktopItem}/share/applications/. "$out/share/applications/"
    '';

    meta = {
      description = "Graphical tool for developing on containers and Kubernetes";
      homepage = "https://podman-desktop.io";
      changelog = "https://github.com/podman-desktop/podman-desktop/releases/tag/v${version}";
      license = lib.licenses.asl20;
      mainProgram = "podman-desktop";
      platforms = ["x86_64-linux"];
      sourceProvenance = with lib.sourceTypes; [binaryNativeCode];
    };
  }
