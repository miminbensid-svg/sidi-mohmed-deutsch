import 'package:flutter/material.dart';

import 'services.dart';

class C {
  static const navy = Color(0xFF14213D);
  static const navy2 = Color(0xFF22305A);
  static const amber = Color(0xFFF5B700);
  static const blue = Color(0xFF1E3A8A);
  static const green = Color(0xFF0F7B4F);
  static const red = Color(0xFFB42318);
  static const der = Color(0xFF1E5BD8);
  static const die = Color(0xFFC2410C);
  static const das = Color(0xFF0F7B4F);
  static const derD = Color(0xFF8FB2FF);
  static const dieD = Color(0xFFFF9F70);
  static const dasD = Color(0xFF4ADE9B);

  static bool isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
  static Color card(BuildContext c) => isDark(c) ? const Color(0xFF182033) : Colors.white;
  static Color bg(BuildContext c) => isDark(c) ? const Color(0xFF0E1424) : const Color(0xFFF5F6FA);
  static Color soft(BuildContext c) => isDark(c) ? const Color(0xFF0E1424) : const Color(0xFFF5F6FA);
  static Color muted(BuildContext c) => isDark(c) ? const Color(0xFFA3ACC2) : const Color(0xFF5B6478);
  static Color pron(BuildContext c) => isDark(c) ? const Color(0xFFF5C84C) : const Color(0xFF8A5A00);
  static Color hero(BuildContext c) => isDark(c) ? navy2 : navy;
  static Color okBg(BuildContext c) => isDark(c) ? const Color(0xFF12352A) : const Color(0xFFE3F4EC);
  static Color badBg(BuildContext c) => isDark(c) ? const Color(0xFF3D1C18) : const Color(0xFFFDEBE7);
  static Color tipBg(BuildContext c) => isDark(c) ? const Color(0xFF3A2F10) : const Color(0xFFFFF4D1);
  static Color blueBg(BuildContext c) => isDark(c) ? const Color(0xFF1F2B4D) : const Color(0xFFE8EDFB);

  static Color art(BuildContext c, String a) {
    final d = isDark(c);
    if (a == 'der') return d ? derD : der;
    if (a == 'die') return d ? dieD : die;
    return d ? dasD : das;
  }
}

/// نص ألماني: من اليسار إلى اليمين لكن محاذى لليمين مع باقي الواجهة.
class De extends StatelessWidget {
  const De(this.text, {super.key, this.size = 16, this.bold = true, this.color});
  final String text;
  final double size;
  final bool bold;
  final Color? color;
  @override
  Widget build(BuildContext context) => Text(
        text,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.right,
        style: TextStyle(fontSize: size, fontWeight: bold ? FontWeight.w700 : FontWeight.w400, color: color),
      );
}

class Muted extends StatelessWidget {
  const Muted(this.text, {super.key, this.size = 13});
  final String text;
  final double size;
  @override
  Widget build(BuildContext context) => Text(text, style: TextStyle(fontSize: size, color: C.muted(context)));
}

class Pron extends StatelessWidget {
  const Pron(this.text, {super.key, this.size = 14, this.onDark = false});
  final String text;
  final double size;
  final bool onDark;
  @override
  Widget build(BuildContext context) => Text(text,
      style: TextStyle(fontSize: size, color: onDark ? C.amber : C.pron(context), fontWeight: onDark ? FontWeight.w600 : FontWeight.w400));
}

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.children, this.color, this.onTap, this.border});
  final List<Widget> children;
  final Color? color;
  final VoidCallback? onTap;
  final Color? border;
  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color ?? C.card(context),
        borderRadius: BorderRadius.circular(18),
        border: border != null ? Border.all(color: border!, width: 1.5) : null,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _gap(children, 10)),
    );
    if (onTap == null) return box;
    return InkWell(borderRadius: BorderRadius.circular(18), onTap: onTap, child: box);
  }
}

/// البطاقة الكحلية الكبيرة.
class HeroCard extends StatelessWidget {
  const HeroCard({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: C.hero(context), borderRadius: BorderRadius.circular(20)),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: Colors.white),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _gap(children, 10)),
        ),
      );
}

List<Widget> _gap(List<Widget> w, double g) {
  final out = <Widget>[];
  for (var i = 0; i < w.length; i++) {
    if (i > 0) out.add(SizedBox(height: g));
    out.add(w[i]);
  }
  return out;
}

/// صفحة قابلة للتمرير بمسافات موحّدة.
class AppPage extends StatelessWidget {
  const AppPage({super.key, required this.title, required this.children, this.actions});
  final String title;
  final List<Widget> children;
  final List<Widget>? actions;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)), actions: actions),
        body: SafeArea(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: _gap(children, 14)),
        ),
      );
}

class SayButton extends StatelessWidget {
  const SayButton(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
        tooltip: 'استمع',
        onPressed: () => Voice.say(text),
        icon: const Icon(Icons.volume_up_rounded),
      );
}

