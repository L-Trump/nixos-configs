"""Temporarily hide the upstream sectionless SEA note from patchelf 0.15.

The upstream injector adds a PT_NOTE inside a PT_LOAD without a corresponding
SHT_NOTE. patchelf cannot normalize such a note, but preserves the content of
an OS-specific program header. Restore PT_NOTE and verify its bytes afterwards.
"""

import hashlib
import struct
import sys


PT_NOTE = 4
PT_LOOS = 0x60000000

mode, binary, *expected = sys.argv[1:]
assert mode in ("hide", "restore")
old_type, new_type = (PT_NOTE, PT_LOOS) if mode == "hide" else (PT_LOOS, PT_NOTE)

with open(binary, "r+b") as f:
    header = f.read(64)
    assert header[:7] == b"\x7fELF\x02\x01\x01", "Expected little-endian ELF64"
    table = struct.unpack_from("<Q", header, 32)[0]
    size, count = struct.unpack_from("<HH", header, 54)
    assert size == 56
    notes = []
    for i in range(count):
        offset = table + i * size
        f.seek(offset)
        kind, flags, start, vaddr, paddr, filesz, memsz, align = struct.unpack(
            "<II6Q", f.read(size)
        )
        if kind != old_type or filesz < 26:
            continue
        f.seek(start)
        note = f.read(filesz)
        if note[12:26] == b"NODE_SEA_BLOB\0":
            assert len(note) == filesz
            notes.append((offset, hashlib.sha256(note).hexdigest()))

    assert len(notes) == 1, "Expected exactly one Node SEA note"
    offset, digest = notes[0]
    if mode == "restore":
        assert expected == [digest], "SEA payload changed while patching ELF"
    f.seek(offset)
    f.write(struct.pack("<I", new_type))
    if mode == "hide":
        print(digest)
