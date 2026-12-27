"""limiar-wallpaper: detection per tool, conversion and publishing."""
import contextlib
import importlib.machinery
import importlib.util
import io
import json
import os
from pathlib import Path
import tempfile
import unittest
from unittest import mock

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
loader = importlib.machinery.SourceFileLoader('wallpaper', str(ROOT / 'system/limiar-wallpaper'))
spec = importlib.util.spec_from_loader(loader.name, loader)
wallpaper = importlib.util.module_from_spec(spec)
loader.exec_module(wallpaper)


class WallpaperTests(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.home = Path(directory.name)
        self.dest = self.home / 'published'
        self.dest.mkdir()
        self.image = self.home / 'my wall.png'
        Image.new('RGB', (64, 36), (30, 60, 200)).save(self.image)
        environment = {'HOME': directory.name, 'XDG_STATE_HOME': '', 'XDG_CONFIG_HOME': ''}
        for patch in (mock.patch.dict(os.environ, environment), mock.patch.object(wallpaper, 'DEST', self.dest)):
            patch.start()
            self.addCleanup(patch.stop)

    def put(self, name, text):
        path = self.home / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)

    def update(self, path, accent=None, force=False):
        with contextlib.redirect_stdout(io.StringIO()):
            return wallpaper.update(path, accent, force)

    def test_caelestia(self):
        self.put('.local/state/caelestia/wallpaper/path.txt', str(self.image))
        self.put('.local/state/caelestia/scheme.json', json.dumps({'colours': {'primary': 'C2C1FF'}}))
        self.assertEqual(wallpaper.caelestia({'qs': [['qs', '-c', 'caelestia']]}), self.image)
        self.assertIsNone(wallpaper.caelestia({'qs': [['qs', '-c', 'other']]}))
        self.assertEqual(wallpaper.theme_accent('caelestia'), 'c2c1ff')
        self.assertIsNone(wallpaper.theme_accent('swaybg'))
        self.put('.local/state/caelestia/scheme.json', '{"colours": {"primary": "$(id)"}}')
        self.assertIsNone(wallpaper.theme_accent('caelestia'))

    def test_swww_and_awww(self):
        line = 'eDP-1: 1920x1080, scale: 1, currently displaying: image: %s\n' % self.image
        with mock.patch.object(wallpaper, 'output_of', return_value=line) as run:
            self.assertEqual(wallpaper.swww({'swww-daemon': [[]]}), self.image)
            run.assert_called_with('swww', 'query')
            self.assertEqual(wallpaper.swww({'awww-daemon': [[]]}), self.image)
            self.assertIsNone(wallpaper.swww({}))

    def test_hyprpaper(self):
        for ipc, conf in (('eDP-1 = %s\n', ''), ('', 'preload = /other.png\nwallpaper = eDP-1, contain:%s\n'),
                          ('', 'wallpaper = ,%s\n'), ('', 'wallpaper {\n  monitor =\n  path = %s\n}\n')):
            with self.subTest(ipc=ipc, conf=conf):
                self.put('.config/hypr/hyprpaper.conf', conf.replace('%s', str(self.image)))
                with mock.patch.object(wallpaper, 'output_of', return_value=ipc.replace('%s', str(self.image))):
                    self.assertEqual(wallpaper.hyprpaper({'hyprpaper': [[]]}), self.image)

    def test_swaybg(self):
        for argv in (['swaybg', '-m', 'fill', '-i', str(self.image)], ['swaybg', '--image=%s' % self.image]):
            self.assertEqual(wallpaper.swaybg({'swaybg': [argv]}), self.image)

    def test_gnome_follows_dark_mode(self):
        answers = {'color-scheme': "'prefer-dark'\n", 'picture-uri-dark': "'%s'\n" % self.image.as_uri()}
        with mock.patch.object(wallpaper, 'output_of', side_effect=lambda *a: answers[a[-1]]):
            self.assertEqual(wallpaper.gnome({'gnome-shell': [[]]}), self.image)

    def test_plasma_file_and_package(self):
        config = ('[Containments][1][Wallpaper][org.kde.image][General]\nFillMode=2\nImage=%s\n\n'
                  '[Containments][2]\nplugin=x\n')
        name = '.config/plasma-org.kde.plasma.desktop-appletsrc'
        self.put(name, config % self.image.as_uri())
        self.assertEqual(wallpaper.plasma({'plasmashell': [[]]}), self.image)
        images = self.home / 'Next/contents/images'
        images.mkdir(parents=True)
        (images / '1x1.png').write_bytes(b'x')
        (images / '2x2.png').write_bytes(b'xxxx')
        self.put(name, config % (self.home / 'Next'))
        self.assertEqual(wallpaper.plasma({'plasmashell': [[]]}), images / '2x2.png')

    def test_publishes_once_and_again_on_change(self):
        self.assertTrue(self.update(self.image, 'c2c1ff'))
        self.assertEqual((self.dest / 'current').read_bytes(), self.image.read_bytes())
        self.assertEqual((self.dest / 'accent').read_text(), 'c2c1ff\n')
        self.assertEqual((self.dest / 'wallpaper.color').read_text(), '1e3cc8\n')
        self.assertEqual((self.dest / 'current').stat().st_mode & 0o777, 0o644)
        self.assertFalse(self.update(self.image, 'c2c1ff'))
        self.assertTrue(self.update(self.image, 'ffc9b5'))
        self.assertEqual(sorted(p.name for p in self.dest.iterdir()), ['accent', 'current', 'wallpaper.color'])

    def test_converts_what_qt_may_not_read(self):
        webp = self.home / 'big.webp'
        Image.new('RGB', (5000, 1000), (10, 120, 60)).save(webp)
        self.update(webp)
        with Image.open(self.dest / 'current') as image:
            self.assertEqual((image.format, image.size), ('JPEG', (3840, 768)))

    def test_accent_from_image(self):
        self.assertEqual(wallpaper.image_accent(Image.new('RGB', (9, 9), (30, 60, 200))), '1e3cc8')
        self.assertIsNone(wallpaper.image_accent(Image.new('RGB', (9, 9), (128, 128, 128))))

    def test_a_bad_image_keeps_the_last_one(self):
        self.update(self.image)
        before = (self.dest / 'current').read_bytes()
        broken = self.home / 'broken.jpg'
        broken.write_text('not an image')
        with self.assertRaises(wallpaper.Failure):
            self.update(broken)
        fifo = self.home / 'fifo.png'
        os.mkfifo(fifo)
        with self.assertRaises(wallpaper.Failure):
            self.update(fifo)
        self.assertEqual((self.dest / 'current').read_bytes(), before)


if __name__ == '__main__':
    unittest.main()
