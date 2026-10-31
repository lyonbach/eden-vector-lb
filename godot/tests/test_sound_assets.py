"""PCM checks for imported music and generated effects; timbre needs listening review."""
from pathlib import Path
import array
import hashlib
import unittest
import wave

ROOT = Path(__file__).resolve().parents[1] / 'assets/audio'


class SoundAssets(unittest.TestCase):
    def test_score_is_playable_stereo_and_distinct(self):
        names = ['menu', 'hangar', 'boss', 'belt'] + [f'sector_{i}' for i in range(6)]
        hashes = set()
        for name in names:
            path = ROOT / f'{name}.wav'
            hashes.add(hashlib.sha256(path.read_bytes()).hexdigest())
            with self.subTest(name=name), wave.open(str(path)) as wav:
                self.assertEqual((wav.getnchannels(), wav.getsampwidth()), (2, 2))
                self.assertIn(wav.getframerate(), (22050, 44100, 48000))
                self.assertEqual(wav.getcomptype(), 'NONE')
                self.assertGreater(wav.getnframes() / wav.getframerate(), 24)
                pcm = array.array('h', wav.readframes(wav.getnframes()))
                self.assertLess(max(map(abs, pcm)), 30000)
                # Imported recordings need not start/end at exact digital zero.
                # Exact zero edges remain required for our synthesized one-shot FX.
        self.assertEqual(len(hashes), len(names))

    def test_variants_are_stereo_pcm_with_headroom_and_clean_edges(self):
        names = [f'pulse_{i}' for i in range(1, 4)]
        names += [f'explosion_{kind}_{i}' for kind, count in [('small', 3), ('medium', 3), ('large', 2), ('boss', 2)] for i in range(1, count + 1)]
        for name in names:
            with self.subTest(name=name), wave.open(str(ROOT / f'{name}.wav')) as wav:
                self.assertEqual((wav.getnchannels(), wav.getsampwidth(), wav.getframerate()), (2, 2, 44100))
                pcm = array.array('h', wav.readframes(wav.getnframes()))
                self.assertGreater(max(map(abs, pcm)), 1000)
                self.assertLessEqual(max(map(abs, pcm)), int(.85 * 32767))
                self.assertEqual((pcm[0], pcm[1], pcm[-2], pcm[-1]), (0, 0, 0, 0))

    def test_repeated_events_have_distinct_variants(self):
        for kind, count in [('pulse', 3), ('explosion_small', 3), ('explosion_medium', 3), ('explosion_large', 2), ('explosion_boss', 2)]:
            hashes = {hashlib.sha256((ROOT / f'{kind}_{i}.wav').read_bytes()).hexdigest() for i in range(1, count + 1)}
            self.assertEqual(len(hashes), count)

    def test_boss_blast_has_a_longer_tail_than_small_debris(self):
        with wave.open(str(ROOT / 'explosion_small_1.wav')) as small, wave.open(str(ROOT / 'explosion_boss_1.wav')) as boss:
            self.assertGreater(boss.getnframes(), small.getnframes() * 2)


if __name__ == '__main__':
    unittest.main()
