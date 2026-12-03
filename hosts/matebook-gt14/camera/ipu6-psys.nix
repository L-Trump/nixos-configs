{
  lib,
  stdenv,
  fetchFromGitHub,
  kernel,
  kernelModuleMakeFlags,
  python3,
}:
stdenv.mkDerivation {
  pname = "ipu6-psys-${kernel.modDirVersion}";
  version = "unstable-2025-11-12";
  src = fetchFromGitHub {
    owner = "intel";
    repo = "ipu6-drivers";
    rev = "0d5ba31069ead844e231ed1ac637ac8ef571d63a";
    hash = "sha256-ARchRgsMDFU1937wAKTgXh1a1C057lixvHoQtKVMk6E=";
  };

  __structuredAttrs = true;
  strictDeps = true;
  nativeBuildInputs = kernel.moduleBuildDependencies ++ [ python3 ];
  hardeningDisable = [
    "format"
    "pic"
  ];
  enableParallelBuilding = true;
  makeFlags = kernelModuleMakeFlags;

  postPatch = ''
    ipuDir=drivers/media/pci/intel/ipu6
    # Use the exact private header layouts of the running IPU6 core.
    tar -xf ${kernel.src} --strip-components=1 --wildcards --no-wildcards-match-slash \
      "linux-${kernel.version}/$ipuDir/*.h"
    chmod -R u+w "$ipuDir"
    # The current core owns a const frequency-control descriptor. Preserve
    # its default clock policy instead of modifying the descriptor.
    python3 - <<'PY'
    from pathlib import Path
    p = Path('drivers/media/pci/intel/ipu6/psys/ipu6-psys.c')
    s = p.read_text()
    start = s.index('\n{', s.index('static void ipu_buttress_set_psys_ratio('))
    end = s.index('\n}', start)
    p.write_text(s[:start] + '\n{\n\t/* Keep the mainline core frequency policy. */' + s[end:])
    PY
    printf '%s\n' 'export CONFIG_VIDEO_INTEL_IPU6 = m' 'export EXTERNAL_BUILD = 1' \
      'subdir-ccflags-y += -I$(src)/include/' \
      'obj-y += drivers/media/pci/intel/ipu6/psys/' > Kbuild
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
    description = "Intel IPU6 processing system only, built against matching kernel headers";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.linux;
  };
}
