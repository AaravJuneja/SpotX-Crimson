"""Check desktop installation and plugin rollback without changing a real session."""
import argparse
import json
from pathlib import Path
import runpy
import tempfile
import unittest
from unittest.mock import patch

source = Path(__file__).resolve().parents[1] / 'desktop'


class DesktopTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.home = Path(temp.name)
        with patch.object(Path, 'home', return_value=self.home):
            self.plugins = runpy.run_path(str(source / 'wallpaper.py'))
            self.installer = runpy.run_path(str(source / 'install.py'))

    def test_install_update_remove(self):
        install = self.installer
        args = argparse.Namespace(hokum=False, tabs='Test')
        with patch('shutil.which', return_value='test'), patch('subprocess.run') as run, \
                patch('subprocess.check_output', side_effect=['BreezeDark', '12,34,56', 'false']):
            install['install'](args)
            args.tabs = None
            install['install'](args)
            saved = json.loads(install['settings'].read_text())
            self.assertEqual(saved['ColorScheme'], 'BreezeDark')
            self.assertEqual(saved['AccentColor'], '12,34,56')
            self.assertEqual(saved['tabs'], 'Test')
            self.assertTrue(install['command'].is_symlink())
            self.assertEqual((install['dest'] / 'albums.json').read_bytes(),
                             (source.parent / 'albums.json').read_bytes())
            install['remove']()
            run.assert_any_call([install['dest'] / 'colors.py', 'off'], check=True)
            self.assertFalse(install['command'].is_symlink())
            self.assertFalse(install['dest'].exists())

    def test_existing_scheme_is_preserved(self):
        install = self.installer
        scheme = install['scheme']
        scheme.parent.mkdir(parents=True)
        scheme.write_text('Existing scheme')
        with patch('shutil.which', return_value='test'), patch('subprocess.run'), self.assertRaises(SystemExit):
            install['install'](argparse.Namespace(hokum=False, tabs=None))
        self.assertEqual(scheme.read_text(), 'Existing scheme')

    def test_wallpaper(self):
        p = self.plugins
        file = p['video']
        file.parent.mkdir(parents=True)
        original = 'import QtMultimedia\nItem {\n    VideoOutput {\n        id: videoOutput\n    }\n}\n'
        file.write_text(original)
        with patch('shutil.which', return_value='qsb'), patch('subprocess.run') as run:
            p['change'](file, 'sunset.mp4')
            run.assert_called_once()
        self.assertIn('endsWith("/sunset.mp4")', file.read_text())
        self.assertIn('Kirigami.Theme.focusColor', file.read_text())
        p['shader'].touch()
        p['restore'](file)
        self.assertEqual(file.read_text(), original)
        self.assertFalse(p['shader'].exists())

    def test_wallpaper_preserves_later_edits(self):
        p = self.plugins
        file = p['video']
        file.parent.mkdir(parents=True)
        file.with_suffix('.qml.crimson-original').write_text('Original')
        file.with_suffix('.qml.crimson-installed').write_text('Patched')
        file.write_text('Updated by owner')
        with self.assertRaises(SystemExit):
            p['restore'](file)
        self.assertEqual(file.read_text(), 'Updated by owner')


if __name__ == '__main__':
    unittest.main()
