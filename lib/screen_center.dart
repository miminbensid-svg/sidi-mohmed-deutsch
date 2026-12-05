import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'widgets.dart';

// ======================= معلومات عن المركز =======================
class CenterInfo {
  static const name = 'Centre Aicha';
  static const city = 'الراشيدية، المغرب';
  static const address = 'حي تجزئة، الراشيدية 52000، المغرب';
  static const phone = '+212715370631';
  static const phoneShown = '+212 7 15 37 06 31';
  static const map = 'https://maps.app.goo.gl/GkcXWm5uoj9nwnHM9';
  static const whatsapp = 'https://wa.me/212715370631';
}

Future<void> _open(BuildContext c, Uri u) async {
  final ok = await launchUrl(u, mode: LaunchMode.externalApplication).catchError((_) => false);
  if (!ok && c.mounted) toast(c, 'ما قدرتش نحلّ هادشي فهاد التيليفون.');
}

class CenterCard extends StatelessWidget {
  const CenterCard({super.key});
  @override
  Widget build(BuildContext context) => AppCard(onTap: () => go(context, const CenterScreen()), children: [
        Row(children: [
          CircleAvatar(radius: 24, backgroundColor: C.blueBg(context), child: Icon(Icons.school_rounded, color: C.isDark(context) ? const Color(0xFF9DB4F5) : C.blue)),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('عن المركز', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              Text('Centre Aicha · ${CenterInfo.city}', style: TextStyle(fontSize: 13)),
            ]),
          ),
          const Icon(Icons.chevron_left_rounded),
        ]),
      ]);
}

class CenterScreen extends StatelessWidget {
  const CenterScreen({super.key});

  Widget _row(BuildContext c, IconData i, String t, String v, {bool ltr = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(i, size: 22, color: C.amber),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Muted(t, size: 12),
              Text(v, textDirection: ltr ? TextDirection.ltr : null, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            ]),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) => AppPage(title: 'عن المركز', children: [
        Center(child: Image.asset('assets/icon/logo.png', width: 120, height: 120)),
        const HeroCard(children: [
          Text('Centre Aicha', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          Text('مركز لتعليم اللغات في الراشيدية', style: TextStyle(fontSize: 16)),
          Text('دروس اللغات مع أساتذة كيشرحو بالواضح وكيعاونو التلاميذ خطوة بخطوة، فجو مريح ومشجّع على القراية.', style: TextStyle(color: Color(0xFFC9D2E8), fontSize: 13)),
        ]),
        AppCard(children: [
          _row(context, Icons.location_on_rounded, 'العنوان', CenterInfo.address),
          _row(context, Icons.phone_rounded, 'الهاتف', CenterInfo.phoneShown, ltr: true),
          _row(context, Icons.star_rounded, 'تقييم Google', '4.9 من 5 (48 تقييم)'),
          _row(context, Icons.schedule_rounded, 'أوقات العمل', 'اتصل بالمركز لمعرفة الأوقات'),
        ]),
        BigButton('اتصل بالمركز', amber: true, icon: Icons.call_rounded, onPressed: () => _open(context, Uri.parse('tel:${CenterInfo.phone}'))),
        BigButton('راسلهم على واتساب', icon: Icons.chat_rounded, onPressed: () => _open(context, Uri.parse(CenterInfo.whatsapp))),
        BigButton('افتح الموقع على الخريطة', outline: true, icon: Icons.map_rounded, onPressed: () => _open(context, Uri.parse(CenterInfo.map))),
        const TipBox('شنو كيقولو التلاميذ؟', 'الأساتذة صبّارين وكيشرحو مزيان، والجو ديال القراية مريح ومشجّع. بزاف كيقولو بلّي هو من أحسن مراكز اللغات فالراشيدية.'),
      ]);
}
