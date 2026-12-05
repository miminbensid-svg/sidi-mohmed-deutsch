"""يبحث عن 8 صور مرشّحة لكل كلمة (Openverse + Wikimedia Commons) ويصنع لوحات مراجعة."""
import io, json, os, sys, time
import requests
from PIL import Image, ImageDraw, ImageFont, ImageOps

UA = {'User-Agent': 'CentreAichaPriverApp/1.0 (personal German-learning app; github.com/miminbensid-svg/sidi-mohmed-deutsch)'}
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VOC = json.load(open(os.path.join(ROOT, 'tools', 'vocab.json'), encoding='utf-8'))
Q = {}
for line in open(os.path.join(ROOT, 'tools', 'queries.txt'), encoding='utf-8'):
    if ':' in line:
        c, q = line.split(':', 1); Q[c.strip()] = [x.strip() for x in q.split('|')]
only = [a for a in sys.argv[1:] if a]
s = requests.Session(); s.headers.update(UA)
OUT = os.path.join(ROOT, 'tools', 'cand'); os.makedirs(OUT, exist_ok=True)
T = 160
def font(n):
    try: return ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', n)
    except Exception: return ImageFont.load_default()
F = font(18)
ov_ok = True

def get(url, **p):
    for i in range(3):
        try:
            r = s.get(url, params=p, timeout=25)
            if r.status_code == 200: return r
            if r.status_code == 429: time.sleep(10 * (i + 1)); continue
            return None
        except Exception: time.sleep(2)
    return None

def openverse(q, n):
    global ov_ok
    if not ov_ok: return []
    try:
        r = s.get('https://api.openverse.org/v1/images/', params=dict(q=q, page_size=n + 4, mature='false'), timeout=25)
    except Exception:
        return []
    if r.status_code != 200:
        print('openverse', r.status_code, r.text[:200]); ov_ok = r.status_code != 429 and r.status_code != 401
        return []
    out = []
    for it in r.json().get('results', []):
        w, h = it.get('width') or 0, it.get('height') or 0
        if w and w < 500: continue
        out.append({'src': 'openverse', 'thumb': it['thumbnail'], 'url': it['url'], 'credit': it.get('foreign_landing_url') or it['url'], 'lic': it.get('license')})
    return out[:n]

def commons(q, n):
    r = get('https://commons.wikimedia.org/w/api.php', action='query', generator='search', gsrsearch=q + ' filetype:bitmap',
            gsrnamespace=6, gsrlimit=15, prop='imageinfo', iiprop='url|size|mime', iiurlwidth=320, format='json')
    if not r: return []
    pages = sorted(r.json().get('query', {}).get('pages', {}).values(), key=lambda p: p.get('index', 99))
    out = []
    for p in pages:
        ii = (p.get('imageinfo') or [{}])[0]
        if ii.get('mime') not in ('image/jpeg', 'image/png', 'image/webp'): continue
        if ii.get('width', 0) < 500 or not (0.55 < ii['width'] / max(ii['height'], 1) < 1.9): continue
        out.append({'src': 'commons', 'thumb': ii['thumburl'], 'url': ii['thumburl'].replace('/320px-', '/900px-') if ii['width'] > 900 else ii['url'],
                    'credit': ii.get('descriptionurl'), 'lic': 'commons'})
    return out[:n]

def thumb(url):
    r = get(url)
    if not r: return None
    try: return ImageOps.fit(Image.open(io.BytesIO(r.content)).convert('RGB'), (T, T), Image.LANCZOS)
    except Exception: return None

for c in VOC['cats']:
    cid = c['id']
    if (only and cid not in only) or cid in ('colors', 'numbers'): continue
    words = VOC['words'][cid]; res = {}
    rows = []
    for i, w in enumerate(words):
        q = Q[cid][i]
        cands = openverse(q, 5); cands += commons(q, 8 - len(cands))
        if len(cands) < 8: cands += openverse(q + ' photo', 8 - len(cands))
        res[i] = cands
        row = Image.new('RGB', (T * 8 + 150, T + 6), 'white'); d = ImageDraw.Draw(row)
        d.text((4, 10), f'{i}', font=font(28), fill='black'); d.text((4, 50), w['de'][:12], font=F, fill='black')
        d.text((4, 80), q[:14], font=font(13), fill='gray')
        for k, cd in enumerate(cands):
            im = thumb(cd['thumb'])
            if im: row.paste(im, (150 + k * T, 3))
            d.text((150 + k * T + 4, 4), str(k), font=font(22), fill='red', stroke_width=2, stroke_fill='white')
        rows.append(row); print(cid, i, w['de'], len(cands), flush=True)
    json.dump(res, open(os.path.join(OUT, cid + '.json'), 'w'), indent=0)
    for p in range(0, len(rows), 12):
        part = rows[p:p + 12]; sheet = Image.new('RGB', (part[0].width, sum(r.height for r in part)), 'white')
        y = 0
        for r in part: sheet.paste(r, (0, y)); y += r.height
        sheet.save(os.path.join(OUT, f'{cid}_{p // 12}.jpg'), quality=80)
