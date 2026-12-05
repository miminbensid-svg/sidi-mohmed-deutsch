import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data.dart';
import 'data_free.dart';
import 'engine.dart';
import 'screens_vocab.dart';
import 'services.dart';
import 'widgets.dart';

// ======================= المدرّب =======================
class CoachScreen extends StatelessWidget {
  const CoachScreen({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: AppState.i,
        builder: (context, _) {
          final done = AppState.i.tasksToday(tasks.length);
          final pages = <Widget>[const VocabScreen(), const ListeningScreen(), const ConversationScreen(), const SpeakingScreen(), const GrammarScreen()];
          final tipColors = [C.tipBg(context), C.blueBg(context), C.okBg(context)];
          return AppPage(title: 'المدرّب الشخصي', children: [
            AppCard(children: [
              const Text('خطّتك من الصفر إلى B1 (45 دقيقة يومياً)', style: TextStyle(fontWeight: FontWeight.w700)),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (final p in plan)
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: C.soft(context), borderRadius: BorderRadius.circular(12)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(p[0], style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        Muted(p[1], size: 12),
                        const SizedBox(height: 4),
                        Text(p[2], style: const TextStyle(fontSize: 12)),
                      ]),
                    ),
                  ),
              ]),
            ]),
            AppCard(children: [
              Row(children: [
                const Expanded(child: Text('مهام اليوم', style: TextStyle(fontWeight: FontWeight.w700))),
                Text('${done.where((b) => b).length} من ${tasks.length}', style: const TextStyle(color: C.green, fontWeight: FontWeight.w600)),
              ]),
              for (var i = 0; i < tasks.length; i++)
                Row(children: [
                  Checkbox(value: done[i], activeColor: C.green, shape: const CircleBorder(), onChanged: (_) => AppState.i.toggleTask(i, tasks.length)),
                  Expanded(
                    child: InkWell(
                      onTap: () => go(context, pages[i]),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(children: [Expanded(child: Text(tasks[i][0])), Muted(tasks[i][1])]),
                      ),
                    ),
                  ),
                ]),
            ]),
            const Text('نصائح المدرّب', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            for (var i = 0; i < tips.length; i++) TipBox('${i + 1}. ${tips[i][0]}', tips[i][1], color: tipColors[i % 3]),
          ]);
        },
      );
}

// ======================= المحادثات =======================
class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key});
  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  int place = 0;
  Map<String, dynamic> conv = Map<String, dynamic>.from(bakery);
  bool busy = false;
  String? error;

  Future<void> pick(int i) async {
    setState(() {
      place = i;
      error = null;
    });
    if (i == 0) {
      setState(() => conv = Map<String, dynamic>.from(bakery));
      return;
    }
    if (freeDialogues.containsKey(i)) {
      setState(() => conv = dialogueMap(i));
    }
  }

  @override
  Widget build(BuildContext context) {
    final lines = (conv['lines'] as List?) ?? [];
    return AppPage(title: 'محادثات حقيقية', children: [
      const Muted('كما يتكلّم الألمان فعلاً. اختر موقفاً:'),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (var i = 0; i < places.length; i++)
          ChoiceChip(label: Text(places[i][0]), selected: place == i, selectedColor: C.amber, onSelected: (_) => pick(i)),
      ]),
      if (busy) const Row(children: [SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 3)), SizedBox(width: 10), Text('جارٍ إنشاء محادثة جديدة…')]),
      if (error != null) ErrorBox(error!),
      AppCard(children: [
        Text('${conv['title'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w700)),
        for (final l in lines) _bubble(context, l as Map),
      ]),
      const SpeedPills(),
      BigButton('استمع للمحادثة', amber: true, icon: Icons.volume_up_rounded, onPressed: () => Voice.say(lines.map((l) => l['de']).join(' … '))),
      BigButton('تدرّب على النطق', onPressed: () => go(context, const SpeakingScreen())),
    ]);
  }

  Widget _bubble(BuildContext c, Map l) {
    final me = l['who'] == 'B';
    return Align(
      alignment: me ? Alignment.centerLeft : Alignment.centerRight,
      child: GestureDetector(
        onTap: () => Voice.say('${l['de'] ?? ''}'),
        child: Container(
          constraints: BoxConstraints(maxWidth: MediaQuery.of(c).size.width * 0.78),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: me ? C.hero(c) : C.soft(c), borderRadius: BorderRadius.circular(14)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(me ? 'أنت' : 'الطرف الآخر', style: TextStyle(fontSize: 11, color: me ? const Color(0xFFC9D2E8) : C.muted(c))),
            De('${l['de'] ?? ''}', size: 15, color: me ? Colors.white : null),
            Text('${l['ar'] ?? ''}', style: TextStyle(fontSize: 14, color: me ? Colors.white : null)),
            Pron('${l['pron'] ?? ''}', size: 13, onDark: me),
          ]),
        ),
      ),
    );
  }
}

