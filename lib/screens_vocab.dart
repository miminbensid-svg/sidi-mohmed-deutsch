import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'services.dart';
import 'widgets.dart';

// ======================= بيانات الكلمات (assets/vocab.json) =======================
class Vocab {
  static Map<String, dynamic>? _data;

  static Future<Map<String, dynamic>> load() async {
    if (_data != null) return _data!;
    final s = await rootBundle.loadString('assets/vocab.json');
    _data = jsonDecode(s) as Map<String, dynamic>;
    return _data!;
  }

  static List<Map<String, dynamic>> words(Map<String, dynamic> d, String id) =>
      ((d['words'] as Map)[id] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
}

const catIcons = <String, IconData>{
  'body': Icons.accessibility_new_rounded,
  'family': Icons.family_restroom_rounded,
  'feelings': Icons.mood_rounded,
  'jobs': Icons.badge_rounded,
  'house': Icons.home_rounded,
  'food': Icons.restaurant_rounded,
  'clothes': Icons.checkroom_rounded,
  'colors': Icons.palette_rounded,
  'numbers': Icons.pin_rounded,
  'animals': Icons.pets_rounded,
  'nature': Icons.park_rounded,
  'city': Icons.directions_bus_rounded,
  'work': Icons.work_rounded,
  'school': Icons.school_rounded,
  'time': Icons.schedule_rounded,
  'weather': Icons.wb_cloudy_rounded,
  'health': Icons.local_hospital_rounded,
  'shop': Icons.shopping_bag_rounded,
  'free': Icons.sports_soccer_rounded,
};

const wordIcons = <String, IconData>{
  'kopf': Icons.face_rounded,
  'haar': Icons.face_3_rounded,
  'auge': Icons.visibility_rounded,
  'ohr': Icons.hearing_rounded,
  'nase': Icons.air_rounded,
  'mund': Icons.sentiment_satisfied_alt_rounded,
  'zahn': Icons.mood_rounded,
  'hand': Icons.back_hand_rounded,
  'finger': Icons.touch_app_rounded,
  'arm': Icons.fitness_center_rounded,
  'bein': Icons.directions_walk_rounded,
  'fuss': Icons.do_not_step_rounded,
};

Widget wordPic(Map<String, dynamic> w, double size, Color color, {bool photo = true}) {
  final img = w['img'];
  if (photo && img is String && img.isNotEmpty) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.asset(img, fit: BoxFit.cover, width: double.infinity, height: double.infinity, errorBuilder: (_, __, ___) => wordPic(w, size, color, photo: false)),
    );
  }
  final ic = wordIcons[w['icon']];
  if (ic != null) return Icon(ic, size: size, color: color);
  final de = '${w['de'] ?? '?'}';
  return Text(de.isEmpty ? '?' : de.substring(0, 1), style: TextStyle(fontSize: size * 0.7, fontWeight: FontWeight.w700, color: color));
}

// ======================= الأقسام + البحث =======================
class VocabScreen extends StatefulWidget {
  const VocabScreen({super.key});
  @override
  State<VocabScreen> createState() => _VocabScreenState();
}

class _VocabScreenState extends State<VocabScreen> {
  Map<String, dynamic>? data;
  String q = '';

  @override
  void initState() {
    super.initState();
    Vocab.load().then((d) {
      if (mounted) setState(() => data = d);
    });
  }

