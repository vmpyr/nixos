{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  wrapGAppsHook3,
  makeWrapper,
  webkitgtk_4_1,
  gtk3,
  cairo,
  gdk-pixbuf,
  libsoup_3,
  glib,
  glib-networking,
  openssl,
  dbus,
  alsa-lib,
  libayatana-appindicator,
}:

# Updating instructions:
#   1. Set `version` below to the new release.
#   2. Get the new hash:
#        nix store prefetch-file https://github.com/grapedjuice/ytm-rs/releases/download/v<version>/ytm-rs_<version>_amd64.deb
#   3. sudo nixos-rebuild switch --flake .#aragorn
stdenv.mkDerivation rec {
  pname = "ytm-rs";
  version = "0.4.0";

  src = fetchurl {
    url = "https://github.com/grapedjuice/ytm-rs/releases/download/v${version}/ytm-rs_${version}_amd64.deb";
    hash = "sha256-NoqtuGjLSWwGBqv/k5rp6woA7k1S7JLpp9zXbRQTyYk=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    wrapGAppsHook3
    makeWrapper
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    webkitgtk_4_1
    gtk3
    cairo
    gdk-pixbuf
    libsoup_3
    glib
    glib-networking
    openssl
    dbus
    alsa-lib
    libayatana-appindicator
  ];

  unpackCmd = "dpkg-deb -x $curSrc source";

  dontWrapGApps = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -r usr/lib usr/share $out/
    runHook postInstall
  '';

  postFixup = ''
    makeWrapper $out/lib/ytm-rs/ytm-rs $out/bin/ytm-rs \
      "''${gappsWrapperArgs[@]}" \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ libayatana-appindicator ]}
  '';

  meta = {
    description = "Native YouTube Music client";
    homepage = "https://github.com/grapedjuice/ytm-rs";
    license = lib.licenses.gpl3Only;
    platforms = [ "x86_64-linux" ];
    mainProgram = "ytm-rs";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