// ======================= التحدّث =======================
class SpeakingScreen extends StatefulWidget {
  const SpeakingScreen({super.key});
  @override
  State<SpeakingScreen> createState() => _SpeakingScreenState();
}

class _SpeakingScreenState extends State<SpeakingScreen> {
  int idx = 0;
  bool rec = false;
  String heard = '';
  List<MapEntry<String, bool>>? words;

  static List<String> norm(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'[.,!?;:„“"’]'), '').split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

  void score(String text) {
    final got = norm(text).toSet();
    final target = speakSentences[idx].de.split(' ');
    words = [for (final t in target) MapEntry(t, got.contains(norm(t).isEmpty ? '' : norm(t).first))];
  }

  Future<void> toggle() async {
    if (rec) {
      await Ears.stop();
      setState(() => rec = false);
      return;
    }
    setState(() {
      heard = '';
      words = null;
    });
    final ok = await Ears.listen('de_DE', (text, fin) {
      setState(() {
        heard = text;
        score(text);
        if (fin) rec = false;
      });
    });
    if (!ok) {
      if (mounted) toast(context, 'الميكروفون غير متاح. اسمح للتطبيق باستعماله من إعدادات الهاتف.');
      return;
    }
    setState(() => rec = true);
  }

  @override
  Widget build(BuildContext context) {
    final s = speakSentences[idx];
    final w = words;
    final pct = w == null || w.isEmpty ? 0 : (w.where((e) => e.value).length * 100 ~/ w.length);
    return AppPage(title: 'التدرّب على التحدّث', children: [
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (var i = 0; i < speakSentences.length; i++)
          ChoiceChip(
            label: Text('${i + 1}'),
            selected: i == idx,
            selectedColor: C.amber,
            onSelected: (_) => setState(() {
              idx = i;
              words = null;
              heard = '';
            }),
          ),
      ]),
      AppCard(children: [
        const Muted('قل هذه الجملة'),
        De(s.de, size: 22),
        Text(s.ar),
        Pron(s.pron, size: 16),
        const SpeedPills(),
        BigButton('استمع أولاً', outline: true, icon: Icons.volume_up_rounded, onPressed: () => Voice.say(s.de)),
      ]),
      Center(
        child: Column(children: [
          SizedBox(
            width: 96,
            height: 96,
            child: FilledButton(
              style: FilledButton.styleFrom(shape: const CircleBorder(), backgroundColor: rec ? C.red : C.blue, padding: EdgeInsets.zero),
              onPressed: toggle,
              child: Icon(rec ? Icons.stop_rounded : Icons.mic_rounded, size: 42, color: Colors.white),
            ),
          ),
          const SizedBox(height: 8),
          Muted(rec ? 'جارٍ الاستماع… اضغط للإيقاف' : 'اضغط وتكلّم بالألمانية'),
        ]),
      ),
      if (heard.isNotEmpty) Muted('سمعتُ: $heard'),
      if (w != null && heard.isNotEmpty)
        AppCard(children: [
          Row(children: [
            const Expanded(child: Text('نتيجة نطقك', style: TextStyle(fontWeight: FontWeight.w700))),
            Text('$pct%', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: pct >= 70 ? C.green : C.red)),
          ]),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Wrap(spacing: 6, runSpacing: 6, children: [
              for (final e in w)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: e.value ? C.okBg(context) : C.badBg(context), borderRadius: BorderRadius.circular(10)),
                  child: Text(e.key, style: TextStyle(fontWeight: FontWeight.w700, color: e.value ? C.green : C.red)),
                ),
            ]),
          ),
          Muted(pct >= 70 ? 'ممتاز! انتقل إلى الجملة التالية.' : 'الكلمات الحمراء لم تُفهم جيداً. استمع ببطء (0.5×) ثم أعد المحاولة.'),
        ]),
    ]);
  }
}

// ======================= الاستماع =======================
class ListeningScreen extends StatefulWidget {
  const ListeningScreen({super.key});
  @override
  State<ListeningScreen> createState() => _ListeningScreenState();
}

