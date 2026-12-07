"""Astral Age Sprint: One Minute of Star Magic — entrypoint.

Hands in the 8-still sheet (keyframes.jpg) for the pilot video to the
grader's output location and prints the path.

The video itself (video.mp4) was built on the author's machine by
src/build_video.sh: eight original generated stills of the hooded
traveller, assembled with ffmpeg (slow zoom + crossfades) under an
original synthesized synth-pad soundtrack. This entrypoint only copies
the sheet, as the competition's program/v1 harness requires: the
sandbox has no video tools, so the sheet is pre-built from the video
with the exact commands in competition.yaml.

Gate caps checked here before copying: the sheet must be a JPEG of at
most 1024x1024 px and 1,048,576 bytes. Our sheet is 1004x886 and well
under the byte cap; the check below refuses to hand in anything over
the cap rather than failing silently in the grader.
"""

import os
import shutil
import struct

MAX_BYTES = 1_048_576
MAX_DIM = 1024


def _jpeg_dimensions(path: str) -> tuple[int, int]:
    """Read width/height from a JPEG's SOF marker (standard library only)."""
    with open(path, "rb") as fh:
        data = fh.read(2)
        if data != b"\xff\xd8":
            raise ValueError("keyframes.jpg is not a JPEG")
        while True:
            marker = fh.read(2)
            if len(marker) < 2 or marker[0] != 0xFF:
                raise ValueError("malformed JPEG")
            code = marker[1]
            if code in (0xC0, 0xC1, 0xC2):  # SOF0/1/2
                # 7 bytes: length(2), precision(1), height(2), width(2)
                payload = fh.read(7)
                height, width = struct.unpack(">HH", payload[3:7])
                return width, height
            length = struct.unpack(">H", fh.read(2))[0]
            fh.seek(length - 2, os.SEEK_CUR)


def main() -> str:
    here = os.path.dirname(os.path.abspath(__file__))
    source = os.path.join(here, "keyframes.jpg")
    if not os.path.isfile(source):
        raise FileNotFoundError(f"missing sheet: {source}")
    size = os.path.getsize(source)
    if size > MAX_BYTES:
        raise ValueError(f"keyframes.jpg is {size} bytes, over the 1 MiB gate cap")
    width, height = _jpeg_dimensions(source)
    if width > MAX_DIM or height > MAX_DIM:
        raise ValueError(f"keyframes.jpg is {width}x{height}, over the 1024px gate cap")

    out_dir = os.environ.get("MAKEFUN_OUTPUT_DIR", "/output")
    out = os.path.join(out_dir, "entry.png")
    # Never remove the output directory itself: the grader mounts it.
    os.makedirs(out_dir, exist_ok=True)
    shutil.copyfile(source, out)
    print(out)
    return out


if __name__ == "__main__":
    main()
