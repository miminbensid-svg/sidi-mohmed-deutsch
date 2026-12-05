"""يجلب صورة لكل كلمة من Wikidata / Wikimedia Commons (صور حرّة) ويحفظها 512x512.
يُشغَّل على GitHub Actions لأن له اتصالاً بالإنترنت."""
import io, json, os, sys, time, urllib.parse
import requests
from PIL import Image, ImageDraw, ImageFont, ImageOps

UA = {'User-Agent': 'CentreAichaPriverApp/1.0 (personal German-learning app; github.com/miminbensid-svg/sidi-mohmed-deutsch)'}
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VOC = json.load(open(os.path.join(ROOT, 'tools', 'vocab.json'), encoding='utf-8'))
OVR_PATH = os.path.join(ROOT, 'tools', 'overrides.json')
OVR = json.load(open(OVR_PATH, encoding='utf-8')) if os.path.exists(OVR_PATH) else {}
OUT = os.path.join(ROOT, 'assets', 'img')
CRED_PATH = os.path.join(ROOT, 'assets', 'img', 'credits.json')
only = sys.argv[1:]  # أقسام محددة، أو كلها
os.makedirs(OUT, exist_ok=True)
credits = json.load(open(CRED_PATH, encoding='utf-8')) if os.path.exists(CRED_PATH) else {}
s = requests.Session(); s.headers.update(UA)

def get(url, **params):
    for i in range(4):
        try:
            r = s.get(url, params=params, timeout=30)
            if r.status_code == 200:
                return r
            if r.status_code == 429:
                time.sleep(5 * (i + 1)); continue
        except Exception:
            time.sleep(2)
    return None

def wikidata_image(qid):
    r = get('https://www.wikidata.org/w/api.php', action='wbgetclaims', entity=qid, property='P18', format='json')
    if not r: return None
    c = r.json().get('claims', {}).get('P18', [])
    return c[0]['mainsnak']['datavalue']['value'] if c else None

def search_wikidata(q, lang):
    r = get('https://www.wikidata.org/w/api.php', action='wbsearchentities', search=q, language=lang, uselang=lang, type='item', limit=6, format='json')
    return [e['id'] for e in (r.json().get('search', []) if r else [])]

def search_commons(q):
    r = get('https://commons.wikimedia.org/w/api.php', action='query', list='search', srsearch=q + ' filetype:bitmap', srnamespace=6, srlimit=5, format='json')
    if not r: return None
    hits = r.json().get('query', {}).get('search', [])
    return hits[0]['title'].split(':', 1)[1] if hits else None

def find_file(key, de):
    o = OVR.get(key)
    if o:
        if o.startswith('File:'): return o[5:]
        if o.startswith('Q') and o[1:].isdigit(): return wikidata_image(o)
        if o.startswith('commons:'): return search_commons(o[8:])
        for qid in search_wikidata(o, 'en'):
            f = wikidata_image(qid)
            if f: return f
        return search_commons(o)
    for qid in search_wikidata(de, 'de'):
        f = wikidata_image(qid)
        if f: return f
    return search_commons(de)

def save(img, path):
    img = ImageOps.exif_transpose(img).convert('RGB')
    img = ImageOps.fit(img, (512, 512), Image.LANCZOS, centering=(0.5, 0.45))
    img.save(path, 'JPEG', quality=84, optimize=True, progressive=True)

def font(size):
    for f in ['/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 'DejaVuSans-Bold.ttf']:
        try: return ImageFont.truetype(f, size)
        except Exception: pass
    return ImageFont.load_default()

COLORS = {'Farbe': None, 'Rot': '#E53935', 'Blau': '#1E63D8', 'Grün': '#2E9D45', 'Gelb': '#FBD12B', 'Schwarz': '#111111', 'Weiß': '#FFFFFF',
          'Grau': '#8A8F98', 'Braun': '#7B4A2A', 'Orange': '#FB8C00', 'Rosa': '#F7A6C4', 'Lila': '#8E44AD', 'Beige': '#E8D8B8',
          'Gold': '#D4AF37', 'Silber': '#C0C0C0', 'Hellblau': '#8EC9F5', 'Dunkelgrün': '#1F5130'}
NUMS = {'Null': '0', 'Eins': '1', 'Zwei': '2', 'Drei': '3', 'Vier': '4', 'Fünf': '5', 'Sechs': '6', 'Sieben': '7', 'Acht': '8', 'Neun': '9',
        'Zehn': '10', 'Elf': '11', 'Zwölf': '12', 'Dreizehn': '13', 'Fünfzehn': '15', 'Zwanzig': '20', 'Einundzwanzig': '21', 'Dreißig': '30',
        'Fünfzig': '50', 'Hundert': '100', 'Tausend': '1000', 'Million': '1 000 000', 'Hälfte': '½', 'Viertel': '¼'}

def draw_color(name, path):
    img = Image.new('RGB', (512, 512), '#FFFFFF'); d = ImageDraw.Draw(img)
    if COLORS[name] is None:
        cols = [c for c in COLORS.values() if c][:8]
        for i, c in enumerate(cols):
            d.pieslice((56, 56, 456, 456), i * 45, (i + 1) * 45, fill=c)
    else:
        d.rounded_rectangle((56, 56, 456, 456), 60, fill=COLORS[name], outline='#D5DAE5', width=6)
    img.save(path, 'JPEG', quality=90)

def draw_number(name, path):
    t = NUMS[name]; img = Image.new('RGB', (512, 512), '#14213D'); d = ImageDraw.Draw(img)
    size = 300 if len(t) <= 2 else (180 if len(t) <= 4 else 92)
    f = font(size); b = d.textbbox((0, 0), t, font=f)
    d.text(((512 - (b[2] - b[0])) / 2 - b[0], (512 - (b[3] - b[1])) / 2 - b[1]), t, font=f, fill='#F5B700')
    img.save(path, 'JPEG', quality=90)

for c in VOC['cats']:
    cid = c['id']
    if only and cid not in only: continue
    os.makedirs(os.path.join(OUT, cid), exist_ok=True)
    for i, w in enumerate(VOC['words'][cid]):
        key = f'{cid}/{i}'; path = os.path.join(OUT, cid, f'{i}.jpg')
        force = key in OVR
        if os.path.exists(path) and not force: continue
        if cid == 'colors': draw_color(w['de'], path); credits[key] = 'drawn'; continue
        if cid == 'numbers': draw_number(w['de'], path); credits[key] = 'drawn'; continue
        f = find_file(key, w['de'])
        if not f:
            print('NO IMAGE', key, w['de']); continue
        url = 'https://commons.wikimedia.org/wiki/Special:FilePath/' + urllib.parse.quote(f.replace(' ', '_')) + '?width=800'
        r = get(url)
        if not r:
            print('DOWNLOAD FAIL', key, f); continue
        try:
            save(Image.open(io.BytesIO(r.content)), path)
            credits[key] = 'https://commons.wikimedia.org/wiki/File:' + urllib.parse.quote(f.replace(' ', '_'))
            print('OK', key, w['de'], f)
        except Exception as e:
            print('BAD', key, f, e)
        time.sleep(0.3)
json.dump(credits, open(CRED_PATH, 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