class _ListeningScreenState extends State<ListeningScreen> {
  int clip = 0;
  bool showText = false;

  @override
  Widget build(BuildContext context) {
    final c = clips[clip];
    return AppPage(title: 'التدرّب على الاستماع', children: [
      SegmentedButton<int>(
        segments: [for (var i = 0; i < clips.length; i++) ButtonSegment(value: i, label: Text(clips[i].title))],
        selected: {clip},
        onSelectionChanged: (s) => setState(() {
          clip = s.first;
          showText = false;
        }),
      ),
      HeroCard(children: [
        const Text('استمع جيداً ثم أجب. ابدأ ببطء.', style: TextStyle(color: Color(0xFFC9D2E8), fontSize: 13)),
        BigButton('تشغيل المقطع', amber: true, icon: Icons.play_arrow_rounded, onPressed: () => Voice.say(c.lines.map((l) => l[0]).join(' … '))),
        const SpeedPills(onDark: true),
      ]),
      AppCard(key: ValueKey('clip$clip'), children: [
        const De('Hast du alles verstanden?', size: 17),
        const Muted('هل فهمت كل شيء؟'),
        for (var k = 0; k < c.questions.length; k++)
          QuizQuestion(number: k + 1, de: c.questions[k].de, ar: c.questions[k].ar, options: c.questions[k].options, answer: c.questions[k].answer),
      ]),
      BigButton(showText ? 'إخفاء النص' : 'أظهر النص المكتوب', outline: true, onPressed: () => setState(() => showText = !showText)),
      if (showText)
        AppCard(children: [
          for (final l in c.lines) Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [De('– ${l[0]}', size: 15), Muted(l[1])]),
        ]),
    ]);
  }
}

// ======================= القراءة =======================
class ReadingScreen extends StatefulWidget {
  const ReadingScreen({super.key});
  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen> {
  int sel = 1;
  @override
  Widget build(BuildContext context) {
    final words = readingText.split(' ');
    final g = readingGloss[sel]!;
    return AppPage(title: 'التدرّب على القراءة', children: [
      AppCard(children: [
        Row(children: [const Expanded(child: De(readingTitle, size: 18)), SayButton(readingText)]),
        const Muted('اضغط على الكلمة المسطّرة لترى معناها ونطقها'),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(spacing: 6, runSpacing: 4, children: [
            for (var i = 0; i < words.length; i++)
              GestureDetector(
                onTap: readingGloss.containsKey(i) ? () => setState(() => sel = i) : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                  decoration: BoxDecoration(
                    color: i == sel ? C.amber : null,
                    borderRadius: BorderRadius.circular(6),
                    border: readingGloss.containsKey(i) ? const Border(bottom: BorderSide(color: C.blue, width: 2)) : null,
                  ),
                  child: Text(words[i], style: TextStyle(fontSize: 19, color: i == sel ? C.navy : null)),
                ),
              ),
          ]),
        ),
      ]),
      HeroCard(children: [
        Row(children: [Expanded(child: De(g[0], size: 22, color: Colors.white)), SayButton(g[0].replaceAll(' … ', ' '))]),
        Text(g[1], style: const TextStyle(fontSize: 16)),
        Pron(g[2], onDark: true),
        Text(g[3], style: const TextStyle(color: Color(0xFFC9D2E8), fontSize: 13)),
      ]),
      AppCard(children: [
        const De('Hast du den Text verstanden?', size: 17),
        const Muted('هل فهمت النص؟'),
        for (var k = 0; k < readingQuestions.length; k++)
          QuizQuestion(number: k + 1, de: readingQuestions[k].de, ar: readingQuestions[k].ar, options: readingQuestions[k].options, answer: readingQuestions[k].answer),
      ]),
    ]);
  }
}

// ======================= الكتابة =======================
class WritingScreen extends StatefulWidget {
  const WritingScreen({super.key});
  @override
  State<WritingScreen> createState() => _WritingScreenState();
}

class _WritingScreenState extends State<WritingScreen> {
  int idx = 0;
  final ans = TextEditingController();
  bool busy = false;
  bool showModel = false;
  String? error;
  Map<String, dynamic>? result;

  static String norm(String s) => s.toLowerCase().replaceAll(RegExp(r'[.,!?;:]'), '').replaceAll(RegExp(r'\s+'), ' ').trim();

  void insert(String ch) {
    final sel = ans.selection;
    final t = ans.text;
    final start = sel.start < 0 ? t.length : sel.start;
    final end = sel.end < 0 ? t.length : sel.end;
    ans.value = TextEditingValue(text: t.replaceRange(start, end, ch), selection: TextSelection.collapsed(offset: start + ch.length));
  }

