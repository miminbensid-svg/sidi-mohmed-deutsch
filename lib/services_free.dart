// المحرّكات المجانية: لا تحتاج أي مفتاح ولا أي دفع.
//  - الترجمة: Google ML Kit على الهاتف (مجانية، وتعمل بدون إنترنت بعد تحميل اللغتين).
//  - التصحيح: LanguageTool (خدمة عامة مجانية، تحتاج إنترنت).
//  - النطق بالحروف العربية: قواعد مكتوبة داخل التطبيق (تقريبي).
import 'dart:async';
import 'dart:convert';

import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:http/http.dart' as http;

import 'services.dart';

// ======================= الترجمة على الهاتف =======================
class FreeTranslate {
  static final _models = OnDeviceTranslatorModelManager();
  static final Map<String, OnDeviceTranslator> _cache = {};
  // الإنجليزية مدمجة في ML Kit، لذلك نحمّل العربية والألمانية فقط.
  static const _langs = [TranslateLanguage.arabic, TranslateLanguage.german];

  /// هل اللغتان محمّلتان على الهاتف؟
  static Future<bool> ready() async {
    for (final l in _langs) {
      if (!await _models.isModelDownloaded(l.bcpCode)) return false;
    }
    return true;
  }

  /// تحميل اللغات مرة واحدة (يحتاج إنترنت أول مرة فقط، حوالي 30 م.ب لكل لغة).
  static Future<void> download() async {
    for (final l in _langs) {
      if (!await _models.isModelDownloaded(l.bcpCode)) {
        await _models.downloadModel(l.bcpCode, isWifiRequired: false);
      }
    }
  }

  static String lastError = '';
  static bool _ready = false;
  static Future<void>? _downloading;

  /// يحاول الترجمة على الهاتف أولاً، وإذا فشلت يستعمل خدمة MyMemory المجانية عبر الإنترنت.
  static Future<String> translate(String text, {required bool arToDe}) async {
    try {
      // لا ننتظر تحميل اللغتين: إذا لم تكونا محمّلتين نترجم عبر الإنترنت فوراً ونحمّلهما في الخلفية.
      if (!_ready) {
        _ready = await ready().timeout(const Duration(seconds: 3), onTimeout: () => false);
        if (!_ready) {
          _downloading ??= download().then<void>((_) {
            _ready = true;
          }, onError: (_) {}).whenComplete(() => _downloading = null);
          return _online(text, arToDe: arToDe);
        }
      }
      final key = arToDe ? 'ar-de' : 'de-ar';
      final t = _cache[key] ??= OnDeviceTranslator(
        sourceLanguage: arToDe ? TranslateLanguage.arabic : TranslateLanguage.german,
        targetLanguage: arToDe ? TranslateLanguage.german : TranslateLanguage.arabic,
      );
      final out = await t.translateText(text).timeout(const Duration(seconds: 10));
      if (out.trim().isNotEmpty) return out;
      lastError = 'ML Kit: empty result';
    } catch (e) {
      lastError = 'ML Kit: $e';
    }
    return _online(text, arToDe: arToDe);
  }

  /// ترجمة مجانية عبر الإنترنت (MyMemory) عندما لا تعمل الترجمة على الهاتف.
  static Future<String> _online(String text, {required bool arToDe}) async {
    try {
      final uri = Uri.https('api.mymemory.translated.net', '/get', {
        'q': text,
        'langpair': arToDe ? 'ar|de' : 'de|ar',
      });
      final res = await http.get(uri).timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) {
        final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        final t = '${(body['responseData'] as Map?)?['translatedText'] ?? ''}'.trim();
        if (t.isNotEmpty && !t.toUpperCase().contains('MYMEMORY WARNING')) return t;
        lastError += ' | MyMemory: ${body['responseDetails'] ?? 'empty'}';
      } else {
        lastError += ' | MyMemory HTTP ${res.statusCode}';
      }
    } catch (e) {
      lastError += ' | MyMemory: $e';
    }
    throw AiError('تعذّرت الترجمة. تأكّد من الاتصال بالإنترنت ثم أعد المحاولة.\n(تفاصيل: $lastError)');
  }
}

// ======================= التصحيح بـ LanguageTool =======================
class LtMatch {
  LtMatch(this.offset, this.length, this.original, this.message, this.replacement);
  final int offset, length;
  final String original, message;
  final String? replacement;
}

