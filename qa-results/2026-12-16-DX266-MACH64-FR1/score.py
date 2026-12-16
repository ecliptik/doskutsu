#!/usr/bin/env python3
"""Score round FR1 against the pre-registered rules (DX266-FPS-REVIEW.md).

usage: score.py LOGDIR
"""
import os, re, sys, statistics as st

ARMS = {'A': (1, 0, 0), 'N': (0, 0, 0), 'S': (1, 1, 0), 'D': (1, 0, 1),
        'B': (1, 1, 1), 'U': (1, 1, 1), 'W': (1, 1, 1), 'O': (1, 1, 1)}
EXE = {'U': 'DKT486', 'W': 'DKA486', 'O': 'DKO2'}
ORDER = list('ANSDBUWO') + ['A'] + list('OWUBDSNA')
d = sys.argv[1]


def rd(p):
    with open(p, 'rb') as f:
        return f.read().decode('ascii', 'replace')


def lever(txt, pat):
    m = re.search(pat + r' (ENABLED|DISABLED)', txt)
    return None if not m else (1 if m.group(1) == 'ENABLED' else 0)


rows, problems = [], []
for i, a in enumerate(ORDER, 1):
    tag = 'F%02d%s' % (i, a)
    lp, ep = os.path.join(d, tag + '.LOG'), os.path.join(d, tag + 'E.TXT')
    if not os.path.exists(lp):
        problems.append('%s: no log' % tag); continue
    t = rd(lp)
    env = rd(ep) if os.path.exists(ep) else ''
    m = re.search(r'\[fps-true\] flips=(\d+) render_s=(\d+)', t)
    flips = int(m.group(1)) if m else None
    mf = dict((k, v.strip()) for k, v in re.findall(r'^([a-z0-9_]+)=(.*)$', t.split('[RUNMANIFEST-BEGIN]')[-1], re.M)) \
        if '[RUNMANIFEST-BEGIN]' in t else {}
    got = (lever(t, 'BG blank-tile skip lever'), lever(t, 'single-clear lever'),
           lever(t, 'tile dword-copy lever'))
    r = dict(tag=tag, arm=a, flips=flips, fps=(flips / 102.0 if flips else None),
             stages=t.count('>> Entering stage'), levers=got,
             pin='pin-native-mode: ENGAGED' in t,
             cpu='%s/%s' % (mf.get('cpu_family'), mf.get('cpu_class')),
             mhz=mf.get('cpu_mhz_est'), vram=mf.get('video_vram_kb'),
             wxh=mf.get('video_logical_wxh'), lfb=mf.get('video_lfb_or_banked'),
             blaster='BLASTER=A220 I7 D3' in env, exit=mf.get('exit_code'),
             build=mf.get('build_sha12'), p50=mf.get('fps_p50'), p95=mf.get('fps_p95'))
    bad = []
    if flips is None: bad.append('no fps-true')
    if r['stages'] != 11: bad.append('stages=%d' % r['stages'])
    if got != ARMS[a]: bad.append('levers %s != %s' % (got, ARMS[a]))
    if not r['pin']: bad.append('pin not engaged')
    if mf.get('cpu_family') != '4': bad.append('cpu %s' % r['cpu'])
    if r['vram'] != '2048': bad.append('vram %s' % r['vram'])
    if not r['blaster']: bad.append('no BLASTER in env dump')
    r['bad'] = bad
    rows.append(r)

print('%-5s %-3s %6s %6s %3s %-9s %-10s %5s %4s %-8s %-4s %s' % (
    'tag', 'arm', 'flips', 'fps', 'stg', 'levers', 'cpu', 'mhz', 'vram', 'wxh', 'lfb', 'problems'))
for r in rows:
    print('%-5s %-3s %6s %6.2f %3d %-9s %-10s %5s %4s %-8s %-4s %s' % (
        r['tag'], r['arm'], r['flips'], r['fps'] or 0, r['stages'],
        ''.join(str(x) for x in r['levers']), r['cpu'], r['mhz'], r['vram'],
        r['wxh'], r['lfb'], '; '.join(r['bad']) or 'ok'))
for p in problems:
    print('MISSING', p)

valid = [r for r in rows if not r['bad']]
by = {}
for r in valid:
    by.setdefault(r['arm'], []).append(r['fps'])
print()
if len(by.get('A', [])) != 3 or problems or len(valid) != len(ORDER):
    print('ROUND INCOMPLETE: %d/%d valid cells, A cells %d/3' % (
        len(valid), len(ORDER), len(by.get('A', []))))
A = by.get('A', [])
if len(A) >= 2:
    spread = max(A) - min(A)
    print('A cells: %s  spread %.2f  -> %s' % (
        ' '.join('%.2f' % x for x in A), spread,
        'VALID (<= 0.5)' if spread <= 0.5 else 'INVALID (> 0.5): conclude nothing'))
    am, alo, ahi = st.mean(A), min(A), max(A)
    print('A mean %.2f' % am)
    for a in 'NSDB':
        v = by.get(a, [])
        if not v: continue
        dl = st.mean(v) - am
        if dl >= 0.5 and min(v) > ahi: verdict = 'WIN'
        elif dl <= -0.5: verdict = 'LOSS'
        else: verdict = 'noise'
        print('%s %s  mean %.2f  delta %+.2f  -> %s' % (
            a, ' '.join('%.2f' % x for x in v), st.mean(v), dl, verdict))
    B = by.get('B', [])
    if B:
        bm = st.mean(B)
        for a in 'UWO':
            v = by.get(a, [])
            if not v: continue
            dl = st.mean(v) - bm
            verdict = 'build WIN' if dl >= 0.5 else ('worse' if dl <= -0.5 else 'noise')
            print('%s (%s) %s  mean %.2f  vs B %+.2f  vs A %+.2f  -> %s' % (
                a, EXE[a], ' '.join('%.2f' % x for x in v), st.mean(v), dl,
                st.mean(v) - am, verdict))
        print('ship rule: B >= A + 1.0 ? %s (%+.2f)' % (bm - am >= 1.0, bm - am))
        if by.get('W'):
            print('flags rule: W >= B + 0.5 ? %s (%+.2f)' % (
                st.mean(by['W']) - bm >= 0.5, st.mean(by['W']) - bm))
    D, S = by.get('D', []), by.get('S', [])
    fals = (D and st.mean(D) <= am) or (S and st.mean(S) < am - 0.5)
    print('DOSBox-ranking falsifier (D <= A or S < A-0.5): %s' % ('TRIGGERED' if fals else 'not triggered'))
