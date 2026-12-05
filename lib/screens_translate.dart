import 'package:flutter/material.dart';

import 'data.dart';
import 'data_free.dart';
import 'engine.dart';
import 'services.dart';
import 'widgets.dart';

// ======================= المترجم =======================
class TranslatorScreen extends StatefulWidget {
  const TranslatorScreen({super.key});
  @override
  State<TranslatorScreen> createState() => _TranslatorScreenState();
}

class _TranslatorScreenState extends State<TranslatorScreen> {
  final input = TextEditingController();
  bool arToDe = true;
  bool busy = false;
  bool loadingEx = false;
  bool listening = false;
  String? error;
  Map<String, dynamic>? result;
  String lastInput = '';

  String get src => arToDe ? 'العربية' : 'الألمانية';
  String get tgt => arToDe ? 'الألمانية' : 'العربية';

  Future<void> translate() async {
    final t = input.text.trim();
    final short = t.split(RegExp(r'\s+')).length <= 3;
    if (t.isEmpty) {
      toast(context, 'اكتب نصاً أولاً.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final r = FreeEngine.useClaude
          ? await Ai.json(
          'You are an expert German teacher for Arabic speakers (often Moroccan). Translate '
          '${arToDe ? 'from Arabic (Modern Standard or Moroccan Darija) into natural everyday German' : 'from German into clear Modern Standard Arabic'}.\n'
          'Text: """$t"""\n'
          'Return ONLY JSON with keys: "translation" (the translation, in ${arToDe ? 'German' : 'Arabic'}), '
          '"german" (the correct German sentence: the translation if the source is Arabic, otherwise the corrected German input), '
          '"pron" (that German sentence written in Arabic letters with harakat so an Arab reader pronounces it correctly, e.g. "إِشْ لِيرْنِه دُويْتْش"), '
          '"ipa" (IPA of the German sentence), '
          '"hasErrors" (true if the input text has spelling or grammar mistakes), '
          '"corrected" (the corrected input text in its own language, or ""), '
          '"explanation" (short explanation of each mistake in Arabic, or ""), '
          '"verbs" (array of {"inf": German infinitive, "ar": Arabic meaning, "pron": infinitive in Arabic letters with harakat} for each verb in the German sentence), '
          '"examples" (array of ${short ? 'exactly 20' : '0'} objects {"de": a short natural everyday German sentence (A1–B1) using the German word, "ar": Arabic translation, "pron": the German sentence in Arabic letters with harakat}).')
          : await FreeEngine.translateFull(t, arToDe: arToDe);
      setState(() {
        result = r;
        lastInput = t;
        loadingEx = r['needExamples'] == true;
      });
      if (r['needExamples'] == true) {
        FreeEngine.examplesFor('${r['german'] ?? ''}').then((ex) {
          if (!mounted || !identical(result, r)) return;
          setState(() {
            r['examples'] = ex['examples'];
            r['examplesSource'] = ex['examplesSource'];
            loadingEx = false;
          });
        }).catchError((_) {
          if (mounted) setState(() => loadingEx = false);
        });
      }
    } on AiError catch (e) {
      setState(() => error = e.message);
    } catch (e) {
      setState(() => error = 'تعذّرت الترجمة. أعد المحاولة.\n(تفاصيل: $e)');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> mic() async {
    if (listening) {
      await Ears.stop();
      setState(() => listening = false);
      return;
    }
    final ok = await Ears.listen(arToDe ? 'ar_SA' : 'de_DE', (text, fin) {
      setState(() {
        input.text = text;
        if (fin) listening = false;
      });
    });
    if (!ok) {
      if (mounted) toast(context, 'الميكروفون غير متاح. اسمح للتطبيق باستعماله من إعدادات الهاتف.');
      return;
    }
    setState(() => listening = true);
  }

  Widget _examplesCard(BuildContext context, Map<String, dynamic> r) {
    final ex = (r['examples'] as List).cast<Map>();
    final word = '${r['german'] ?? ''}'.replaceAll(RegExp(r'[.!?]'), '');
    final src = '${r['examplesSource'] ?? ''}';
    return AppCard(children: [
      Text('${ex.length} جملة فيها «$word»', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
      if (src.isNotEmpty) Muted('جمل حقيقية من $src'),
      BigButton('استمع إلى كل الجمل', amber: true, icon: Icons.volume_up_rounded, onPressed: () => Voice.say(ex.map((e) => e['de']).join(' … '))),
      for (var i = 0; i < ex.length; i++) ExampleRow('${ex[i]['de'] ?? ''}', '${ex[i]['ar'] ?? ''}', '${ex[i]['pron'] ?? ''}', number: i + 1),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final r = result;
    final verbs = (r?['verbs'] as List?) ?? [];
    return AppPage(title: 'المترجم', children: [
      AppCard(children: [
        Row(children: [
          Expanded(child: Text(src, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700))),
          IconButton.filled(
            tooltip: 'عكس اتجاه الترجمة',
            style: IconButton.styleFrom(backgroundColor: C.amber, foregroundColor: C.navy),
            onPressed: () => setState(() {
              arToDe = !arToDe;
              if (r != null) input.text = arToDe ? (r['translation'] ?? '') : (r['german'] ?? '');
              result = null;
            }),
            icon: const Icon(Icons.swap_horiz_rounded),
          ),
          Expanded(child: Text(tgt, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700))),
        ]),
      ]),
      AppCard(children: [
        Muted('اكتب النص بـ$src${arToDe ? ' (الفصحى أو الدارجة)' : ''}'),
        TextField(
          controller: input,
          minLines: 2,
          maxLines: 6,
          textDirection: arToDe ? TextDirection.rtl : TextDirection.ltr,
          style: const TextStyle(fontSize: 17),
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        Row(children: [
          Expanded(child: BigButton('ترجم وصحّح', busy: busy, onPressed: translate)),
          const SizedBox(width: 8),
          IconButton.filledTonal(
            tooltip: 'إدخال صوتي',
            onPressed: mic,
            icon: Icon(listening ? Icons.stop_rounded : Icons.mic_rounded, color: listening ? C.red : null),
          ),
        ]),
      ]),
      if (error != null) ErrorBox(error!),
      if (r != null) ...[
        HeroCard(children: [
          Text('الترجمة ($tgt)', style: const TextStyle(color: Color(0xFFC9D2E8), fontSize: 13)),
          arToDe ? De('${r['translation'] ?? ''}', size: 21, color: Colors.white) : Text('${r['translation'] ?? ''}', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFF2C3B5E), borderRadius: BorderRadius.circular(12)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Text('الجملة الألمانية ونطقها بالحروف العربية', style: TextStyle(color: Color(0xFFC9D2E8), fontSize: 12)),
              De('${r['german'] ?? ''}', color: Colors.white),
              Pron('${r['pron'] ?? ''}', size: 17, onDark: true),
              if ((r['ipa'] ?? '').toString().isNotEmpty) De('${r['ipa']}', size: 13, bold: false, color: const Color(0xFFC9D2E8)),
            ]),
          ),
          BigButton('استمع', amber: true, icon: Icons.volume_up_rounded, onPressed: () => Voice.say('${r['german'] ?? ''}')),
          const SpeedPills(onDark: true),
          if (r['free'] == true) const Text('ترجمة مجانية على الهاتف · النطق بالحروف العربية تقريبي', style: TextStyle(color: Color(0xFFC9D2E8), fontSize: 12)),
        ]),
        if (r['hasErrors'] == true && (r['corrected'] ?? '').toString().isNotEmpty)
          AppCard(border: C.red, children: [
            const Text('تصحيح الأخطاء', style: TextStyle(fontWeight: FontWeight.w700)),
            const Muted('كتبتَ:'),
            Text(lastInput, textDirection: arToDe ? TextDirection.rtl : TextDirection.ltr, style: const TextStyle(color: C.red, decoration: TextDecoration.lineThrough)),
            const Muted('الصحيح:'),
            Text('${r['corrected']}', textDirection: arToDe ? TextDirection.rtl : TextDirection.ltr, style: const TextStyle(color: C.green, fontWeight: FontWeight.w700)),
            if ((r['explanation'] ?? '').toString().isNotEmpty)
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: C.soft(context), borderRadius: BorderRadius.circular(10)),
                child: Text('${r['explanation']}', style: const TextStyle(fontSize: 14, height: 1.6)),
              ),
          ])
        else
          const Text('✓ لا توجد أخطاء في جملتك.', style: TextStyle(color: C.green, fontWeight: FontWeight.w600)),
        if (loadingEx && ((r['examples'] as List?) ?? []).isEmpty)
          const AppCard(children: [Row(children: [SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)), SizedBox(width: 10), Expanded(child: Text('كنجيب 20 جملة فيها الكلمة...'))])]),
        if (((r['examples'] as List?) ?? []).isNotEmpty) _examplesCard(context, r),
        if (verbs.isNotEmpty)
          AppCard(children: [
            const Text('الأفعال في هذه الجملة', style: TextStyle(fontWeight: FontWeight.w700)),
            for (final v in verbs)
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: C.soft(context), borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      De('${v['inf'] ?? ''}'),
                      Muted('${v['ar'] ?? ''} · ${v['pron'] ?? ''}'),
                    ]),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: C.blue),
                    onPressed: () => go(context, VerbsScreen(initial: '${v['inf'] ?? ''}')),
                    child: const Text('10 أمثلة'),
                  ),
                ]),
              ),
          ]),
      ],
      if (r == null) BigButton('أمثلة الأفعال', outline: true, icon: Icons.format_list_numbered_rounded, onPressed: () => go(context, const VerbsScreen())),
    ]);
  }
}