class BigButton extends StatelessWidget {
  const BigButton(this.label, {super.key, this.onPressed, this.icon, this.amber = false, this.busy = false, this.outline = false});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool amber;
  final bool busy;
  final bool outline;
  @override
  Widget build(BuildContext context) {
    final child = busy
        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 3))
        : Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
            Flexible(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
          ]);
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    if (outline) {
      return OutlinedButton(
        onPressed: busy ? null : onPressed,
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50), shape: shape),
        child: child,
      );
    }
    return FilledButton(
      onPressed: busy ? null : onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        shape: shape,
        backgroundColor: amber ? C.amber : C.blue,
        foregroundColor: amber ? C.navy : Colors.white,
      ),
      child: child,
    );
  }
}

/// أزرار سرعة النطق الأربع.
class SpeedPills extends StatelessWidget {
  const SpeedPills({super.key, this.onDark = false});
  final bool onDark;
  static const rates = [0.5, 0.75, 1.0, 1.25];
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: AppState.i,
        builder: (context, _) => Row(
          children: [
            for (final r in rates)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: ChoiceChip(
                    showCheckmark: false,
                    label: Text('${r == 1.0 ? '1' : r}×', textAlign: TextAlign.center),
                    selected: AppState.i.rate == r,
                    selectedColor: C.amber,
                    labelStyle: TextStyle(
                      color: AppState.i.rate == r ? C.navy : (onDark ? Colors.white : null),
                      fontWeight: FontWeight.w600,
                    ),
                    backgroundColor: onDark ? Colors.transparent : null,
                    onSelected: (_) => AppState.i.setRate(r),
                  ),
                ),
              ),
          ],
        ),
      );
}

/// سطر مثال: ألماني + عربي + نطق + زر صوت.
class ExampleRow extends StatelessWidget {
  const ExampleRow(this.de, this.ar, this.pron, {super.key, this.number});
  final String de, ar, pron;
  final int? number;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: C.soft(context), borderRadius: BorderRadius.circular(12)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (number != null)
            Padding(
              padding: const EdgeInsets.only(left: 10, top: 2),
              child: CircleAvatar(radius: 14, backgroundColor: C.blueBg(context), child: Text('$number', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))),
            ),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              De(de),
              const SizedBox(height: 2),
              Text(ar, style: const TextStyle(fontSize: 15)),
              const SizedBox(height: 2),
              Pron(pron),
            ]),
          ),
          SayButton(de),
        ]),
      );
}

class ErrorBox extends StatelessWidget {
  const ErrorBox(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: C.badBg(context), borderRadius: BorderRadius.circular(12)),
        child: Text(text, style: TextStyle(color: C.isDark(context) ? const Color(0xFFF8907F) : C.red)),
      );
}

class TipBox extends StatelessWidget {
  const TipBox(this.title, this.text, {super.key, this.color});
  final String title, text;
  final Color? color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: color ?? C.tipBg(context), borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: C.pron(context))),
          const SizedBox(height: 4),
          Text(text, style: const TextStyle(fontSize: 14, height: 1.6)),
        ]),
      );
}

/// سؤال اختيار من متعدد: السؤال بالألمانية وتحته الترجمة العربية.
class QuizQuestion extends StatefulWidget {
  const QuizQuestion({super.key, required this.number, required this.de, required this.ar, required this.options, required this.answer});
  final int number;
  final String de, ar;
  final List<List<String>> options; // [ألماني، عربي]
  final int answer;
  @override
  State<QuizQuestion> createState() => _QuizQuestionState();
}

class _QuizQuestionState extends State<QuizQuestion> {
  int? picked;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Divider(),
        De('${widget.number}. ${widget.de}'),
        Muted(widget.ar),
        const SizedBox(height: 6),
        for (var j = 0; j < widget.options.length; j++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: OptionTile(
              de: widget.options[j][0],
              ar: widget.options[j].length > 1 ? widget.options[j][1] : '',
              state: picked == j ? (j == widget.answer ? 1 : -1) : 0,
              onTap: () => setState(() => picked = j),
            ),
          ),
      ]);
}

class OptionTile extends StatelessWidget {
  const OptionTile({super.key, required this.de, this.ar = '', required this.state, required this.onTap});
  final String de, ar;
  final int state; // 1 صحيح، -1 خطأ، 0 لم يُختر
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final bg = state == 1 ? C.okBg(context) : state == -1 ? C.badBg(context) : C.card(context);
    final bd = state == 1 ? C.green : state == -1 ? C.red : Theme.of(context).dividerColor;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 50),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: bd)),
        child: Row(children: [
          Expanded(child: De(de, size: 15)),
          if (ar.isNotEmpty) ...[const SizedBox(width: 8), Muted(ar)],
          if (state == 1) const Padding(padding: EdgeInsets.only(right: 6), child: Icon(Icons.check_circle, color: C.green, size: 20)),
        ]),
      ),
    );
  }
}

void go(BuildContext context, Widget page) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

void toast(BuildContext context, String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
