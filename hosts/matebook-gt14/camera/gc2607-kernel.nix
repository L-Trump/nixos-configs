{
  lib,
  stdenv,
  fetchFromGitHub,
  kernel,
  kernelModuleMakeFlags,
}:

stdenv.mkDerivation {
  pname = "gc2607-kernel-${kernel.modDirVersion}";
  version = "unstable-2026-07-01";

  src = fetchFromGitHub {
    owner = "AlexDaichendt";
    repo = "gc2607-camera-linux";
    rev = "5febb7200c3b2b8414839b1645e0bb8210cf1999";
    hash = "sha256-1dqTll6MnhI/lylkZ0yHBT9+fDRrvrYqQwzzuZXd+KM=";
  };

  __structuredAttrs = true;
  strictDeps = true;
  nativeBuildInputs = kernel.moduleBuildDependencies;
  hardeningDisable = [
    "format"
    "pic"
  ];
  enableParallelBuilding = true;

  makeFlags = kernelModuleMakeFlags;

  # Rebuild just the bridge from the exact kernel source instead of replacing
  # it with a vendored copy from another kernel release.
  postPatch = ''
    cp gc2607-kernel/gc2607.c .
    tar -xOf ${kernel.src} "linux-${kernel.version}/drivers/media/pci/intel/ipu-bridge.c" > ipu-bridge.c
    if ! grep -q 'IPU_SENSOR_CONFIG("GCTI2607"' ipu-bridge.c; then
      substituteInPlace ipu-bridge.c \
        --replace-fail 'static const struct ipu_sensor_config ipu_supported_sensors[] = {' \
        $'static const struct ipu_sensor_config ipu_supported_sensors[] = {\n\t/* GalaxyCore GC2607 */\n\tIPU_SENSOR_CONFIG("GCTI2607", 1, 336000000),'
    fi
    printf '%s\n' 'obj-m := gc2607.o ipu-bridge.o' > Kbuild
  '';

  buildPhase = ''
    runHook preBuild
    make -C ${kernel.dev}/lib/modules/${kernel.modDirVersion}/build M="$PWD" "''${makeFlags[@]}" -j"$NIX_BUILD_CORES" modules
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    make -C ${kernel.dev}/lib/modules/${kernel.modDirVersion}/build M="$PWD" "''${makeFlags[@]}" \
      INSTALL_MOD_PATH="$out" INSTALL_MOD_DIR=updates DEPMOD=true modules_install
    runHook postInstall
  '';

  meta = {
    description = "GC2607 camera sensor and patched IPU bridge for Intel IPU6";
    homepage = "https://github.com/AlexDaichendt/gc2607-camera-linux";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.linux;
  };
}
