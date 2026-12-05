// يجمع المحرّكات المجانية في نتيجة واحدة بنفس شكل نتيجة Claude.
import 'data_free.dart';
import 'services.dart';
import 'services_free.dart';

class FreeEngine {
  /// ترجمة + تصحيح + نطق + أفعال، مجاناً. الجمل (examples) تُجلب بعدها عبر [examplesFor].
  static Future<Map<String, dynamic>> translateFull(String text, {required bool arToDe}) async {
    // التصحيح والترجمة يشتغلان في نفس الوقت
    final checkF = FreeCheck.check(text, arToDe ? 'ar' : 'de-DE');
    final transF = FreeTranslate.translate(text, arToDe: arToDe);
    final matches = await checkF;
    final corrected = matches.isEmpty ? text : FreeCheck.apply(text, matches);
    var translation = await transF;
    if (!arToDe && corrected != text) {
      try {
        translation = await FreeTranslate.translate(corrected, arToDe: false);
      } catch (_) {}
    }
    final german = arToDe ? translation : corrected;

    // شرح الأخطاء بالعربية (كلها في نفس الوقت)
    final notes = await Future.wait([
      for (final m in matches.take(6))
        () async {
          var msg = m.message;
          if (!arToDe && msg.isNotEmpty) {
            try {
              msg = await FreeTranslate.translate(msg, arToDe: false);
            } catch (_) {}
          }
          final fix = m.replacement == null ? '' : ' ← «${m.replacement}»';
          return '• «${m.original}»$fix: $msg';
        }()
    ]);

    return {
      'examples': <Map<String, String>>[],
      'examplesSource': '',
      'needExamples': text.trim().split(RegExp(r'\s+')).length <= 3,
      'translation': translation,
      'german': german,
      'pron': Translit.sentence(german),
      'ipa': '',
      'hasErrors': matches.isNotEmpty && corrected != text,
      'corrected': corrected,
      'explanation': notes.join('\n'),
      'verbs': [
        for (final v in verbsInSentence(german)) {'inf': v.inf, 'ar': v.ar, 'pron': Translit.sentence(v.inf)}
      ],
      'free': true,
    };
  }

  /// 20 جملة بالكلمة (تُعرض بعد ظهور الترجمة).
  static Future<Map<String, dynamic>> examplesFor(String german) async {
    var examples = await FreeExamples.forWord(german);
    var source = 'Tatoeba (CC BY 2.0 FR)';
    if (examples.isEmpty) {
      final v = findVerb(german.replaceAll(RegExp(r'[.!?]'), ''));
      if (v != null) {
        examples = [
          for (final e in v.examples) {'de': e.split('|')[0], 'ar': e.split('|')[1], 'pron': Translit.sentence(e.split('|')[0])}
        ];
      }
      source = '';
    }
    return {'examples': examples, 'examplesSource': source};
  }

  /// تصحيح جملة ألمانية كتبها المتعلّم في تمرين الكتابة.
  static Future<Map<String, dynamic>> checkWriting(String answer, String model) async {
    final matches = await FreeCheck.check(answer, 'de-DE');
    if (matches.isEmpty) {
      return {
        'correct': true,
        'corrected': answer,
        'explanation': 'لا توجد أخطاء إملائية أو نحوية. قارن جملتك مع الإجابة النموذجية: $model',
      };
    }
    final notes = <String>[];
    for (final m in matches.take(6)) {
      var msg = m.message;
      try {
        msg = await FreeTranslate.translate(msg, arToDe: false);
      } catch (_) {}
      notes.add('• «${m.original}»${m.replacement == null ? '' : ' ← «${m.replacement}»'}: $msg');
    }
    return {
      'correct': false,
      'corrected': FreeCheck.apply(answer, matches),
      'explanation': '${notes.join('\n')}\nالإجابة النموذجية: $model',
    };
  }

  static bool get useClaude => AppState.i.apiKey.isNotEmpty;
}
