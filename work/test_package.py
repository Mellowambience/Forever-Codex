"""The release ZIP builds reproducibly, passes verification, and bad packages are rejected."""
import hashlib, importlib.util, subprocess, sys, tempfile, zipfile
from pathlib import Path
spec = importlib.util.spec_from_file_location('package_release', Path(__file__).with_name('package_release.py'))
pkg = importlib.util.module_from_spec(spec); spec.loader.exec_module(pkg)

def build():
    subprocess.run([sys.executable, 'work/package_release.py'], check=True, capture_output=True)
    version = pkg.re.search(r'F.version = "([^"]+)"', (pkg.ROOT / 'ForeverBestiary.lua').read_text()).group(1)
    return Path(f'outputs/ForeverCodex-{version}.zip')

archive = build()
first = hashlib.sha256(archive.read_bytes()).hexdigest()
assert hashlib.sha256(build().read_bytes()).hexdigest() == first, 'package is not reproducible'
pkg.verify(archive)

def rejected(label, mutate):
    with tempfile.TemporaryDirectory() as tmp:
        out = Path(tmp) / 'x.zip'
        with zipfile.ZipFile(archive) as zi, zipfile.ZipFile(out, 'w') as zo:
            for name, data in mutate({i.filename: zi.read(i) for i in zi.infolist()}).items(): zo.writestr(name, data)
        try: pkg.verify(out)
        except SystemExit as error: return str(error)
    raise AssertionError(f'{label} was accepted')

rejected('test artifact', lambda d: {**d, 'ForeverBestiary/test_today.py': b'x'})
rejected('saved variables file', lambda d: {**d, 'ForeverBestiary/SavedVariables.lua': b'x'})
rejected('backup file', lambda d: {**d, 'ForeverBestiary/Today.lua.bak': b'x'})
rejected('wrong folder name', lambda d: {k.replace('ForeverBestiary/', 'ForeverCodex/', 1): v for k, v in d.items()})
rejected('extra top-level file', lambda d: {**d, 'README.md': b'x'})
rejected('toc lists missing file', lambda d: {k: v for k, v in d.items() if not k.endswith('/Today.lua')})
rejected('unlisted lua file', lambda d: {**d, 'ForeverBestiary/Orphan.lua': b'x'})
rejected('missing icon', lambda d: {k: v for k, v in d.items() if not k.endswith('CodexIcon.tga')})
rejected('mismatched tocs', lambda d: {**d, 'ForeverBestiary/ForeverBestiary_Camelot.toc': d['ForeverBestiary/ForeverBestiary_Camelot.toc'] + b'\n## X-Extra: 1\n'})
print(f'PASS: release ZIP is reproducible ({first[:12]}), has one ForeverBestiary/ folder matching the TOC, and 9 kinds of bad package are rejected')
