import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'data.dart';
import 'screens_practice.dart';
import 'screens_translate.dart';
import 'screens_vocab.dart';
import 'services.dart';
import 'services_free.dart';
import 'screen_center.dart';
import 'widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppState.i.load();
  runApp(const SmdApp());
}

class SmdApp extends StatelessWidget {
  const SmdApp({super.key});

  ThemeData _theme(Brightness b) {
    final dark = b == Brightness.dark;
    final base = ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: ColorScheme.fromSeed(seedColor: C.blue, brightness: b),
      scaffoldBackgroundColor: dark ? const Color(0xFF0E1424) : const Color(0xFFF5F6FA),
    );
    return base.copyWith(
      textTheme: GoogleFonts.ibmPlexSansArabicTextTheme(base.textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: dark ? const Color(0xFF0E1424) : const Color(0xFFF5F6FA),
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: AppState.i,
        builder: (context, _) => MaterialApp(
          title: 'Centre Aicha Priver',
          debugShowCheckedModeBanner: false,
          theme: _theme(Brightness.light),
          darkTheme: _theme(Brightness.dark),
          themeMode: AppState.i.dark ? ThemeMode.dark : ThemeMode.light,
          builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
          home: const Shell(),
        ),
      );
}

/// الهيكل الرئيسي مع شريط التنقل السفلي.
class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(onTab: (i) => setState(() => tab = i)),
      const TranslatorScreen(),
      const CoachScreen(),
      const VocabScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.translate_rounded), label: 'المترجم'),
          NavigationDestination(icon: Icon(Icons.track_changes_rounded), label: 'المدرّب'),
          NavigationDestination(icon: Icon(Icons.photo_library_rounded), label: 'الكلمات'),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onTab});
  final void Function(int) onTab;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: AppState.i,
        builder: (context, _) {
          final done = AppState.i.tasksToday(tasks.length).where((b) => b).length;
          final tip = tips[DateTime.now().day % tips.length];
          return AppPage(
            title: 'Centre Aicha Priver',
            actions: [
              IconButton(
                tooltip: AppState.i.dark ? 'الوضع النهاري' : 'الوضع الليلي',
                onPressed: () => AppState.i.setDark(!AppState.i.dark),
                icon: Icon(AppState.i.dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
              ),
              IconButton(tooltip: 'الإعدادات', onPressed: () => go(context, const SettingsScreen()), icon: const Icon(Icons.settings_rounded)),
            ],
            children: [
              const LangReadyTip(),
              Center(child: Image.asset('assets/icon/logo.png', width: 140, height: 140)),
              HeroCard(children: [
                Text('برنامجك: من الصفر إلى B1 · مهام اليوم $done من ${tasks.length}', style: const TextStyle(color: Color(0xFFC9D2E8), fontSize: 13)),
                const Text('تعلّم الألمانية من العربية، خطوة بخطوة', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(value: done / tasks.length, minHeight: 8, color: C.amber, backgroundColor: const Color(0xFF2C3B5E)),
                ),
                Align(alignment: Alignment.centerRight, child: SizedBox(width: 160, child: BigButton('مهام اليوم', amber: true, onPressed: () => onTab(2)))),
              ]),
              const Text('المهام الرئيسية', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              _taskCard(context, Icons.translate_rounded, '١. المترجم والنطق', 'ترجمة عربي ⇄ ألماني مع النطق الصحيح، تصحيح الأخطاء، و10 أمثلة لكل فعل', () => onTab(1)),
              _taskCard(context, Icons.track_changes_rounded, '٢. المدرّب الشخصي', 'برنامج تعلّم، نصائح يومية، ومهام كل يوم', () => onTab(2)),
              _taskCard(context, Icons.photo_library_rounded, '٣. الكلمات الأساسية', 'كل ما يحتاجه الإنسان مقسّم إلى أجزاء، مع النطق والصوت', () => onTab(3)),
              const Text('تدرّب على المهارات', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.05,
                children: [
                  _tile(context, Icons.forum_rounded, 'محادثات', const ConversationScreen()),
                  _tile(context, Icons.mic_rounded, 'التحدّث', const SpeakingScreen()),
                  _tile(context, Icons.headphones_rounded, 'الاستماع', const ListeningScreen()),
                  _tile(context, Icons.menu_book_rounded, 'القراءة', const ReadingScreen()),
                  _tile(context, Icons.edit_rounded, 'الكتابة', const WritingScreen()),
                  _tile(context, Icons.auto_awesome_rounded, 'القواعد', const GrammarScreen()),
                ],
              ),
              TipBox('نصيحة اليوم: ${tip[0]}', tip[1]),
              const CenterCard(),
            ],
          );
        },
      );

  Widget _taskCard(BuildContext c, IconData i, String t, String d, VoidCallback onTap) => AppCard(onTap: onTap, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(radius: 22, backgroundColor: C.blueBg(c), child: Icon(i, color: C.isDark(c) ? const Color(0xFF9DB4F5) : C.blue)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 4),
              Muted(d),
            ]),
          ),
        ]),
      ]);

  Widget _tile(BuildContext c, IconData i, String t, Widget page) => InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => go(c, page),
        child: Container(
          decoration: BoxDecoration(color: C.card(c), borderRadius: BorderRadius.circular(16)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            CircleAvatar(radius: 21, backgroundColor: C.blueBg(c), child: Icon(i, size: 20, color: C.isDark(c) ? const Color(0xFF9DB4F5) : C.blue)),
            const SizedBox(height: 8),
            Text(t, style: const TextStyle(fontWeight: FontWeight.w600)),
          ]),
        ),
      );
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController key = TextEditingController(text: AppState.i.apiKey);
  bool hide = true;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: AppState.i,
        builder: (context, _) => AppPage(title: 'الإعدادات', children: [
          const LangDownloadCard(),
          AppCard(children: [
            const Text('اختياري: مفتاح Claude API', style: TextStyle(fontWeight: FontWeight.w700)),
            const Muted('التطبيق مجاني بالكامل بدون هذا المفتاح. إذا أضفته تصبح الترجمة والشرح أدق، ويمكن إنشاء أمثلة لأي فعل. المفتاح مدفوع من console.anthropic.com ويبقى على هاتفك فقط. اتركه فارغاً لتبقى مجانياً.'),
            TextField(
              controller: key,
              obscureText: hide,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                hintText: 'sk-ant-...',
                suffixIcon: IconButton(onPressed: () => setState(() => hide = !hide), icon: Icon(hide ? Icons.visibility : Icons.visibility_off)),
              ),
            ),
            BigButton('حفظ المفتاح', icon: Icons.save_rounded, onPressed: () {
              AppState.i.setApiKey(key.text);
              toast(context, 'تم الحفظ');
            }),
          ]),
          AppCard(children: [
            const Text('نموذج الذكاء الاصطناعي', style: TextStyle(fontWeight: FontWeight.w700)),
            const Muted('Sonnet أدق في النطق والشرح، و Haiku أرخص وأسرع.'),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'claude-sonnet-5-5', label: Text('Sonnet')),
                ButtonSegment(value: 'claude-haiku-5-5', label: Text('Haiku')),
              ],
              selected: {AppState.i.model},
              onSelectionChanged: (s) => AppState.i.setModel(s.first),
            ),
          ]),
          AppCard(children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('الوضع الليلي'),
              value: AppState.i.dark,
              onChanged: AppState.i.setDark,
            ),
          ]),
          AppCard(children: [
            const Text('سرعة النطق الافتراضية', style: TextStyle(fontWeight: FontWeight.w700)),
            const SpeedPills(),
            BigButton('جرّب الصوت', outline: true, icon: Icons.volume_up_rounded, onPressed: () => Voice.say('Hallo! Willkommen im Centre Aicha.')),
            const Muted('إذا لم تسمع صوتاً: الإعدادات ← تحويل النص إلى كلام ← ثبّت اللغة الألمانية.'),
          ]),
        ]),
      );
}