  Future<void> check() async {
    final a = ans.text.trim();
    if (a.isEmpty) {
      toast(context, 'اكتب إجابتك أولاً.');
      return;
    }
    final w = writingTasks[idx];
    FocusScope.of(context).unfocus();
    if (norm(a) == norm(w[1])) {
      setState(() => result = {'correct': true, 'corrected': w[1], 'explanation': 'أحسنت! إجابتك مطابقة تماماً.'});
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final r = FreeEngine.useClaude
          ? await Ai.json('A learner (Arabic speaker) translates into German: "${w[0]}". Reference answer: "${w[1]}". Learner wrote: "$a". '
              'Accept any correct natural alternative. Return ONLY JSON: {"correct": boolean, "corrected": the best correct German sentence close to the learner\'s version, '
              '"explanation": short explanation in Arabic of each mistake, or short praise if correct}.')
          : await FreeEngine.checkWriting(a, w[1]);
      setState(() => result = r);
    } on AiError catch (e) {
      setState(() => error = e.message);
    } catch (_) {
      setState(() => error = 'تعذّر التحقق الآن. تحقّق من الإنترنت أو قارن مع الإجابة النموذجية.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = writingTasks[idx];
    final r = result;
    final ok = r?['correct'] == true;
    return AppPage(title: 'التدرّب على الكتابة', children: [
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (var i = 0; i < writingTasks.length; i++)
          ChoiceChip(
            label: Text('${i + 1}'),
            selected: i == idx,
            selectedColor: C.amber,
            onSelected: (_) => setState(() {
              idx = i;
              ans.clear();
              result = null;
              showModel = false;
              error = null;
            }),
          ),
      ]),
      AppCard(children: [
        Muted('التمرين ${idx + 1} من ${writingTasks.length} · اكتب بالألمانية'),
        Text(w[0], style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
        TextField(controller: ans, textDirection: TextDirection.ltr, minLines: 2, maxLines: 4, style: const TextStyle(fontSize: 17), decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'إجابتك')),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(children: [
            for (final ch in ['ä', 'ö', 'ü', 'ß', 'Ä', 'Ö', 'Ü'])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 44)),
                    onPressed: () => insert(ch),
                    child: Text(ch, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
          ]),
        ),
        BigButton('تحقّق من إجابتي', busy: busy, onPressed: check),
        BigButton(showModel ? 'إخفاء الإجابة النموذجية' : 'أظهر الإجابة النموذجية', outline: true, onPressed: () => setState(() => showModel = !showModel)),
      ]),
      if (error != null) ErrorBox(error!),
      if (showModel) ExampleRow(w[1], w[0], ''),
      if (r != null)
        AppCard(color: ok ? C.okBg(context) : C.badBg(context), children: [
          Text(ok ? 'إجابة صحيحة' : 'تحتاج إلى تصحيح', style: TextStyle(fontWeight: FontWeight.w700, color: ok ? C.green : C.red)),
          De('${r['corrected'] ?? ''}'),
          Text('${r['explanation'] ?? ''}', style: const TextStyle(fontSize: 14, height: 1.6)),
        ]),
      const TipBox('التدرّج', 'ابدأ بالجمل القصيرة، ثم الجمل الأطول، ثم اكتب رسالة قصيرة عن يومك وتحقّق منها في المترجم.'),
    ]);
  }
}

// ======================= القواعد من A1 إلى B2 =======================
class GrammarScreen extends StatefulWidget {
  const GrammarScreen({super.key});
  @override
  State<GrammarScreen> createState() => _GrammarScreenState();
}

class _GrammarScreenState extends State<GrammarScreen> {
  static List<Map<String, dynamic>>? _cache;
  List<Map<String, dynamic>>? data = _cache;
  String lvl = 'A1';
  int n = 1;
  static const levels = ['A1', 'A2', 'B1', 'B2'];