class FreeCheck {
  /// lang: 'de-DE' للألمانية أو 'ar' للعربية
  static Future<List<LtMatch>> check(String text, String lang) async {
    http.Response res;
    try {
      res = await http.post(
        Uri.parse('https://api.languagetool.org/v2/check'),
        body: {'text': text, 'language': lang, 'motherTongue': 'ar'},
      ).timeout(const Duration(seconds: 8));
    } catch (_) {
      return []; // بدون إنترنت: نتجاوز التصحيح بصمت
    }
    if (res.statusCode != 200) return [];
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final out = <LtMatch>[];
    for (final m in (body['matches'] as List? ?? [])) {
      final off = m['offset'] as int;
      final len = m['length'] as int;
      final reps = (m['replacements'] as List? ?? []);
      out.add(LtMatch(
        off,
        len,
        off + len <= text.length ? text.substring(off, off + len) : '',
        '${m['message'] ?? ''}',
        reps.isNotEmpty ? '${reps.first['value']}' : null,
      ));
    }
    return out;
  }

  /// يطبّق أول اقتراح لكل خطأ، من آخر النص إلى أوله.
  static String apply(String text, List<LtMatch> matches) {
    var t = text;
    final sorted = [...matches]..sort((a, b) => b.offset.compareTo(a.offset));
    for (final m in sorted) {
      if (m.replacement == null || m.offset + m.length > t.length) continue;
      t = t.replaceRange(m.offset, m.offset + m.length, m.replacement!);
    }
    return t;
  }
}

// ======================= النطق الألماني بالحروف العربية =======================
class Translit {
  static final _wordRe = RegExp(r'^([^A-Za-zÄÖÜäöüß]*)([A-Za-zÄÖÜäöüß]+)([^A-Za-zÄÖÜäöüß]*)$');

  static String sentence(String s) => s.trim().split(RegExp(r'\s+')).map(word).join(' ');

  static String word(String w) {
    final m = _wordRe.firstMatch(w);
    if (m == null) return w;
    return _punct(m[1]!) + _convert(m[2]!.toLowerCase()) + _punct(m[3]!);
  }

  static String _punct(String s) => s.replaceAll(',', '،').replaceAll('?', '؟').replaceAll(';', '؛');

  static bool _isV(String c) => c.isNotEmpty && 'aeiouäöüy'.contains(c);

  static String _convert(String w) {
    final b = StringBuffer();
    var i = 0;
    String at(int k) => (k >= 0 && k < w.length) ? w[k] : '';
    bool has(String p) => w.startsWith(p, i);

    while (i < w.length) {
      final first = i == 0;
      final rest = w.length - i;

      // نهايات خاصة
      if (!first && rest == 2 && has('ig')) { b.write('يش'); i += 2; continue; }
      if (!first && rest == 2 && has('er')) { b.write('َر'); i += 2; continue; }
      if (has('tion')) { b.write('تْسيون'); i += 4; continue; }

      // أصوات مركّبة
      if (has('ei') || has('ai') || has('ey')) { b.write(first ? 'آي' : 'اي'); i += 2; continue; }
      if (has('eu') || has('äu')) { b.write(first ? 'أوي' : 'وي'); i += 2; continue; }
      if (has('au')) { b.write(first ? 'آو' : 'او'); i += 2; continue; }
      if (has('ie')) { b.write(first ? 'إي' : 'ي'); i += 2; if (at(i) == 'h') i++; continue; }

      final c = w[i];
      if (_isV(c)) {
        final long = at(i + 1) == c || at(i + 1) == 'h';
        String s;
        switch (c) {
          case 'a':
            s = first ? 'آ' : 'ا';
            break;
          case 'e':
            s = first ? 'إِ' : (i == w.length - 1 ? 'ه' : (long ? 'ي' : 'ِ'));
            break;
          case 'ä':
          case 'i':
            s = first ? 'إِ' : (long ? 'ي' : 'ِ');
            break;
          case 'o':
          case 'ö':
          case 'u':
            s = first ? 'أو' : 'و';
            break;
          default: // ü, y
            s = first ? 'إي' : 'ي';
        }
        b.write(s);
        i += long ? 2 : 1;
        continue;
      }

      // حروف ساكنة مركّبة
      if (has('tsch')) { b.write('تْش'); i += 4; continue; }
      if (has('sch')) { b.write('ش'); i += 3; continue; }
      if (first && has('sp')) { b.write('شْب'); i += 2; continue; }
      if (first && has('st')) { b.write('شْت'); i += 2; continue; }
      if (has('chs')) { b.write('كْس'); i += 3; continue; }
      if (has('ch')) {
        final p = at(i - 1);
        b.write((p == 'a' || p == 'o' || p == 'u') ? 'خ' : 'ش');
        i += 2;
        continue;
      }
      if (has('ck')) { b.write('ك'); i += 2; continue; }
      if (has('ph')) { b.write('ف'); i += 2; continue; }
      if (has('pf')) { b.write('بْف'); i += 2; continue; }
      if (has('qu')) { b.write('كْف'); i += 2; continue; }
      if (has('ng')) { b.write('نْغ'); i += 2; continue; }
      if (has('nk')) { b.write('نْك'); i += 2; continue; }
      if (has('tz')) { b.write('تْس'); i += 2; continue; }
      if (has('th')) { b.write('ت'); i += 2; continue; }
      if (has('ss')) { b.write('س'); i += 2; continue; }

      // حرف مكرّر: يُكتب مرة واحدة
      if (at(i + 1) == c && !_isV(c)) { i++; continue; }

      final last = i == w.length - 1;
      switch (c) {
        case 'b': b.write(last ? 'ب' : 'ب'); break;
        case 'd': b.write(last ? 'ت' : 'د'); break;
        case 'g': b.write(last ? 'ك' : 'غ'); break;
        case 'h': if (!_isV(at(i - 1))) b.write('ه'); break;
        case 's': b.write(((first || _isV(at(i - 1))) && _isV(at(i + 1))) ? 'ز' : 'س'); break;
        case 'ß': b.write('س'); break;
        case 'z': b.write('تْس'); break;
        case 'x': b.write('كْس'); break;
        case 'j': b.write('ي'); break;
        case 'v': case 'w': case 'f': b.write('ف'); break;
        case 'c': case 'k': b.write('ك'); break;
        case 'p': b.write('ب'); break;
        case 't': b.write('ت'); break;
        case 'l': b.write('ل'); break;
        case 'm': b.write('م'); break;
        case 'n': b.write('ن'); break;
        case 'r': b.write('ر'); break;
        default: b.write(c);
      }
      i++;
    }
    return b.toString();
  }
}