/// تنبيه في الشاشة الرئيسية إذا لم تُحمَّل لغتا الترجمة بعد.
class LangReadyTip extends StatefulWidget {
  const LangReadyTip({super.key});
  @override
  State<LangReadyTip> createState() => _LangReadyTipState();
}

class _LangReadyTipState extends State<LangReadyTip> {
  bool? ready;
  @override
  void initState() {
    super.initState();
    FreeTranslate.ready().then((v) {
      if (mounted) setState(() => ready = v);
    }).catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    if (ready != false) return const SizedBox.shrink();
    return InkWell(
      onTap: () => go(context, const SettingsScreen()),
      child: const TipBox('خطوة أولى (مرة واحدة)', 'حمّل لغتي الترجمة العربية والألمانية من الإعدادات. بعدها تعمل الترجمة مجاناً وبدون إنترنت. اضغط هنا.'),
    );
  }
}

/// بطاقة تحميل لغات الترجمة المجانية.
class LangDownloadCard extends StatefulWidget {
  const LangDownloadCard({super.key});
  @override
  State<LangDownloadCard> createState() => _LangDownloadCardState();
}

class _LangDownloadCardState extends State<LangDownloadCard> {
  bool? ready;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    FreeTranslate.ready().then((v) {
      if (mounted) setState(() => ready = v);
    }).catchError((_) {});
  }

  Future<void> download() async {
    setState(() => busy = true);
    try {
      await FreeTranslate.download();
      if (mounted) setState(() => ready = true);
    } catch (e) {
      if (mounted) toast(context, 'تعذّر التحميل: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AppCard(children: [
        const Text('الترجمة المجانية بدون إنترنت', style: TextStyle(fontWeight: FontWeight.w700)),
        const Muted('ترجمة Google على الهاتف: مجانية للجميع. تحتاج تحميل العربية والألمانية مرة واحدة (حوالي 30 م.ب لكل لغة).'),
        if (ready == true)
          const Row(children: [Icon(Icons.check_circle, color: C.green), SizedBox(width: 8), Text('اللغتان محمّلتان. الترجمة تعمل بدون إنترنت.')])
        else
          BigButton('تحميل لغتي الترجمة', busy: busy, icon: Icons.download_rounded, onPressed: download),
        const Muted('تصحيح الأخطاء مجاني أيضاً (LanguageTool) لكنه يحتاج إنترنت.'),
      ]);
}
