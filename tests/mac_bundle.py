"""Validate the macOS ZIP without extracting or launching the app."""

import plistlib
import stat
import struct
import sys
from pathlib import Path
from zipfile import ZipFile


def check(archive):
    with ZipFile(archive) as app:
        plist, = (f for f in app.namelist() if f.endswith(".app/Contents/Info.plist"))
        base = plist[:-len("Info.plist")]
        # The raw executable name must be valid XML before the OS will launch it.
        info = plistlib.loads(app.read(plist))
        plistlib.loads(app.read(base + "_CodeSignature/CodeResources"))
        name = info["CFBundleExecutable"]
        binary = base + "MacOS/" + name
        if not app.getinfo(binary).external_attr >> 16 & stat.S_IXUSR:
            raise ValueError(f"{binary} is missing its executable bit")
        with app.open(binary) as stream:
            magic, count = struct.unpack(">II", stream.read(8))
            if magic != 0xCAFEBABE or count != 2:
                raise ValueError("Expected a universal Mach-O executable")
            cpus = {struct.unpack(">IIIII", stream.read(20))[0] for _ in range(count)}
            if cpus != {0x01000007, 0x0100000C}:
                raise ValueError("Expected x86_64 and arm64 slices")
        with app.open(base + "Resources/" + name + ".pck") as data:
            if data.read(4) != b"GDPC":
                raise ValueError("Missing Godot game pack header")
        print(f"Verified macOS packaging for {name} {info['CFBundleShortVersionString']}")


if __name__ == "__main__":
    check(Path(sys.argv[1]) if len(sys.argv) > 1 else Path("build/CrownAndCart-macOS.zip"))
