{ lib
, stdenvNoCC
, fetchurl
, makeWrapper
, jre_headless
, networkmanager
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "captive-portal-auto-login";
  version = "301-2abe06b-20261018";

  src = fetchurl {
    url = "https://github.com/binarynoise/CaptivePortalAutoLogin/releases/download/${finalAttrs.version}/linux-shadow.jar";
    hash = "sha256-rpVZajp1UrhH8BWzWznLJh+kGutG+BMF7j2uh+My+44=";
  };

  nativeBuildInputs = [ makeWrapper ];

  dontUnpack = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm444 "$src" "$out/share/java/captive-portal-auto-login.jar"
    makeWrapper ${jre_headless}/bin/java "$out/bin/captive-portal-auto-login" \
      --prefix PATH : ${lib.makeBinPath [ networkmanager ]} \
      --add-flags "-jar $out/share/java/captive-portal-auto-login.jar"
    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    "$out/bin/captive-portal-auto-login" --help
    runHook postInstallCheck
  '';

  meta = {
    description = "Automatically solve supported captive portals";
    homepage = "https://github.com/binarynoise/CaptivePortalAutoLogin";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryBytecode ];
    platforms = lib.platforms.linux;
    mainProgram = "captive-portal-auto-login";
  };
})