  @override
  void initState() {
    super.initState();
    if (data == null) {
      rootBundle.loadString('assets/grammar.json').then((s) {
        final list = (jsonDecode(s) as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
        _cache = list;
        if (mounted) setState(() => data = list);
      });
    }
  }

  Map<String, dynamic> lesson(int k) => data!.firstWhere((l) => l['n'] == k);

  void open(int k) => setState(() {
        n = k;
        lvl = '${lesson(k)['lvl']}';
      });

  @override
  Widget build(BuildContext context) {
    if (data == null) {
      return const AppPage(title: 'القواعد Grammatik', children: [Center(child: CircularProgressIndicator())]);
    }
    return ListenableBuilder(
      listenable: AppState.i,
      builder: (context, _) {
        final l = lesson(n);
        final inLevel = data!.where((x) => x['lvl'] == lvl).toList();
        final ex = (l['x'] as List).cast<Map>();
        final covered = <int>{for (final x in ex) ...(x['t'] as List).cast<int>()}.toList()..sort();
        return AppPage(
          title: 'القواعد Grammatik',
          actions: [
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Chip(label: Text('${AppState.i.points} نقطة'), backgroundColor: C.tipBg(context)),
            ),
          ],
          children: [
            SegmentedButton<String>(
              segments: [for (final v in levels) ButtonSegment(value: v, label: Text(v))],
              selected: {lvl},
              showSelectedIcon: false,
              onSelectionChanged: (sel) => setState(() {
                lvl = sel.first;
                n = data!.firstWhere((x) => x['lvl'] == lvl)['n'] as int;
              }),
            ),
            Muted('${inLevel.length} درساً في المستوى $lvl · المجموع ${data!.length} درساً من A1 إلى B2'),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final x in inLevel)
                ChoiceChip(
                  showCheckmark: false,
                  label: Text('${x['n']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  selected: n == x['n'],
                  selectedColor: C.amber,
                  onSelected: (_) => open(x['n'] as int),
                ),
            ]),
            HeroCard(children: [
              Text('الدرس $n · ${l['lvl']}', style: const TextStyle(color: C.amber, fontWeight: FontWeight.w600, fontSize: 13)),
              Text('${l['t']}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              De('${l['d']}', size: 14, bold: false, color: const Color(0xFFC9D2E8)),
            ]),
            AppCard(children: [
              const Text('ملخص الشرح', style: TextStyle(fontWeight: FontWeight.w700)),
              for (final s in (l['s'] as List)) Text('• $s', style: const TextStyle(fontSize: 15, height: 1.6)),
            ]),
            AppCard(children: [
              const Text('أمثلة من الحياة اليومية', style: TextStyle(fontWeight: FontWeight.w700)),
              const SpeedPills(),
              for (final e in (l['e'] as List)) ExampleRow('${e['de']}', '${e['ar']}', '${e['pr']}'),
            ]),
            Text('تمارين الدرس $n', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            Muted(covered.length == 1 ? 'التمارين تعتمد على هذا الدرس.' : 'هذه التمارين تجمع هذا الدرس مع دروس سابقة. اضغط على أي درس لمراجعته:'),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final k in covered)
                ActionChip(
                  label: Text('د$k ${lesson(k)['t']}', style: TextStyle(fontSize: 12, color: k == n ? C.navy : C.green)),
                  backgroundColor: k == n ? C.amber : C.okBg(context),
                  onPressed: () => open(k),
                ),
            ]),
            for (var k = 0; k < ex.length; k++) _exercise(context, ex[k], 'g2-$n-$k', k),
            Row(children: [
              if (n > 1) Expanded(child: BigButton('الدرس السابق', outline: true, onPressed: () => open(n - 1))),
              if (n > 1 && n < data!.length) const SizedBox(width: 10),
              if (n < data!.length) Expanded(child: BigButton('الدرس التالي', onPressed: () => open(n + 1))),
            ]),
          ],
        );
      },
    );
  }

  Widget _exercise(BuildContext c, Map x, String key, int k) {
    final a = AppState.i.grammarAnswer(key);
    final right = x['a'] as int;
    final opts = (x['o'] as List).cast<String>();
    final tags = (x['t'] as List).cast<int>();
    return AppCard(children: [
      Row(children: [
        Expanded(child: Text('التمرين ${k + 1}', style: TextStyle(fontWeight: FontWeight.w700, color: C.muted(c)))),
        Chip(label: Text(tags.map((t) => 'د$t').join(' + '), style: const TextStyle(fontSize: 12)), backgroundColor: C.blueBg(c)),
      ]),
      De('${x['q']}', size: 17),
      Muted('${x['ar']}'),
      for (var j = 0; j < opts.length; j++)
        OptionTile(
          de: opts[j],
          state: a == j ? (j == right ? 1 : -1) : 0,
          onTap: () {
            if (j == right && a != right) AppState.i.addPoints(10);
            AppState.i.setGrammarAnswer(key, j);
          },
        ),
    ]);
  }
}
