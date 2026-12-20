{
  lib,
  stdenv,
  rustPlatform,
  fetchurl,
  pkg-config,
  libsodium,
  openssl,
  sqlite,
  zstd,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rustdesk-server-databk";
  version = "1.3.0";

  # The release source archive includes the pinned libs/hbb_common submodule.
  src = fetchurl {
    url = "https://github.com/databk/rustdesk-server/releases/download/${finalAttrs.version}/rustdesk-server-${finalAttrs.version}-src.tar.gz";
    hash = "sha256-oogW9Cm503z7I2Vd7nrXgCJg6AM2lLPoiwpwSXrY/GM=";
  };

  cargoHash = "sha256-8zDoi+3nHHSi0CMKzKQT4WYeDzwg85n48VwQnIbcFxo=";

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    libsodium
    openssl
    sqlite
    zstd
  ];

  env = {
    SQLX_OFFLINE = "true";
    SODIUM_USE_PKG_CONFIG = "1";
    LIBSQLITE3_SYS_USE_PKG_CONFIG = "1";
    ZSTD_SYS_USE_PKG_CONFIG = "1";
  };

  doInstallCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;
  installCheckPhase = ''
    runHook preInstallCheck

    test -x "$out/bin/rustdesk-utils"
    for program in hbbs hbbr; do
      reportedVersion=$("$out/bin/$program" --version)
      echo "$reportedVersion"
      test "$reportedVersion" = "$program ${finalAttrs.version}"
    done

    runHook postInstallCheck
  '';

  meta = {
    description = "RustDesk server with integrated management API";
    homepage = "https://github.com/databk/rustdesk-server";
    changelog = "https://github.com/databk/rustdesk-server/releases/tag/${finalAttrs.version}";
    license = lib.licenses.agpl3Only;
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "hbbs";
    maintainers = with lib.maintainers; [ ltrump ];
  };
})
