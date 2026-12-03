{
  ipu6epmtl-camera-hal,
  fetchFromGitHub,
}:
let
  bringup = fetchFromGitHub {
    owner = "AlexDaichendt";
    repo = "gc2607-camera-linux";
    rev = "5febb7200c3b2b8414839b1645e0bb8210cf1999";
    hash = "sha256-1dqTll6MnhI/lylkZ0yHBT9+fDRrvrYqQwzzuZXd+KM=";
  };
in
ipu6epmtl-camera-hal.overrideAttrs (old: {
  # Use the HAL revision validated by the GC2607 bring-up project.
  src = fetchFromGitHub {
    owner = "intel";
    repo = "ipu6-camera-hal";
    rev = "9899efa70921906ee6dd23c9f83aff343968f164";
    hash = "sha256-p6xLgqVLLcfI5Ub5bux9UKo7tugFYl+g12Zh4N73WiI=";
  };
  version = "unstable-gc2607";
  patches = (old.patches or [ ]) ++ [
    "${bringup}/patches/hal/0001-gc2607-profile-and-psys-padding.patch"
    "${bringup}/patches/hal/0002-add-gc2607-sensor-xml.patch"
    "${bringup}/patches/hal/0003-relax-werror-for-newer-toolchains.patch"
  ];
  postPatch = (old.postPatch or "") + ''
    # The MateBook GT14 sensor is connected to CSI2 port 4.
    substituteInPlace config/linux/ipu6epmtl/libcamhal_profile.xml \
      --replace-fail gc2607-uf-0 gc2607-uf-4
    # GC2607 exposes analogue gain only. Do not issue an unsupported sensor
    # digital-gain ioctl when the profile leaves sensor digital gain disabled.
    substituteInPlace src/core/SensorHwCtrl.cpp \
      --replace-fail '#include <limits.h>' $'#include <limits.h>\n#include <cstring>' \
      --replace-fail '    return mPixelArraySubdev->SetControl(V4L2_CID_DIGITAL_GAIN, digitalGains[0]);' \
      $'    if (std::strcmp(PlatformData::getSensorName(mCameraId), "gc2607-uf") == 0 &&\n        !PlatformData::isUsingSensorDigitalGain(mCameraId))\n        return OK;\n    return mPixelArraySubdev->SetControl(V4L2_CID_DIGITAL_GAIN, digitalGains[0]);'
    install -Dm644 ${bringup}/assets/hal/gc2607_gc2607_MTL.aiqb \
      config/linux/ipu6epmtl/gc2607_gc2607_MTL.aiqb
    install -Dm644 ${bringup}/assets/hal/graph_settings_gc2607_gc2607_MTL.xml \
      config/linux/ipu6epmtl/gcss/graph_settings_gc2607_gc2607_MTL.xml
    install -Dm644 ${bringup}/assets/hal/graph_descriptor.xml \
      config/linux/ipu6epmtl/gcss/graph_descriptor.xml
  '';
})
