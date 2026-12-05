"""ينزّل الصورة المختارة لكل كلمة (من tools/picks.json) بجودة عالية 512x512، ويرسم الألوان والأرقام."""
import io, json, os
import requests
from PIL import Image, ImageDraw, ImageFont, ImageOps

UA = {'User-Agent': 'CentreAichaPriverApp/1.0 (personal German-learning app; github.com/miminbensid-svg/sidi-mohmed-deutsch)'}
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VOC = json.load(open(os.path.join(ROOT, 'tools', 'vocab.json'), encoding='utf-8'))
PICKS = json.load(open(os.path.join(ROOT, 'tools', 'picks.json'))) if os.path.exists(os.path.join(ROOT, 'tools', 'picks.json')) else {}
OUT = os.path.join(ROOT, 'assets', 'img'); os.makedirs(OUT, exist_ok=True)
CRED = os.path.join(OUT, 'credits.json')
_rp = os.path.join(ROOT, 'tools', 'picks_redo.json'); _rc = os.path.join(ROOT, 'tools', 'cand', 'redo.json')
REDO_P = json.load(open(_rp)) if os.path.exists(_rp) else {}
REDO_C = json.load(open(_rc)) if os.path.exists(_rc) else {}
credits = json.load(open(CRED)) if os.path.exists(CRED) else {}
s = requests.Session(); s.headers.update(UA)

def font(size):
    try: return ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', size)
    except Exception: return ImageFont.load_default()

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
        for i, c in enumerate(cols): d.pieslice((56, 56, 456, 456), i * 45, (i + 1) * 45, fill=c)
    else:
        d.rounded_rectangle((56, 56, 456, 456), 60, fill=COLORS[name], outline='#D5DAE5', width=6)
    img.save(path, 'JPEG', quality=90)

def draw_number(name, path):
    t = NUMS[name]; img = Image.new('RGB', (512, 512), '#14213D'); d = ImageDraw.Draw(img)
    f = font(300 if len(t) <= 2 else (180 if len(t) <= 4 else 92)); b = d.textbbox((0, 0), t, font=f)
    d.text(((512 - (b[2] - b[0])) / 2 - b[0], (512 - (b[3] - b[1])) / 2 - b[1]), t, font=f, fill='#F5B700')
    img.save(path, 'JPEG', quality=90)

TEXT = {'time/14': ('Montag', 'Mo'), 'time/15': ('Dienstag', 'Di'), 'time/16': ('Mittwoch', 'Mi'), 'time/17': ('Donnerstag', 'Do'),
        'time/18': ('Freitag', 'Fr'), 'time/19': ('Samstag', 'Sa'), 'time/20': ('Sonntag', 'So'), 'time/21': ('Wochenende', 'Sa+So'),
        'weather/14': ('Grad', '25°')}
def draw_text(big, small, path):
    img = Image.new('RGB', (512, 512), '#FFFFFF'); d = ImageDraw.Draw(img)
    d.rounded_rectangle((40, 40, 472, 472), 48, fill='#FFFFFF', outline='#D5DAE5', width=6)
    d.rounded_rectangle((40, 40, 472, 150), 48, fill='#DD0000'); d.rectangle((40, 110, 472, 150), fill='#DD0000')
    f = font(52); b = d.textbbox((0, 0), big, font=f); d.text(((512 - (b[2] - b[0])) / 2 - b[0], 70), big, font=f, fill='white')
    f = font(170 if len(small) <= 3 else 120); b = d.textbbox((0, 0), small, font=f)
    d.text(((512 - (b[2] - b[0])) / 2 - b[0], 310 - (b[3] - b[1]) / 2 - b[1]), small, font=f, fill='#14213D')
    img.save(path, 'JPEG', quality=90)

for c in VOC['cats']:
    cid = c['id']; os.makedirs(os.path.join(OUT, cid), exist_ok=True)
    cj = os.path.join(ROOT, 'tools', 'cand', cid + '.json')
    cand = json.load(open(cj)) if os.path.exists(cj) else {}
    for i, w in enumerate(VOC['words'][cid]):
        key = f'{cid}/{i}'; path = os.path.join(OUT, cid, f'{i}.jpg')
        if cid == 'colors':
            if not os.path.exists(path): draw_color(w['de'], path); credits[key] = 'drawn'
            continue
        if cid == 'numbers':
            if not os.path.exists(path): draw_number(w['de'], path); credits[key] = 'drawn'
            continue
        if key in TEXT:
            if not os.path.exists(path): draw_text(*TEXT[key], path); credits[key] = 'drawn'
            continue
        if key in REDO_P and key in REDO_C and REDO_P[key] < len(REDO_C[key]):
            cd = REDO_C[key][REDO_P[key]]
        else:
            k = PICKS.get(key)
            if k is None or not cand.get(str(i)) or k >= len(cand[str(i)]): continue
            cd = cand[str(i)][k]
        if credits.get(key) == cd['credit'] and os.path.exists(path): continue
        try:
            r = s.get(cd['url'], timeout=40); r.raise_for_status()
            img = ImageOps.exif_transpose(Image.open(io.BytesIO(r.content))).convert('RGB')
            img = ImageOps.fit(img, (512, 512), Image.LANCZOS, centering=(0.5, 0.45))
            img.save(path, 'JPEG', quality=84, optimize=True, progressive=True)
            credits[key] = cd['credit']; print('OK', key, w['de'])
        except Exception as e:
            print('FAIL', key, cd['url'], e)
json.dump(credits, open(CRED, 'w'), indent=0)
