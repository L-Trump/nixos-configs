#!/usr/bin/env python3
"""Generate a local SoftISP profile from the pinned GC2607 AIQB calibration."""

import hashlib
import math
import struct
import sys
from pathlib import Path

# This asset is from the camera project's vendor HAL tuning. Do not vendor
# the calibration itself in the configuration repository. The offsets below
# use Intel's public ia_cmc_types.h (advanced color matrices, record ID 25).
EXPECTED_HASH = "83c5aee68ba151eded1f54301093bad99f52f9086fd130f2e30d836ccebb4ccd"
ILLUMINANTS = (
    (2963, 0x20424),
    (3803, 0x20EF8),
    (4049, 0x20B5C),
    (4779, 0x207C0),
    (6426, 0x21294),
)


def main():
    source, destination = map(Path, sys.argv[1:])
    data = source.read_bytes()
    if hashlib.sha256(data).hexdigest() != EXPECTED_HASH:
        raise ValueError("Unexpected GC2607 AIQB version; revalidate CMC offsets")

    lines = [
        "%YAML 1.1",
        "---",
        "version: 1",
        "algorithms:",
        "  - BlackLevel:",
        # CMC black pedestal is approximately 64 in RAW10, in 16-bit units.
        "      blackLevel: 4096",
        "  - Awb:",
        "  - Ccm:",
        "      ccms:",
    ]
    for ct, offset in ILLUMINANTS:
        if struct.unpack_from("<I", data, offset + 20)[0] != ct:
            raise ValueError(f"Unexpected illuminant at {offset:#x}")
        matrix = struct.unpack_from("<9f", data, offset + 24)
        if not all(math.isfinite(value) for value in matrix) or not all(
            abs(sum(matrix[i : i + 3]) - 1) < 1e-4 for i in range(0, 9, 3)
        ):
            raise ValueError(f"Invalid CCM at {offset:#x}")
        lines += [
            f"        - ct: {ct}",
            "          ccm: [" + ", ".join(f"{value:.9g}" for value in matrix) + "]",
        ]
    lines += ["  - Adjust:", "  - Agc:", "..."]
    destination.write_text("\n".join(lines) + "\n")


if __name__ == "__main__":
    main()
