"""Combine already built Nuxt and Flutter artifacts without sharing asset paths."""
from pathlib import Path
import shutil

ROOT = Path(__file__).resolve().parents[1]
website = ROOT / 'website/.output/public'
app = ROOT / 'apps/pack_ping/build/web'
output = ROOT / 'dist'

if not (website / 'index.html').is_file() or not (app / 'index.html').is_file():
    raise SystemExit('Build website and Flutter web first.')
if (website / 'app').exists():
    raise SystemExit('Nuxt output already contains app/: resolve the path collision first.')
if '<base href="/packping/app/">' not in (app / 'index.html').read_text():
    raise SystemExit('Flutter web requires --base-href /packping/app/.')
if output.exists():
    shutil.rmtree(output)
shutil.copytree(website, output)
shutil.copytree(app, output / 'app')
(output / '.nojekyll').touch()
print(f'Combined output: {output}')
