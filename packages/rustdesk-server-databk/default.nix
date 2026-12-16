{
  lib,
  stdenv,
  fetchurl,
  unzip,
}:
let
  assets = {
    x86_64-linux = {
      arch = "amd64";
      hash = "sha256-mDz2sBfhzMvZxOFSOctmwcOP3tFmxRFKLydSVNcDT0M=";
    };
    aarch64-linux = {
      arch = "arm64v8";
      hash = "sha256-Wf+wBuJZHZTiUR8Tev5ABiK+aUY71jUV8Fvufs0iHJI=";
    };
  };
  asset =
    assets.${stdenv.hostPlatform.system} or (throw "unsupported system ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation rec {
  pname = "rustdesk-server-databk";
  version = "1.2.0";

  src = fetchurl {
    url = "https://github.com/databk/rustdesk-server/releases/download/${version}/rustdesk-server-linux-${asset.arch}.zip";
    inherit (asset) hash;
  };

  nativeBuildInputs = [ unzip ];
  sourceRoot = asset.arch;

  # Both release archives contain statically linked, already stripped ELFs
  # (no PT_INTERP or DT_NEEDED), unlike the nixpkgs source build.
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 -t "$out/bin" hbbs hbbr rustdesk-utils

    runHook postInstall
  '';

  doInstallCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;
  installCheckPhase = ''
    runHook preInstallCheck

    for program in hbbs hbbr; do
      reportedVersion=$("$out/bin/$program" --version)
      echo "$reportedVersion"
      test "$reportedVersion" = "$program ${version}"
    done

    runHook postInstallCheck
  '';

  meta = {
    description = "RustDesk server with integrated management API";
    homepage = "https://github.com/databk/rustdesk-server";
    changelog = "https://github.com/databk/rustdesk-server/releases/tag/${version}";
    license = lib.licenses.agpl3Only;
    platforms = builtins.attrNames assets;
    mainProgram = "hbbs";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [ ltrump ];
  };
}
