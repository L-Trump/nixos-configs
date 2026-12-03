{
  libcamera,
  python3,
  fetchFromGitHub,
}:
let
  sensorSource = fetchFromGitHub {
    owner = "AlexDaichendt";
    repo = "gc2607-camera-linux";
    rev = "5febb7200c3b2b8414839b1645e0bb8210cf1999";
    hash = "sha256-1dqTll6MnhI/lylkZ0yHBT9+fDRrvrYqQwzzuZXd+KM=";
  };
in
libcamera.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [
    ./libcamera-gc2607.patch
    ./libcamera-unpacked-bayer.patch
  ];
  nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ python3 ];
  postPatch = (old.postPatch or "") + ''
    python3 ${./gc2607-tuning.py} \
      ${sensorSource}/assets/hal/gc2607_gc2607_MTL.aiqb \
      src/ipa/simple/data/gc2607.yaml
  '';
})
