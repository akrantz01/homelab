{
  dotnetCorePackages,
  fetchzip,
  lib,
  makeWrapper,
  stdenvNoCC,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "rdtclient";
  version = "2.0.150";

  src = fetchzip {
    url = "https://github.com/rogerfar/rdt-client/releases/download/v${finalAttrs.version}/RealDebridClient.zip";
    hash = "sha256-rtZoePVLtcQwz6senmB+3GMu9k2jOmvrm2NKauw5Pog=";
    stripRoot = false;
  };

  nativeBuildInputs = [makeWrapper];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/rdtclient $out/bin
    cp -r . $out/lib/rdtclient

    makeWrapper ${dotnetCorePackages.aspnetcore_11_0}/bin/dotnet $out/bin/rdtclient \
      --add-flags "$out/lib/rdtclient/RdtClient.Web.dll"

    runHook postInstall
  '';

  meta = {
    description = "Download client that integrates debrid providers with Servarr applications";
    homepage = "https://github.com/rogerfar/rdt-client";
    license = lib.licenses.mit;
    mainProgram = "rdtclient";
    platforms = lib.platforms.linux;
  };
})
