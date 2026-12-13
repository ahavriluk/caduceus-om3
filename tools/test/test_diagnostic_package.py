import importlib.util
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location('diagnostic_patch', ROOT / 'firmware' / 'patch.py')
patch = importlib.util.module_from_spec(spec)
spec.loader.exec_module(patch)


class DiagnosticPackage(unittest.TestCase):
    def test_existing_releases_do_not_enable_debug_implicitly(self):
        with tempfile.TemporaryDirectory() as tmp:
            folder = Path(tmp)
            (folder / 'DEBUG.TXT').write_text('marker')
            (folder / 'LOOKS.BIN').write_bytes(b'film')
            self.assertEqual(patch.release_card_files(folder, {}), ['LOOKS.BIN'])

    def test_diagnostic_marker_is_part_of_generated_card_files(self):
        with tempfile.TemporaryDirectory() as tmp:
            folder = Path(tmp)
            (folder / 'DEBUG.TXT').write_text('marker')
            (folder / 'TESTING.txt').write_text('instructions')
            self.assertEqual(patch.release_card_files(folder, {'debug_log': True}), ['DEBUG.TXT'])

    def test_incomplete_diagnostic_kit_is_refused(self):
        with tempfile.TemporaryDirectory() as tmp:
            folder = Path(tmp)
            with self.assertRaisesRegex(patch.Refuse, 'missing DEBUG.TXT'):
                patch.release_card_files(folder, {'debug_log': True})
            (folder / 'DEBUG.TXT').write_text('marker')
            with self.assertRaisesRegex(patch.Refuse, 'missing TESTING.txt'):
                patch.release_card_files(folder, {'debug_log': True})
