import 'package:flutter/material.dart';

import 'data.dart';
import 'data_free.dart';
import 'services.dart';
import 'widgets.dart';

// ======================= الكلمات الأساسية: الأقسام =======================
class VocabScreen extends StatelessWidget {
  const VocabScreen({super.key});

  @override
  Widget build(BuildContext context) => AppPage(title: 'الكلمات الأساسية', children: [
        const HeroCard(children: [
          Text('كل ما يحتاجه الإنسان، مقسّم إلى أجزاء', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
          Text('لكل كلمة: الأداة بلونها، الجمع، النطق بالحروف العربية، الصوت، وجملة من الحياة اليومية.', style: TextStyle(color: Color(0xFFC9D2E8), fontSize: 13)),
        ]),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.35,
          children: [
            for (final c in cats)
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => go(context, CategoryScreen(cat: c)),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: C.card(context), borderRadius: BorderRadius.circular(16)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                    CircleAvatar(radius: 22, backgroundColor: C.blueBg(context), child: Icon(c.icon, color: C.isDark(context) ? const Color(0xFF9DB4F5) : C.blue)),
                    const SizedBox(height: 8),
                    Text(c.ar, style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text(c.de, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 12, color: C.muted(context))),
                  ]),
                ),
              ),
          ],
        ),
      ]);
}

// ======================= قسم واحد: صورة + كلمة + نطق =======================
class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key, required this.cat});
  final Cat cat;
  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  List<Map<String, dynamic>>? words;
  int sel = 0;
  bool busy = false;
  String? error;

  @override
  void initState() {
    super.initState();
    if (widget.cat.id == 'body') {
      words = bodyWords.map((w) => Map<String, dynamic>.from(w)).toList();
    } else {
      words = vocabFor(widget.cat.id);
      final c = AppState.i.cacheGet('cat-${widget.cat.id}');
      if ((words == null || words!.isEmpty) && c != null && c['words'] is List) {
        words = (c['words'] as List).map((w) => Map<String, dynamic>.from(w as Map)).toList();
      }
    }
  }

  Future<void> generate() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final r = await Ai.json('List 12 essential everyday German nouns for the topic "${widget.cat.de}" (${widget.cat.ar}) for Arabic-speaking beginners. '
          'Return ONLY JSON: {"words": [{"art": "der" or "die" or "das", "de": noun without article, "pl": plural with article (e.g. "die Tische") or "—", '
          '"ar": Arabic meaning, "pron": article and noun in Arabic letters with harakat, "ex": a short everyday German sentence with the noun, "exAr": Arabic translation}]}.');
      if (r['words'] is! List) throw AiError('رد غير مفهوم. أعد المحاولة.');
      AppState.i.cacheSet('cat-${widget.cat.id}', r);
      setState(() => words = (r['words'] as List).map((w) => Map<String, dynamic>.from(w as Map)).toList());
    } on AiError catch (e) {
      setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget pic(BuildContext c, Map<String, dynamic> w, double size, Color color) {
    final ic = bodyIcons[w['icon']];
    if (ic != null) return Icon(ic, size: size, color: color);
    final de = '${w['de'] ?? '?'}';
    return Text(de.isEmpty ? '?' : de.substring(0, 1), style: TextStyle(fontSize: size * 0.7, fontWeight: FontWeight.w700, color: color));
  }

  @override
  Widget build(BuildContext context) {
    final list = words;
    if (list == null || list.isEmpty) {
      return AppPage(title: widget.cat.ar, children: [
        HeroCard(children: [
          Text(widget.cat.ar, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          De(widget.cat.de, size: 14, bold: false, color: const Color(0xFFC9D2E8)),
        ]),
        if (error != null) ErrorBox(error!),
        if (AppState.i.apiKey.isNotEmpty) BigButton('أنشئ كلمات هذا القسم', busy: busy, icon: Icons.auto_awesome_rounded, onPressed: generate),
        const Muted('تُنشأ الكلمات بالذكاء الاصطناعي مرة واحدة ثم تُحفظ على هاتفك وتعمل بدون إنترنت.'),
      ]);
    }
    final w = list[sel.clamp(0, list.length - 1).toInt()];
    final art = '${w['art'] ?? 'der'}';
    final heroArt = art == 'der' ? C.derD : art == 'die' ? C.dieD : C.dasD;
    return AppPage(title: widget.cat.ar, children: [
      HeroCard(children: [
        Row(children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            alignment: Alignment.center,
            child: pic(context, w, 60, C.navy),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text.rich(
                TextSpan(children: [
                  TextSpan(text: art, style: TextStyle(color: heroArt)),
                  TextSpan(text: ' ${w['de'] ?? ''}'),
                ]),
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white),
              ),
              Text('${w['ar'] ?? ''}', style: const TextStyle(fontSize: 17)),
              Pron('${w['pron'] ?? ''}', onDark: true),
              De('Plural: ${w['pl'] ?? ''}', size: 13, bold: false, color: const Color(0xFFC9D2E8)),
            ]),
          ),
        ]),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: const Color(0xFF2C3B5E), borderRadius: BorderRadius.circular(12)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            De('${w['ex'] ?? ''}', size: 15, color: Colors.white),
            Text('${w['exAr'] ?? ''}', style: const TextStyle(color: Color(0xFFC9D2E8), fontSize: 13)),
          ]),
        ),
        const SpeedPills(onDark: true),
        BigButton('استمع للكلمة والجملة', amber: true, icon: Icons.volume_up_rounded, onPressed: () => Voice.say('$art ${w['de'] ?? ''}. ${w['ex'] ?? ''}')),
      ]),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text('● der مذكّر', style: TextStyle(color: C.art(context, 'der'), fontWeight: FontWeight.w600)),
        const SizedBox(width: 14),
        Text('● die مؤنث', style: TextStyle(color: C.art(context, 'die'), fontWeight: FontWeight.w600)),
        const SizedBox(width: 14),
        Text('● das محايد', style: TextStyle(color: C.art(context, 'das'), fontWeight: FontWeight.w600)),
      ]),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.82,
        children: [
          for (var i = 0; i < list.length; i++) _wordCard(context, list[i], i),
        ],
      ),
    ]);
  }

  Widget _wordCard(BuildContext c, Map<String, dynamic> w, int i) {
    final art = '${w['art'] ?? 'der'}';
    final col = C.art(c, art);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        setState(() => sel = i);
        Voice.say('$art ${w['de'] ?? ''}');
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: C.card(c),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: i == sel ? C.amber : Colors.transparent, width: 2),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(color: C.soft(c), borderRadius: BorderRadius.circular(12)),
              alignment: Alignment.center,
              child: pic(c, w, 52, col),
            ),
          ),
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(children: [TextSpan(text: art, style: TextStyle(color: col)), TextSpan(text: ' ${w['de'] ?? ''}')]),
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          Text('${w['ar'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14)),
          Text('${w['pron'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: C.pron(c))),
        ]),
      ),
    );
  }
}
