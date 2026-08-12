# Audio manifest

Drop the files below into this folder using **exactly these names**. The game
loads them by name through `flame_audio`, which resolves paths relative to
`assets/audio/`. Anything missing degrades to silence — a missing file never
crashes the app — so files can land at any point without blocking other work.

## Formats

Use **`.wav` for SFX** (gapless, tiny at these lengths) and **`.mp3` for the
music loop**. Do not use `.ogg`: iOS `AVAudioPlayer`, which `audioplayers` uses
under the hood, does not decode it.

| File | Length | Format | Character |
| --- | --- | --- | --- |
| `jump.wav` | 60–120 ms | WAV 44.1 kHz mono 16-bit | Short dry blip. Pitched up in code on consecutive jumps, so record it dry and neutral with no built-in tail. |
| `switch.wav` | 200–350 ms | WAV 44.1 kHz mono 16-bit | Bright rising two-note chime. This is the reward moment — it should be the most pleasant sound in the game. |
| `star.wav` | 80–150 ms | WAV 44.1 kHz mono 16-bit | Tiny high pluck. Quieter than `switch.wav`; it fires often and must not fatigue. |
| `clear.wav` | 150–300 ms | WAV 44.1 kHz mono 16-bit | Soft airy whoosh on passing an obstacle. Low in the mix, felt more than heard. |
| `death.wav` | 400–700 ms | WAV 44.1 kHz mono 16-bit | Low thud with a short decay. The music ducks out under it over ~200 ms. |
| `bgm.mp3` | 30–60 s | MP3 128 kbps stereo | Seamlessly looping ambient synth, no hard downbeat at the seam. Mixed low — it plays for entire sessions. |

## Mixing notes

- Normalise SFX to about **−6 dBFS** peak and the music to about **−18 LUFS**;
  the game does not run a compressor.
- Trim all leading silence to zero samples, otherwise the jump sound feels
  laggy against the tap.
- `bgm.mp3` must loop without a click. Check the seam before committing — MP3
  encoders add padding, so either use a loop-safe encoder or leave a hair of
  ambience across the boundary.

## Flavor packs

`tool/generate_audio.py` derives timing-compatible packs in `colorfun/`,
`fruitfun/`, `shapefun/`, `candyfun/`, `animalfun/`, `gemfun/`, and `spacefun/`.
Each pack preserves the six filenames above. `GameVariantConfig.audioDirectory`
selects the pack at bootstrap, while missing files retain the normal silent
fallback behavior.