// ======================= 10 أمثلة للفعل =======================
class VerbsScreen extends StatefulWidget {
  const VerbsScreen({super.key, this.initial});
  final String? initial;
  @override
  State<VerbsScreen> createState() => _VerbsScreenState();
}

class _VerbsScreenState extends State<VerbsScreen> {
  final q = TextEditingController();
  Map<String, dynamic> verb = Map<String, dynamic>.from(verbGehen);
  bool busy = false;
  String? error;

  @override
  void initState() {
    super.initState();
    if (widget.initial != null && widget.initial!.isNotEmpty) {
      q.text = widget.initial!;
      WidgetsBinding.instance.addPostFrameCallback((_) => load());
    }
  }

  Future<void> load() async {
    final v = q.text.trim();
    if (v.isEmpty) {
      toast(context, 'اكتب فعلاً أولاً.');
      return;
    }
    FocusScope.of(context).unfocus();
    final bank = findVerb(v);
    if (bank != null) {
      setState(() {
        verb = bank.inf == 'gehen' ? Map<String, dynamic>.from(verbGehen) : bank.toMap();
        error = null;
      });
      return;
    }
    if (!FreeEngine.useClaude) {
      setState(() => error = 'هذا الفعل ليس في القائمة المجانية بعد. اختر فعلاً من القائمة أسفل الصفحة، أو أضف مفتاح Claude الاختياري في الإعدادات لأي فعل.');
      return;
    }
    final key = 'verb-${v.toLowerCase()}';
    final cached = AppState.i.cacheGet(key);
    if (cached != null) {
      setState(() => verb = cached);
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final r = await Ai.json('You are a German teacher for Arabic speakers. The learner gave this verb (German or Arabic): "$v". Use the German infinitive. '
          'Return ONLY JSON: {"inf": German infinitive, "ar": Arabic meaning, "pron": infinitive in Arabic letters with harakat, '
          '"conj": {"ich": "ich …", "du": "du …", "er": "er …", "wir": "wir …", "ihr": "ihr …", "sie": "sie …"} present tense full forms, '
          '"prat": "ich …" Präteritum, "perf": "ich habe/bin …" Perfekt, '
          '"examples": exactly 10 objects {"de": a short natural sentence from everyday life (A1–B1) using the verb, "ar": Arabic translation, "pron": the German sentence in Arabic letters with harakat showing exact pronunciation}}.');
      if (r['examples'] is! List) throw AiError('رد غير مفهوم. أعد المحاولة.');
      AppState.i.cacheSet(key, r);
      setState(() => verb = r);
    } on AiError catch (e) {
      setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final conj = (verb['conj'] as Map?) ?? {};
    final ex = (verb['examples'] as List?) ?? [];
    return AppPage(title: 'أمثلة الأفعال', children: [
      AppCard(children: [
        const Muted('اكتب أي فعل بالألمانية أو بالعربية'),
        TextField(controller: q, decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'مثال: lernen أو يأكل')),
        BigButton('اعرض 10 أمثلة', busy: busy, onPressed: load),
      ]),
      if (error != null) ErrorBox(error!),
      HeroCard(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${verb['inf'] ?? ''}', textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
              Pron('${verb['pron'] ?? ''}', onDark: true),
            ]),
          ),
          Flexible(child: Text('${verb['ar'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w600))),
        ]),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
          childAspectRatio: 2.6,
          children: [
            for (final k in ['ich', 'du', 'er', 'wir', 'ihr', 'sie'])
              Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                child: Text('${conj[k] ?? ''}', textDirection: TextDirection.ltr, style: const TextStyle(color: C.navy, fontSize: 13)),
              ),
          ],
        ),
        Text('الماضي: ${verb['prat'] ?? ''} · الماضي التام: ${verb['perf'] ?? ''}', style: const TextStyle(color: Color(0xFFC9D2E8), fontSize: 13)),
        const SpeedPills(onDark: true),
        BigButton('استمع إلى الأمثلة العشرة', amber: true, icon: Icons.volume_up_rounded, onPressed: () => Voice.say(ex.map((e) => e['de']).join(' … '))),
      ]),
      for (var i = 0; i < ex.length; i++) ExampleRow('${ex[i]['de'] ?? ''}', '${ex[i]['ar'] ?? ''}', '${ex[i]['pron'] ?? ''}', number: i + 1),
      const Text('الأفعال المتوفرة مجاناً', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final b in verbBank)
          ActionChip(
            label: Text('${b.inf} · ${b.ar}'),
            onPressed: () {
              q.text = b.inf;
              load();
            },
          ),
      ]),
    ]);
  }
}
