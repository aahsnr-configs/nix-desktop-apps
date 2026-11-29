{
  lib,
  stdenvNoCC,
  fetchurl,
  binutils,
  autoPatchelfHook,
  makeWrapper,
  copyDesktopItems,
  makeDesktopItem,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  atk,
  cairo,
  cups,
  dbus,
  expat,
  gcc-unwrapped,
  glib,
  gtk3,
  libx11,
  libxcb,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxrandr,
  libxkbcommon,
  libgbm,
  nspr,
  nss,
  pango,
  systemdLibs,
  libglvnd,
  vulkan-loader,
  libsecret,
  libnotify,
  libpulseaudio,
  libayatana-appindicator,
  libxcursor,
  pipewire,
  wayland,
  xdg-utils,
  adwaita-icon-theme,
  gsettings-desktop-schemas,
}: let
  version = "4.0.0";

  desktopItem = makeDesktopItem {
    name = "zcode";
    desktopName = "ZCode";
    genericName = "Agentic Development Environment";
    comment = "ZCode Desktop App";
    exec = "zcode %U";
    icon = "zcode";
    categories = ["Development"];
    startupWMClass = "zcode";
    mimeTypes = ["x-scheme-handler/zcode"];
  };
in
  stdenvNoCC.mkDerivation {
    pname = "zcode";
    inherit version;

    src = fetchurl {
      url = "https://cdn-zcode.z.ai/zcode/electron/releases/${version}/linux-x64/ZCode-${version}-linux-x64.deb";
      hash = "sha256-QC8O6g49+iPjF2UlrgjQ9BAc7WTdu+d8iK3ofFOrJWo=";
    };

    nativeBuildInputs = [
      binutils
      autoPatchelfHook
      copyDesktopItems
      makeWrapper
    ];

    buildInputs = [
      adwaita-icon-theme
      alsa-lib
      at-spi2-atk
      at-spi2-core
      atk
      cairo
      cups
      dbus
      expat
      gcc-unwrapped.lib
      glib
      gsettings-desktop-schemas
      gtk3
      libgbm
      libx11
      libxcb
      libxcomposite
      libxdamage
      libxext
      libxfixes
      libxrandr
      libxkbcommon
      nspr
      nss
      pango
      systemdLibs
    ];

    runtimeDependencies = [
      libayatana-appindicator
      libnotify
      libpulseaudio
      libsecret
      libxcursor
      pipewire
      wayland
    ];

    appendRunpaths = map (package: "${lib.getLib package}/lib") [
      libglvnd
      vulkan-loader
    ];

    desktopItems = [desktopItem];

    dontConfigure = true;
    dontBuild = true;
    sourceRoot = ".";

    unpackPhase = ''
      runHook preUnpack
      ${lib.getExe' binutils "ar"} x "$src"
      tar --extract --file=data.tar.xz
      runHook postUnpack
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p "$out/lib" "$out/bin" "$out/share/pixmaps"
      cp -a opt/ZCode "$out/lib/ZCode"
      cp -a usr/share/icons "$out/share/icons"
      ln -s "$out/share/icons/hicolor/512x512/apps/zcode.png" "$out/share/pixmaps/zcode.png"
      chmod +x "$out/lib/ZCode/zcode"

      makeWrapper "$out/lib/ZCode/zcode" "$out/bin/zcode" \
        --suffix PATH : "${lib.makeBinPath [xdg-utils]}" \
        --prefix XDG_DATA_DIRS : "$out/share:${adwaita-icon-theme}/share:${gsettings-desktop-schemas}/share"

      runHook postInstall
    '';

    meta = {
      description = "Agentic development environment by Z.ai";
      homepage = "https://zcode.z.ai";
      changelog = "https://zcode.z.ai/en/changelog";
      license = lib.licenses.unfree;
      mainProgram = "zcode";
      platforms = ["x86_64-linux"];
      sourceProvenance = with lib.sourceTypes; [binaryNativeCode];
    };
  }
