"""The signed APK on an Android device, without network: open, choose, sell, close, reopen.

Usage: python3 tool/device.py app-release.apk shots/   (one device seen by adb, in English)
"""
import re
import subprocess
import sys
import time
import xml.etree.ElementTree as ET
from pathlib import Path

APK, OUT = sys.argv[1], Path(sys.argv[2])
APP = 'digital.kete.asakim'
OUT.mkdir(parents=True, exist_ok=True)


def adb(*a, raw=False):
    r = subprocess.run(['adb', *a], capture_output=True, timeout=120, check=False)
    return r.stdout if raw else r.stdout.decode('utf-8', 'replace')


def nodes():
    adb('shell', 'uiautomator', 'dump', '/sdcard/ui.xml')
    try:
        root = ET.fromstring(adb('exec-out', 'cat', '/sdcard/ui.xml'))
    except ET.ParseError:
        return []
    out = []
    for n in root.iter('node'):
        box = [int(v) for v in re.findall(r'-?\d+', n.get('bounds', ''))]
        words = ' '.join(n.get(k) or '' for k in ('text', 'content-desc', 'hint')).strip()
        out.append((words, n.get('class', ''), box))
    return out


def shot(name):
    (OUT / f'{name}.png').write_bytes(adb('exec-out', 'screencap', '-p', raw=True))


def wait_for_the_phone(seen):
    """A slow emulator says its own launcher does not respond. The same words about Asakim stay a failure."""
    stuck = [w for w, _, _ in seen if re.search(r"(Launcher|System UI) isn't responding", w)]
    for words, _, (x0, y0, x1, y1) in seen if stuck else []:
        if words == 'Wait':
            print(f'NOTE  {stuck[0]}: waited', flush=True)
            adb('shell', 'input', 'tap', str((x0 + x1) // 2), str((y0 + y1) // 2))


def find(what, kind='', seconds=40):
    end = time.time() + seconds
    seen = []
    while time.time() < end:
        seen = nodes()
        for words, cls, box in seen:
            if re.search(what, words) and kind in cls and len(box) == 4 and box[3] > box[1]:
                return box
        wait_for_the_phone(seen)
        time.sleep(1)
    shot('failed')
    raise SystemExit(f'FAIL  « {what} » is not on the screen. Seen: {[w for w, _, _ in seen if w]}')


def tap(what, kind=''):
    x0, y0, x1, y1 = find(what, kind)
    adb('shell', 'input', 'tap', str((x0 + x1) // 2), str((y0 + y1) // 2))
    time.sleep(1.5)


def step(text):
    print(f'PASS  {text}', flush=True)


print(adb('install', '-r', APK).strip().splitlines()[-1])
adb('shell', 'cmd', 'connectivity', 'airplane-mode', 'enable')
adb('logcat', '-c')
adb('shell', 'am', 'start', '-W', '-n', f'{APP}/.MainActivity')
find('What do you do')
shot('1-first-day')
step('the app opens without network')
tap(r'^Juice')
tap(r'^Sewing')
tap(r'^Continue with 2')
tap(r'^Next')
tap(r'^Continue$')
shot('2-start')
tap(r'^Open my')
find('Earned in')
step('two businesses in five touches')
tap('', 'EditText')
adb('shell', 'input', 'text', 'I%ssold%s3%sbissap%sto%sYawa%sfor%s1500')
adb('shell', 'input', 'keyevent', '66')
find(r'I sold')
time.sleep(1)
shot('3-form')
step('a sentence fills the form, without network')
tap(r'^Juice')
tap(r'^Write ')
find(r'1[\s,.\u202f\u00a0]?500')
shot('4-home')
step('the sale is counted')
adb('shell', 'am', 'force-stop', APP)
adb('shell', 'am', 'start', '-W', '-n', f'{APP}/.MainActivity')
find('Earned in')
find(r'1[\s,.\u202f\u00a0]?500')
shot('5-reopened')
step('closed and reopened, nothing is lost')
log = adb('logcat', '-d')
bad = [l for l in log.splitlines() if 'FATAL EXCEPTION' in l or ('E/flutter' in l) or (' E flutter' in l)]
if bad:
    raise SystemExit('FAIL  errors in the log:\n' + '\n'.join(bad[:20]))
step('no error in the log')
