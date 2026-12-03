// يجمع المحرّكات المجانية في نتيجة واحدة بنفس شكل نتيجة Claude.
import 'data_free.dart';
import 'services.dart';
import 'services_free.dart';

class FreeEngine {
  /// ترجمة + تصحيح + نطق + أفعال، مجاناً.
  static Future<Map<String, dynamic>> translateFull(String text, {required bool arToDe}) async {
    // 1) التصحيح (يحتاج إنترنت؛ إذا لم يتوفر نتجاوزه)
    final matches = await FreeCheck.check(text, arToDe ? 'ar' : 'de-DE');
    final corrected = matches.isEmpty ? text : FreeCheck.apply(text, matches);

    // 2) شرح الأخطاء بالعربية
    final notes = <String>[];
    for (final m in matches.take(6)) {
      var msg = m.message;
      if (!arToDe && msg.isNotEmpty) {
        try {
          msg = await FreeTranslate.translate(msg, arToDe: false);
        } catch (_) {}
      }
      final fix = m.replacement == null ? '' : ' ← «${m.replacement}»';
      notes.add('• «${m.original}»$fix: $msg');
    }

    // 3) الترجمة على الهاتف
    final translation = await FreeTranslate.translate(arToDe ? text : corrected, arToDe: arToDe);
    final german = arToDe ? translation : corrected;

    // 4) النطق والأفعال
    return {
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