  @override
  Widget build(BuildContext context) {
    final d = data;
    if (d == null) return const AppPage(title: 'الكلمات الأساسية', children: [Center(child: CircularProgressIndicator())]);
    final cats = (d['cats'] as List).cast<Map>();
    final total = cats.fold<int>(0, (n, c) => n + Vocab.words(d, '${c['id']}').length);
    final query = q.trim().toLowerCase();
    final results = <MapEntry<String, Map<String, dynamic>>>[];
    if (query.isNotEmpty) {
      for (final c in cats) {
        for (final w in Vocab.words(d, '${c['id']}')) {
          if ('${w['de']}'.toLowerCase().contains(query) || '${w['ar']}'.contains(q.trim())) results.add(MapEntry('${c['id']}', w));
        }
      }
    }
    return AppPage(title: 'الكلمات الأساسية', children: [
      HeroCard(children: [
        Text('$total كلمة في ${cats.length} قسماً', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
        const Text('لكل كلمة: الأداة بلونها، الجمع، النطق بالحروف العربية، الصوت، وجملة من الحياة اليومية.', style: TextStyle(color: Color(0xFFC9D2E8), fontSize: 13)),
      ]),
      TextField(
        decoration: const InputDecoration(border: OutlineInputBorder(), prefixIcon: Icon(Icons.search), hintText: 'ابحث عن كلمة بالعربية أو بالألمانية'),
        onChanged: (v) => setState(() => q = v),
      ),
      if (query.isNotEmpty) ...[
        Muted('${results.length} نتيجة'),
        for (final r in results.take(60))
          InkWell(
            onTap: () {
              final c = cats.firstWhere((c) => c['id'] == r.key);
              final list = Vocab.words(d, r.key);
              go(context, CategoryScreen(id: r.key, title: '${c['ar']}', titleDe: '${c['de']}', words: list, start: list.indexWhere((x) => x['de'] == r.value['de'])));
            },
            child: ExampleRow('${r.value['art']} ${r.value['de']}', '${r.value['ar']}', '${r.value['pron']}'),
          ),
      ] else
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.25,
          children: [
            for (final c in cats)
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => go(context, CategoryScreen(id: '${c['id']}', title: '${c['ar']}', titleDe: '${c['de']}', words: Vocab.words(d, '${c['id']}'))),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: C.card(context), borderRadius: BorderRadius.circular(16)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                    CircleAvatar(radius: 22, backgroundColor: C.blueBg(context), child: Icon(catIcons[c['id']] ?? Icons.category_rounded, color: C.isDark(context) ? const Color(0xFF9DB4F5) : C.blue)),
                    const SizedBox(height: 8),
                    Text('${c['ar']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text('${c['de']}', textDirection: TextDirection.ltr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: C.muted(context))),
                    Muted('${Vocab.words(d, '${c['id']}').length} كلمة', size: 11),
                  ]),
                ),
              ),
          ],
        ),
    ]);
  }
}

// ======================= قسم واحد: صورة + كلمة + نطق =======================
class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key, required this.id, required this.title, required this.titleDe, required this.words, this.start = 0});
  final String id, title, titleDe;
  final List<Map<String, dynamic>> words;
  final int start;
  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  late int sel = widget.start < 0 ? 0 : widget.start;

  @override
  Widget build(BuildContext context) {
    final list = widget.words;
    if (list.isEmpty) return AppPage(title: widget.title, children: const [Muted('لا توجد كلمات في هذا القسم بعد.')]);
    final w = list[sel.clamp(0, list.length - 1).toInt()];
    final art = '${w['art'] ?? 'der'}';
    final heroArt = art == 'der' ? C.derD : art == 'die' ? C.dieD : C.dasD;
    final hasImg = w['img'] is String && '${w['img']}'.isNotEmpty;
    return AppPage(title: widget.title, children: [
      Muted('${widget.titleDe} · ${list.length} كلمة'),
      HeroCard(children: [
        if (hasImg)
          AspectRatio(aspectRatio: 1.25, child: ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.asset('${w['img']}', fit: BoxFit.cover))),
        Row(children: [
          if (!hasImg) Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            alignment: Alignment.center,
            child: wordPic(w, 60, C.navy),
          ),
          if (!hasImg) const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text.rich(
                TextSpan(children: [TextSpan(text: art, style: TextStyle(color: heroArt)), TextSpan(text: ' ${w['de'] ?? ''}')]),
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
        Row(children: [
          Expanded(child: BigButton('السابقة', outline: true, onPressed: sel > 0 ? () => setState(() => sel--) : null)),
          const SizedBox(width: 10),
          Expanded(child: BigButton('التالية', amber: true, onPressed: sel < list.length - 1 ? () => setState(() => sel++) : null)),
        ]),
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
        children: [for (var i = 0; i < list.length; i++) _wordCard(context, list[i], i)],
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
              clipBehavior: Clip.antiAlias,
              child: wordPic(w, 52, col),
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
