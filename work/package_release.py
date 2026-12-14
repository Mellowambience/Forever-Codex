"""Build and verify the Forever Codex release ZIP.

    python work/package_release.py              # build outputs/ForeverCodex-<version>.zip, then verify it
    python work/package_release.py --verify X   # verify any ZIP (for example a downloaded CurseForge file)

The ZIP holds exactly one top-level folder, ForeverBestiary, and nothing else. The folder name
must equal the .toc name because WoW loads an addon only when the two match. Timestamps are
fixed so the same sources always produce the same SHA-256.
"""
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
import hashlib, re, sys

ROOT = Path('outputs/ForeverBestiary')
ADDON = 'ForeverBestiary'
INTERFACE = '16001'
PROJECT_ID = '1787762'
ALLOWED = {'.lua', '.toc', '.md', '.txt', '.html', '.tga', '.xml'}
FORBIDDEN = re.compile(r'(^|/)(\.|__pycache__|test_|check_|package_)|\.(bak|zip|py|js|json|log|png|psd|exe|orig|rej|tmp)$|WTF|SavedVariables', re.I)
FIXED_TIME = (2026, 1, 1, 0, 0, 0)


def read_toc(text):
    meta, files = {}, []
    for raw in text.splitlines():
        line = raw.strip()
        if line.startswith('##'):
            key, _, value = line[2:].partition(':')
            meta[key.strip()] = value.strip()
        elif line and not line.startswith('#'):
            files.append(line.replace('\\', '/'))
    return meta, files


def check_toc(name, text, names, version=None):
    """Return a list of problems for one TOC and the file names it lists."""
    problems = []
    meta, files = read_toc(text)
    if meta.get('Interface') != INTERFACE: problems.append(f'{name}: Interface is {meta.get("Interface")}, expected {INTERFACE}')
    if meta.get('X-Curse-Project-ID') != PROJECT_ID: problems.append(f'{name}: X-Curse-Project-ID is {meta.get("X-Curse-Project-ID")}')
    if version and meta.get('Version') != version: problems.append(f'{name}: Version {meta.get("Version")} != {version}')
    for f in files:
        if f not in names: problems.append(f'{name}: lists missing file {f}')
    icon = meta.get('IconTexture', '').replace('\\', '/').split(f'AddOns/{ADDON}/', 1)[-1]
    if icon and f'{icon}.tga' not in names: problems.append(f'{name}: IconTexture {icon}.tga is not in the package')
    return problems, files


CONTACT_PLACEHOLDER = 'CONTACT_EMAIL_PENDING'


def contact_email_problems(source):
    """The bug-report address must be set to a real address, not the placeholder."""
    found = re.findall(r'F\.CONTACT_EMAIL\s*=\s*"([^"]*)"', source)
    if len(found) != 1:
        return [f'Changelog.lua must set F.CONTACT_EMAIL exactly once (found {len(found)})']
    email = found[0]
    if email == CONTACT_PLACEHOLDER or not email:
        return ['contact email is still the placeholder CONTACT_EMAIL_PENDING']
    if not re.fullmatch(r'[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}', email):
        return [f'contact email is not a valid address: {email}']
    return []