// ======================= 20 جملة بالكلمة (Tatoeba، مجاني) =======================
class FreeExamples {
  static const _skip = {'der', 'die', 'das', 'ein', 'eine', 'einen', 'den', 'dem', 'des', 'zu', 'sich'};

  /// يجلب حتى 20 جملة ألمانية حقيقية فيها الكلمة، مع ترجمتها العربية، من Tatoeba.
  static Future<List<Map<String, String>>> forWord(String word) async {
    final w = word
        .replaceAll(RegExp(r'[.,!?;:„“"()]'), ' ')
        .trim()
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty && !_skip.contains(t.toLowerCase()))
        .join(' ');
    if (w.isEmpty) return [];
    final out = <Map<String, String>>[];
    final seen = <String>{};

    Future<void> fetch(String q, int page) async {
      try {
        final uri = Uri.https('tatoeba.org', '/en/api_v0/search', {
          'from': 'deu',
          'to': 'ara',
          'query': q,
          'orphans': 'no',
          'unapproved': 'no',
          'sort': 'words',
          'word_count_min': '4',
          'word_count_max': '14',
          'page': '$page',
        });
        final res = await http.get(uri).timeout(const Duration(seconds: 10));
        if (res.statusCode != 200) return;
        final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        for (final r in (body['results'] as List? ?? [])) {
          final de = '${r['text'] ?? ''}'.trim();
          if (de.isEmpty || seen.contains(de)) continue;
          String? ar;
          for (final group in (r['translations'] as List? ?? [])) {
            if (group is! List) continue;
            for (final t in group) {
              if (t is Map && t['lang'] == 'ara') {
                ar = '${t['text']}';
                break;
              }
            }
            if (ar != null) break;
          }
          if (ar == null) continue;
          seen.add(de);
          out.add({'de': de, 'ar': ar, 'pron': Translit.sentence(de)});
        }
      } catch (_) {}
    }

    final exact = w.split(' ').map((t) => '=$t').join(' ');
    // الصفحات تُطلب في نفس الوقت بدل واحدة بعد الأخرى
    await Future.wait([for (var p = 1; p <= 3; p++) fetch(exact, p)]);
    if (out.length < 20) await Future.wait([fetch(w, 1), fetch(w, 2)]);
    return out.take(20).toList();
  }
}
