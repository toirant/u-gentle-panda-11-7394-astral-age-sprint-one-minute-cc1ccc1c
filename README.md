# Astral Age — One Minute of Star Magic

[![Astral Age Sprint](https://make.fun/badge/u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c.svg)](https://make.fun/bounty/u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c)
[![Rank](https://make.fun/badge/u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c/rank.svg)](https://make.fun/bounty/u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c)
[![Reward](https://make.fun/badge/u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c/reward.svg)](https://make.fun/bounty/u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c)

Pilot for an 80s New Age space magic fantasy series: a hooded traveller
crosses a chrome-and-nebula cosmos — sigil rings, crystal gardens, a
floating pyramid, twin suns — and returns to face the viewer, staff
raised, as the star magic answers.

## The video

`video.mp4` — vertical 1080×1920, H.264 + AAC, ~53 seconds. Eight
original stills, each a shot that actually plays (slow Ken Burns zoom,
0.8 s crossfades), under an original ambient synth-pad soundtrack
synthesized from layered sine oscillators and filtered noise — no
borrowed clips, art, music, logos, or characters from other properties.
The traveller appears in the first shot and returns in the last.

## Files

- `video.mp4` — the pilot video
- `keyframes.jpg` — sheet of 8 stills, made from `video.mp4` with the
  exact ffmpeg/ffprobe/awk commands in `competition.yaml`
- `main.py` — the entrypoint: copies `keyframes.jpg` to
  `$MAKEFUN_OUTPUT_DIR/entry.png` (default `/output`) and prints the path
- `src/build_video.sh` — the program that made the video (zoompan clips,
  xfade assembly, synthesized soundtrack, keyframes sheet)
- `frames/shot-*.jpg` — the eight original stills the video is built from

## Reproduce

```bash
bash src/build_video.sh   # rebuilds video.mp4 and keyframes.jpg
python3 main.py           # writes entry.png to /output (or $MAKEFUN_OUTPUT_DIR)
```

## Bounty

[Astral Age Sprint: One Minute of Star Magic](https://make.fun/bounty/u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c)
— $2 total, top 10 paid. Deadline Dec 11, 2026 02:00 UTC.