def verify(archive):
    """Assert the ZIP is a clean, loadable addon package. Returns the sha256."""
    archive = Path(archive)
    problems = []
    with ZipFile(archive) as z:
        if z.testzip() is not None: problems.append('corrupt ZIP')
        infos = [i for i in z.infolist() if not i.is_dir()]
        tops = {i.filename.split('/')[0] for i in infos}
        if tops != {ADDON}: raise SystemExit(f'PACKAGE CHECK FAILED: top-level entries must be exactly {{{ADDON}}} (folder name = toc name), found {sorted(tops)}')
        names = {i.filename.split('/', 1)[1] for i in infos if '/' in i.filename}
        if any('\\' in i.filename or i.filename.startswith('/') or '..' in i.filename for i in infos): problems.append('unsafe path in ZIP')
        for n in sorted(names):
            if Path(n).suffix.lower() not in ALLOWED or FORBIDDEN.search(n): problems.append(f'dev/test/unknown artifact in ZIP: {n}')
        if f'{ADDON}.toc' not in names: problems.append(f'missing {ADDON}.toc (folder name must equal toc name)')
        tocs = {n: z.read(f'{ADDON}/{n}').decode('utf-8') for n in names if n.endswith('.toc')}
        if set(tocs) != {f'{ADDON}.toc', f'{ADDON}_Camelot.toc'}: problems.append(f'unexpected TOC set {sorted(tocs)}')
        if len(set(tocs.values())) > 1: problems.append('the two TOC files differ')
        listed = []
        for name, text in tocs.items():
            p, files = check_toc(name, text, names)
            problems += p; listed = files
        orphans = sorted(n for n in names if n.endswith('.lua') and n not in listed)
        if orphans: problems.append(f'Lua files not listed in the TOC: {orphans}')
        for n in names:
            if n.endswith('.lua') and b'\x00' in z.read(f'{ADDON}/{n}'): problems.append(f'binary data in {n}')
        if 'Changelog.lua' in names:
            problems += contact_email_problems(z.read(f'{ADDON}/Changelog.lua').decode('utf-8'))
        if ADDON + '.toc' in names:
            version = read_toc(tocs[f'{ADDON}.toc'])[0].get('Version', '')
            lua = z.read(f'{ADDON}/{ADDON}.lua').decode('utf-8')
            m = re.search(r'F.version = "([^"]+)"', lua)
            if not m or m.group(1) != version: problems.append(f'F.version {m and m.group(1)} != TOC Version {version}')
            if not z.read(f'{ADDON}/CHANGELOG.md').decode('utf-8').lstrip().startswith(f'# {version}'): problems.append('CHANGELOG.md does not start with the current version')
    if problems:
        raise SystemExit('PACKAGE CHECK FAILED:\n  - ' + '\n  - '.join(problems))
    digest = hashlib.sha256(archive.read_bytes()).hexdigest()
    print(f'verified {archive.name}: {len(infos)} files, top-level folder {ADDON}/, {archive.stat().st_size} bytes')
    return digest


def build():
    version = re.search(r'F.version = "([^"]+)"', (ROOT / f'{ADDON}.lua').read_text()).group(1)
    manifest = (ROOT / f'{ADDON}.toc').read_text()
    assert manifest == (ROOT / f'{ADDON}_Camelot.toc').read_text(), 'TOC files differ'
    assert f'## Version: {version}' in manifest, 'TOC version does not match F.version'
    assert (ROOT / 'CHANGELOG.md').read_text().lstrip().startswith(f'# {version}'), 'CHANGELOG.md must start with the current version'
    for path in [ROOT / 'CHANGELOG.md', ROOT / 'README.md', Path('README.md'), Path('outputs/CURSEFORGE-DESCRIPTION.md')]:
        assert version in path.read_text(), f'Update release description: {path}'
    email_problems = contact_email_problems((ROOT / 'Changelog.lua').read_text(encoding='utf-8'))
    if email_problems:
        raise SystemExit('PACKAGE CHECK FAILED:\n  - ' + '\n  - '.join(email_problems))
    assert (ROOT / 'Media/CodexIcon.tga').is_file()
    archive = Path(f'outputs/ForeverCodex-{version}.zip')
    with ZipFile(archive, 'w', ZIP_DEFLATED) as z:
        for path in sorted(p for p in ROOT.rglob('*') if p.is_file()):
            info = ZipInfo(str(path.relative_to(ROOT.parent)).replace('\\', '/'), FIXED_TIME)
            info.compress_type, info.external_attr = ZIP_DEFLATED, 0o644 << 16
            z.writestr(info, path.read_bytes())
    digest = verify(archive)
    print(archive, digest)


if __name__ == '__main__':
    if len(sys.argv) == 3 and sys.argv[1] == '--verify': print(verify(sys.argv[2]))
    else: build()
