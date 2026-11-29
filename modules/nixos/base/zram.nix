{
  lib,
  ...
}:
{
  zramSwap = {
    enable = true;
    # one of "lzo", "lz4", "zstd"
    algorithm = lib.mkDefault "zstd";
    # Must outrank every disk swap device: the kernel fills the highest first.
    priority = lib.mkDefault 100;
    # Maximum total memory stored in zram, as a percentage of RAM.
    memoryPercent = lib.mkDefault 50;
  };

  # Tuning for in-memory swap only. swappiness above 100 is a zram-specific
  # recommendation: swapping to compressed RAM beats dropping page cache. The
  # two watermark knobs keep that high swappiness from becoming a reclaim storm.
  boot.kernel.sysctl = {
    "vm.swappiness" = lib.mkDefault 180;
    "vm.watermark_boost_factor" = lib.mkDefault 0;
    "vm.watermark_scale_factor" = lib.mkDefault 125;
    # No readahead: a zram read costs decompression, not seek latency.
    "vm.page-cluster" = lib.mkDefault 0;
  };
}
