{ lib
, stdenv
, fetchurl
, makeWrapper
, alsa-lib
, at-spi2-atk
, at-spi2-core
, atk
, cairo
, cups
, curl
, dbus
, glib
, gtk3
, libgbm
, libxkbcommon
, nspr
, nss
, pango
, systemd
, vulkan-loader
, libx11
, libxcb
, libxcomposite
, libxdamage
, libxext
, libxfixes
, libxrandr
, libxscrnsaver
, libxtst
, cacert
, liberation_ttf
, wget
, xdg-utils
, libappindicator-gtk3
, libsecret
, libnotify
, libdrm
, libva
, gsettings-desktop-schemas
, libglvnd
, psmisc
, libpulseaudio
, patchelf
, qt6
, addDriverRunpath
, ru-region ? false
}:

stdenv.mkDerivation rec {
  pname = "bitrix24";
  version = "24.0.38.92";

  src = fetchurl (
    if ru-region then {
      url = "https://repos.1c-bitrix.ru/b24/bitrix24_desktop_ru.deb";
      sha256 = "sha256-pjhWhPKba74s10XUIV0BMuYFGDJJVeJqpOa8D6SjyPI=";
    } else {
      url = "https://dl.bitrix24.com/b24/bitrix24_desktop.deb";
      sha256 = "sha256-psWAE+gCPEZ2LmvBkTdd0WFkej/q4FcRmfF0frbTsPo=";
    });

  unpackPhase = ''
    runHook preUnpack
    ar vx $src
    tar -xvf data.tar.*
    runHook postUnpack
  '';

  nativeBuildInputs = [
    makeWrapper
    patchelf
    qt6.wrapQtAppsHook
    addDriverRunpath
  ];

  buildInputs = [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    cairo
    cups
    curl
    dbus
    glib
    gtk3
    libgbm
    libxkbcommon
    nspr
    nss
    pango
    systemd
    vulkan-loader
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxrandr
    libxscrnsaver
    libxtst
    cacert
    liberation_ttf
    wget
    xdg-utils
    libappindicator-gtk3
    libsecret
    libnotify
    libdrm
    libva
    gsettings-desktop-schemas
    libglvnd
    psmisc
    libpulseaudio
    qt6.qtbase
    qt6.qtwayland
  ];

  libPath = lib.makeLibraryPath buildInputs + ":$out/opt/Bitrix24";
  runtimeDependencies = [ libglvnd ];

  buildPhase = ''
    runHook preBuild
    echo "Patching Bitrix24 binaries"

    for f in Bitrix24 Bitrix24-web BDisk chrome_crashpad_handler bxgd; do
      if [ -f "opt/Bitrix24/$f" ]; then
        patchelf \
          --set-interpreter "$(cat $NIX_CC/nix-support/dynamic-linker)" \
          --set-rpath "${libPath}" \
          "opt/Bitrix24/$f"
      fi
    done

    find opt/Bitrix24 -name '*.so*' -type f | while read -r lib; do
      patchelf --set-rpath "${libPath}" "$lib"
    done

    runHook postBuild
  '';

  dontPatchELF = true;
  dontWrapQtApps = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -r opt $out/

    mkdir -p $out/bin
    ln -s $out/opt/Bitrix24/Bitrix24     $out/bin/Bitrix24
    ln -s $out/opt/Bitrix24/Bitrix24-web $out/bin/Bitrix24-web
    ln -s $out/opt/Bitrix24/Bitrix24     $out/bin/bitrix24
    ln -s $out/opt/Bitrix24/bxgd         $out/bin/bxgd
    ln -s $out/opt/Bitrix24/BDisk        $out/bin/BDisk

    if [ -d usr/share ]; then
      mkdir -p $out/share
      cp -r usr/share/* $out/share/
    fi

    substituteInPlace $out/share/applications/*.desktop \
      --replace-fail /opt/Bitrix24/ "" \
      --replace-fail "Path=/opt/Bitrix24" ""

    rm $out/opt/Bitrix24/libvulkan.so.1
    ln -s "${lib.getLib vulkan-loader}/lib/libvulkan.so.1" $out/opt/Bitrix24/libvulkan.so.1

    runHook postInstall
  '';

  postFixup = ''
    for b in $out/bin/*; do
      wrapProgram $b \
        --prefix PATH : ${lib.makeBinPath [ psmisc ]} \
        --prefix XDG_DATA_DIRS : ${addDriverRunpath.driverLink}/share:${gsettings-desktop-schemas}/share/gsettings-schemas/${gsettings-desktop-schemas.name} \
        --prefix LD_LIBRARY_PATH : ${libPath} \
        ''${qtWrapperArgs[@]}
    done
  '';

  meta = with lib; {
    description = "Bitrix24 unified workspace app (CRM, comms, tasks, and more)";
    homepage = "https://www.bitrix24.com/apps/desktop.php";
    license = licenses.unfree;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with sourceTypes; [ binaryNativeCode ];
    mainProgram = "Bitrix24";
  };
}
