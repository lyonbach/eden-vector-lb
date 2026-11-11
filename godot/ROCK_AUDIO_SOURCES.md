# Explosion audio

The rock and hull blasts use excerpts of two independently released CC0 field recordings:

- [Multiple Deep Explosions](https://freesound.org/people/Rudmer_Rotteveel/sounds/336007/) by Rudmer_Rotteveel.
- [Distant Explosion](https://freesound.org/people/VanEngelen/sounds/784660/) by VanEngelen.

To regenerate the 19 cues, decode the high-quality previews to mono 44.1 kHz WAVs named by their IDs and pass that folder to `tools/mix_rock_blasts.py`. It aligns and trims the recorded wave, shapes the audible low end and leaves headroom. The former stones and gravel layers are absent from the blast mix. Nonlethal hit cues are separate.

## Comparison references

- [Cottam boiler house demolition video](https://commons.wikimedia.org/wiki/File:Cottam_blowdown.webm), Isaac Bee, CC BY-SA 4.0. Its recorded audio around 11.8 seconds was used to compare a real transient followed by a lower, decaying body.
- [BOOM Library Urban Explosions](https://www.boomlibrary.com/sound-effects/urban-explosions/), Construction Kit audio demo. Used as a second reference for the attack and tail.

The reference video and demo are not packaged in Galaxy Miner. `tests/test_rock_sfx.py` checks all shipped cues for their leading peak, increasing decay by size, low frequency energy, audible mono speaker band, distinct variants and headroom. The native Godot sound test checks voice priority so a small cue cannot suppress a giant or boss blast.
