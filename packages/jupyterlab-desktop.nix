{
  lib,
  stdenvNoCC,
  fetchurl,
  dpkg,
  buildFHSEnv,
  makeDesktopItem,
}: let
  version = "4.6.3-1";

  deb = stdenvNoCC.mkDerivation {
    pname = "jupyterlab-desktop-deb";
    inherit version;

    src = fetchurl {
      url = "https://github.com/jupyterlab/jupyterlab-desktop/releases/download/v${version}/JupyterLab-Setup-Debian-x64.deb";
      hash = "sha256-RHIQ/oEoq0+i15Kuwx+7jggMSr2s10+HZmFG/UExN4o=";
    };

    nativeBuildInputs = [dpkg];
    dontUnpack = true;

    installPhase = ''
      runHook preInstall
      dpkg-deb --extract "$src" "$out"
      runHook postInstall
    '';
  };

  desktopItem = makeDesktopItem {
    name = "jupyterlab-desktop";
    desktopName = "JupyterLab Desktop";
    comment = "JupyterLab Desktop application";
    exec = "jupyterlab-desktop %U";
    icon = "jupyterlab";
    categories = ["Development" "Science"];
  };
in
  buildFHSEnv {
    pname = "jupyterlab-desktop";
    inherit version;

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

    passthru.src = deb.src;

    runScript = "/opt/JupyterLab/jupyterlab-desktop";

    extraBuildCommands = ''
      test -x ${deb}/opt/JupyterLab/jupyterlab-desktop
      mkdir -p "$out/opt"
      ln -s ${deb}/opt/JupyterLab "$out/opt/JupyterLab"
    '';

    extraInstallCommands = ''
      mkdir -p "$out/share/applications"
      cp -r ${desktopItem}/share/applications/. "$out/share/applications/"
      if [ -d ${deb}/usr/share/icons ]; then
        ln -s ${deb}/usr/share/icons "$out/share/icons"
      fi
    '';

    meta = {
      description = "JupyterLab desktop application with its bundled Python environment";
      homepage = "https://github.com/jupyterlab/jupyterlab-desktop";
      license = lib.licenses.bsd3;
      mainProgram = "jupyterlab-desktop";
      platforms = ["x86_64-linux"];
      sourceProvenance = with lib.sourceTypes; [binaryNativeCode];
    };
  }
