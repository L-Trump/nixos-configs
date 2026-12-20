{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  python3,
}:
let
  platform = stdenv.hostPlatform;
  target =
    {
      x86_64-linux = {
        arch = "x64";
        backendHash = "sha256-ifHzJSA+BORvWVxH9Qow5+YQPo2PWdbRSbcNdY0Vv2I=";
        webHash = "sha256-Csv2VMeaBVPet63Ud3utn3pGahBAQcOoHZ2heXHigZc=";
      };
      aarch64-linux = {
        arch = "arm64";
        backendHash = "sha256-u0KVWILjga4lCrSLRZC5qar86CxkGw/fy4oY5WGfDNo=";
        webHash = "sha256-byqub3UIpp9xjGnzSojtok13z3mmJqzfMHjz3N/2EDc=";
      };
    }
    .${platform.system} or (throw "Unsupported rustdesk-console platform: ${platform.system}");
  # Both releases' update manifests declare mutual compatibility.
  webVersion = "1.10.0";
in
stdenv.mkDerivation rec {
  pname = "rustdesk-console";
  version = "1.15.0";

  src = fetchurl {
    url = "https://github.com/databk/rustdesk-console/releases/download/${version}/rustdesk-console-linux-${target.arch}.tar.gz";
    hash = target.backendHash;
  };
  webSrc = fetchurl {
    url = "https://github.com/databk/rustdesk-console-web/releases/download/${webVersion}/rustdesk-console-web-linux-${target.arch}.tar.gz";
    hash = target.webHash;
  };

  nativeBuildInputs = [
    autoPatchelfHook
    python3
  ];
  buildInputs = [ stdenv.cc.cc.lib ];

  sourceRoot = ".";
  dontBuild = true;
  dontConfigure = true;
  # The Node.js SEA executable embeds the application in an ELF note.
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    backend=$out/libexec/rustdesk-console
    web=$out/libexec/rustdesk-console-web
    mkdir -p "$out/bin" "$backend" "$web"
    # Native modules, templates and runtime metadata must stay next to the
    # backend executable (resolved via process.execPath). Do not install the
    # upstream deployment scripts: Nix manages installation and upgrades.
    cp -r rustdesk-console node_modules templates package.json package-lock.json \
      build-info.json release-metadata.json "$backend/"
    tar -xzf "$webSrc" -C "$web"
    ln -s "$backend/rustdesk-console" "$out/bin/rustdesk-console"
    ln -s "$web/rustdesk-console-web" "$out/bin/rustdesk-console-web"

    runHook postInstall
  '';

  # Run autoPatchelf explicitly so the sectionless SEA note can be restored
  # immediately after patching. Ordinary ELF strip/shrink passes are unsafe.
  dontAutoPatchelf = true;
  dontPatchELF = true;
  patchelfFlags = lib.optionals platform.isAarch64 [
    "--page-size"
    "65536"
  ];
  postFixup = ''
    backend=$out/libexec/rustdesk-console/rustdesk-console
    digest=$(python3 ${./sea-note.py} hide "$backend")
    # Set interpreter and RPATH in one invocation to minimize SEA ELF rewrites.
    patchelf ${lib.optionalString platform.isAarch64 "--page-size 65536"} \
      --set-interpreter "$(cat "$NIX_CC/nix-support/dynamic-linker")" \
      --set-rpath ${
        lib.makeLibraryPath [
          stdenv.cc.cc.lib
          stdenv.cc.cc.libgcc
        ]
      } "$backend"
    python3 ${./sea-note.py} restore "$backend" "$digest"
    # sharp's upstream $ORIGIN RPATH already locates its bundled libvips.
    # Rewriting the addon with patchelf causes a crash; the remaining ELF
    # dependencies are supplied by the backend's glibc and C++ runtime.
    autoPatchelf "$out/libexec/rustdesk-console/node_modules/sqlite3" "$out/libexec/rustdesk-console-web"
  '';

  doInstallCheck = stdenv.buildPlatform.canExecute platform;
  installCheckPhase = ''
    runHook preInstallCheck

    (
      work=$(mktemp -d)
      trap 'rm -rf "$work"' EXIT
      cd "$work"
      mkdir home data
      for cmd in self-test migrate; do
        env -i HOME="$work/home" PATH="$PATH" DB_TYPE=sqlite DATA_DIR="$work/data" \
          "$out/bin/rustdesk-console" "$cmd"
      done
      test -s "$work/data/rustdesk-console.db"
      env -i HOME="$work/home" PATH="$PATH" DB_TYPE=sqlite DATA_DIR="$work/data" \
        "$out/bin/rustdesk-console" show-migrations | grep -Fx 'Database migrations are current'
    )

    runHook postInstallCheck
  '';

  passthru = { inherit webVersion; };

  meta = {
    description = "RustDesk management console with backend and web frontend";
    homepage = "https://github.com/databk/rustdesk-console";
    changelog = "https://github.com/databk/rustdesk-console/releases/tag/${version}";
    license = lib.licenses.agpl3Only;
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    badPlatforms = [ lib.systems.inspect.patterns.isMusl ];
    mainProgram = "rustdesk-console";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [ ltrump ];
  };
}
