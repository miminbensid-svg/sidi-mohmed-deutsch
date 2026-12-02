import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// حالة التطبيق: الوضع الليلي، سرعة الصوت، مفتاح API، النقاط، والذاكرة المحلية.
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState i = AppState._();

  late SharedPreferences _p;
  bool dark = false;
  double rate = 1.0;
  String apiKey = '';
  String model = 'claude-sonnet-5-5';
  int points = 0;

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    dark = _p.getBool('dark') ?? false;
    rate = _p.getDouble('rate') ?? 1.0;
    apiKey = _p.getString('apiKey') ?? '';
    model = _p.getString('model') ?? 'claude-sonnet-5-5';
    points = _p.getInt('points') ?? 0;
  }

  void setDark(bool v) {
    dark = v;
    _p.setBool('dark', v);
    notifyListeners();
  }

  void setRate(double v) {
    rate = v;
    _p.setDouble('rate', v);
    notifyListeners();
  }

  void setApiKey(String v) {
    apiKey = v.trim();
    _p.setString('apiKey', apiKey);
    notifyListeners();
  }

  void setModel(String v) {
    model = v;
    _p.setString('model', v);
    notifyListeners();
  }

  void addPoints(int n) {
    points += n;
    _p.setInt('points', points);
    notifyListeners();
  }

  // ---------- ذاكرة محلية لنتائج الذكاء الاصطناعي ----------
  Map<String, dynamic>? cacheGet(String key) {
    final s = _p.getString('cache:$key');
    if (s == null) return null;
    try {
      return jsonDecode(s) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  void cacheSet(String key, Map<String, dynamic> value) {
    _p.setString('cache:$key', jsonEncode(value));
  }

  // ---------- مهام اليوم ----------
  String get _todayKey {
    final d = DateTime.now();
    return 'tasks:${d.year}-${d.month}-${d.day}';
  }

  List<bool> tasksToday(int n) {
    final s = _p.getStringList(_todayKey) ?? [];
    return List.generate(n, (i) => i < s.length && s[i] == '1');
  }

  void toggleTask(int i, int n) {
    final t = tasksToday(n);
    t[i] = !t[i];
    _p.setStringList(_todayKey, t.map((b) => b ? '1' : '0').toList());
    notifyListeners();
  }

  // ---------- إجابات تمارين القواعد ----------
  int? grammarAnswer(String key) => _p.getInt('g:$key');
  void setGrammarAnswer(String key, int v) {
    _p.setInt('g:$key', v);
    notifyListeners();
  }
}

/// النطق الألماني على الهاتف (بدون إنترنت إذا كان الصوت الألماني مثبتاً).
class Voice {
  static final FlutterTts _tts = FlutterTts();
  static bool _ready = false;

  static Future<void> say(String text) async {
    if (!_ready) {
      await _tts.setLanguage('de-DE');
      await _tts.awaitSpeakCompletion(false);
      _ready = true;
    }
    await _tts.stop();
    // في flutter_tts القيمة 0.5 هي السرعة العادية، لذلك نضرب السرعة المختارة في 0.5
    await _tts.setSpeechRate(AppState.i.rate * 0.5);
    await _tts.speak(text);
  }

  static Future<void> stop() => _tts.stop();
}

/// التعرّف على الكلام من الميكروفون.
class Ears {
  static final SpeechToText _stt = SpeechToText();
  static bool _ready = false;

  static bool get listening => _stt.isListening;

  static Future<bool> init() async {
    if (!_ready) {
      _ready = await _stt.initialize();
    }
    return _ready;
  }

  /// locale: 'de_DE' للألمانية أو 'ar_SA' للعربية
  static Future<bool> listen(String locale, void Function(String text, bool isFinal) onText) async {
    if (!await init()) return false;
    await _stt.listen(
      localeId: locale,
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 4),
      onResult: (r) => onText(r.recognizedWords, r.finalResult),
    );
    return true;
  }

  static Future<void> stop() => _stt.stop();
}

class AiError implements Exception {
  AiError(this.message);
  final String message;
  @override
  String toString() => message;
}

/// الاتصال بـ Claude API (يحتاج إنترنت ومفتاح API من console.anthropic.com).
class Ai {
  static Future<Map<String, dynamic>> json(String prompt) async {
    final key = AppState.i.apiKey;
    if (key.isEmpty) {
      throw AiError('أضف مفتاح API في الإعدادات أولاً (أيقونة الترس في الشاشة الرئيسية).');
    }
    http.Response res;
    try {
      res = await http
          .post(
            Uri.parse('https://api.anthropic.com/v1/messages'),
            headers: {
              'x-api-key': key,
              'anthropic-version': '2023-06-01',
              'content-type': 'application/json',
            },
            body: jsonEncode({
              'model': AppState.i.model,
              'max_tokens': 3000,
              'messages': [
                {'role': 'user', 'content': prompt}
              ],
            }),
          )
          .timeout(const Duration(seconds: 90));
    } on TimeoutException {
      throw AiError('انتهى وقت الانتظار. تحقّق من الإنترنت وأعد المحاولة.');
    } catch (_) {
      throw AiError('لا يوجد اتصال بالإنترنت.');
    }
    if (res.statusCode == 401) throw AiError('مفتاح API غير صحيح. راجعه في الإعدادات.');
    if (res.statusCode == 429) throw AiError('طلبات كثيرة في وقت قصير. انتظر قليلاً ثم أعد المحاولة.');
    if (res.statusCode == 400 || res.statusCode == 404) {
      throw AiError('اسم النموذج غير صالح أو الرصيد غير كافٍ. راجع الإعدادات وحسابك في Anthropic.');
    }
    if (res.statusCode != 200) throw AiError('خطأ من الخادم (${res.statusCode}). أعد المحاولة.');

    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final text = (body['content'] as List)
        .where((c) => c['type'] == 'text')
        .map((c) => c['text'] as String)
        .join();
    final a = text.indexOf('{');
    final b = text.lastIndexOf('}');
    if (a < 0 || b < a) throw AiError('رد غير مفهوم. أعد المحاولة.');
    try {
      return jsonDecode(text.substring(a, b + 1)) as Map<String, dynamic>;
    } catch (_) {
      throw AiError('رد غير مفهوم. أعد المحاولة.');
    }
  }
}
