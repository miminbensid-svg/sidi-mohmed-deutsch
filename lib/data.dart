// كل المحتوى الثابت للتطبيق: يعمل بدون إنترنت.
import 'package:flutter/material.dart';

class Ex {
  const Ex(this.de, this.ar, this.pron);
  final String de, ar, pron;
}

// ---------------- الفعل gehen (مثال جاهز) ----------------
const verbGehen = {
  'inf': 'gehen',
  'ar': 'يذهب / يمشي',
  'pron': 'غِيهِن',
  'conj': {'ich': 'ich gehe', 'du': 'du gehst', 'er': 'er geht', 'wir': 'wir gehen', 'ihr': 'ihr geht', 'sie': 'sie gehen'},
  'prat': 'ich ging',
  'perf': 'ich bin gegangen',
  'examples': [
    {'de': 'Ich gehe jeden Morgen zur Arbeit.', 'ar': 'أذهب إلى العمل كل صباح.', 'pron': 'إِشْ غِيهِه يِيدِن مُورْغِن تْسُور أَرْبَايْت'},
    {'de': 'Gehst du heute einkaufen?', 'ar': 'هل تذهب للتسوّق اليوم؟', 'pron': 'غِيهْسْت دُو هُويْتِه آيْنْكَاوْفِن؟'},
    {'de': 'Wir gehen am Wochenende ins Kino.', 'ar': 'نذهب إلى السينما في عطلة نهاية الأسبوع.', 'pron': 'فِيرْ غِيهِن آم فُوخِنْ إِنْدِه إِنْس كِينُو'},
    {'de': 'Wie geht es dir?', 'ar': 'كيف حالك؟', 'pron': 'فِي غِيهْت إِس دِيرْ؟'},
    {'de': 'Er geht zu Fuß nach Hause.', 'ar': 'يذهب إلى البيت مشياً.', 'pron': 'إِيرْ غِيهْت تْسُو فُوس نَاخ هَاوْزِه'},
    {'de': 'Lass uns spazieren gehen!', 'ar': 'هيا نتمشّى!', 'pron': 'لَاس أُنْس شْبَاتْسِيرِن غِيهِن'},
    {'de': 'Ich bin gestern früh ins Bett gegangen.', 'ar': 'ذهبت إلى النوم باكراً أمس.', 'pron': 'إِشْ بِين غِيسْتِرْن فْرُوه إِنْس بِيت غِغَانْغِن'},
    {'de': 'Das geht leider nicht.', 'ar': 'للأسف، هذا غير ممكن.', 'pron': 'دَاس غِيهْت لَايْدَر نِشْت'},
    {'de': 'Gehen Sie bitte geradeaus.', 'ar': 'امشِ مستقيماً من فضلك.', 'pron': 'غِيهِن زِي بِيتِه غِرَادِه آوْس'},
    {'de': 'Die Kinder gehen in die Schule.', 'ar': 'الأطفال يذهبون إلى المدرسة.', 'pron': 'دِي كِينْدَر غِيهِن إِن دِي شُولِه'},
  ],
};

// ---------------- المدرّب ----------------
const tasks = [
  ['10 كلمات جديدة مع النطق', '8 د'],
  ['استماع: في السوق', '10 د'],
  ['محادثة حقيقية: في المخبز', '10 د'],
  ['نطق جملة جديدة', '7 د'],
  ['درس قواعد وتمارينه', '10 د'],
];

const tips = [
  ['تكلّم من اليوم الأول', 'لا تنتظر أن تتقن القواعد. جمل قصيرة مثل Ich heiße… و Ich komme aus… تكفي للبداية.'],
  ['المراجعة المتباعدة', 'راجع الكلمة بعد يوم، ثم بعد 3 أيام، ثم أسبوع. هكذا تبقى في الذاكرة الطويلة.'],
  ['الفعل في المكان الثاني', 'في الجملة الخبرية يأتي الفعل دائماً ثانياً: Heute gehe ich ins Kino.'],
  ['احفظ الاسم مع أداته', 'لا تحفظ Tisch وحدها بل der Tisch. الأداة جزء من الكلمة.'],
  ['استمع كل يوم', 'ابدأ بسرعة 0.75× ثم ارفعها تدريجياً حتى تفهم السرعة العادية.'],
];

const plan = [
  ['A1', 'الشهر 1–2', 'التحيّات، التعريف بالنفس، الأرقام، الأدوات'],
  ['A2', 'الشهر 3–4', 'الماضي، المواعيد، العمل والسكن'],
  ['B1', 'الشهر 5–6', 'الرأي، الرسائل الرسمية، المحادثة الحرّة'],
];

// ---------------- المحادثات ----------------
// [المتكلّم A أو B، ألماني، عربي، نطق]
const bakery = {
  'title': 'في المخبز · Beim Bäcker',
  'lines': [
    {'who': 'A', 'de': 'Morgen! Was darf’s sein?', 'ar': 'صباح الخير! ماذا تريد؟', 'pron': 'مُورْغِن! فَاس دَارْفْس زَايْن؟'},
    {'who': 'B', 'de': 'Morgen! Zwei Brötchen, bitte.', 'ar': 'صباح الخير! خبزتان صغيرتان من فضلك.', 'pron': 'مُورْغِن! تْسْفَاي بْرُوتْشِن، بِيتِه'},
    {'who': 'A', 'de': 'Sonst noch was?', 'ar': 'هل تريد شيئاً آخر؟', 'pron': 'زُونْسْت نُوخ فَاس؟'},
    {'who': 'B', 'de': 'Ja, ein Roggenbrot. Geschnitten, bitte.', 'ar': 'نعم، خبز جاودار. مقطّعاً من فضلك.', 'pron': 'يَا، آيْن رُوغِنْبْرُوت. غِشْنِيتِن، بِيتِه'},
    {'who': 'A', 'de': 'Gerne. Das macht 4,20 €.', 'ar': 'بكل سرور. المجموع 4.20 يورو.', 'pron': 'غِيرْنِه. دَاس مَاخْت فِيرْ أُويْرُو تْسْفَانْتْسِيش'},
    {'who': 'B', 'de': 'Kann ich mit Karte zahlen?', 'ar': 'هل يمكنني الدفع بالبطاقة؟', 'pron': 'كَان إِشْ مِيت كَارْتِه تْسَالِن؟'},
    {'who': 'A', 'de': 'Klar! Schönen Tag noch!', 'ar': 'طبعاً! يوماً سعيداً!', 'pron': 'كْلَار! شُونِن تَاك نُوخ!'},
    {'who': 'B', 'de': 'Danke, Ihnen auch. Tschüss!', 'ar': 'شكراً، ولك أيضاً. مع السلامة!', 'pron': 'دَانْكِه، إِينِن آوْخ. تْشُوس!'},
  ],
};

const places = [
  ['المخبز', 'at the bakery'],
  ['عند الطبيب', 'at the doctor (patient with receptionist and doctor)'],
  ['في العمل', 'at work with a colleague'],
  ['المواصلات', 'at the train station buying a ticket'],
  ['السكن', 'calling a landlord about a flat'],
  ['في المطعم', 'ordering in a restaurant'],
  ['في الإدارة', 'at the Bürgeramt registering an address'],
];

// ---------------- التحدّث ----------------
const speakSentences = [
  Ex('Guten Tag! Ich heiße Mohamed.', 'نهارك سعيد! اسمي محمد.', 'غُوتِن تَاك! إِشْ هَايْسِه مُوهَامِد'),
  Ex('Ich möchte einen Termin machen.', 'أريد أن أحجز موعداً.', 'إِشْ مُوشْتِه آيْنِن تِيرْمِين مَاخِن'),
  Ex('Wie viel kostet das?', 'كم ثمن هذا؟', 'فِي فِيل كُوسْتِت دَاس؟'),
  Ex('Ich verstehe das nicht.', 'لا أفهم هذا.', 'إِشْ فِيرْشْتِيهِه دَاس نِشْت'),
  Ex('Können Sie das bitte wiederholen?', 'هل يمكنك أن تعيد ذلك من فضلك؟', 'كُونِن زِي دَاس بِيتِه فِيدَرْهُولِن؟'),
  Ex('Entschuldigung, wo ist der Bahnhof?', 'عفواً، أين محطة القطار؟', 'إِنْتْشُولْدِيغُونْغ، فُو إِسْت دِيرْ بَانْهُوف؟'),
  Ex('Ich wohne seit einem Jahr in Deutschland.', 'أسكن في ألمانيا منذ سنة.', 'إِشْ فُونِه زَايْت آيْنِم يَار إِن دُويْتْشْلَانْت'),
];

// ---------------- الاستماع ----------------
class Q {
  const Q(this.de, this.ar, this.options, this.answer);
  final String de, ar;
  final List<List<String>> options;
  final int answer;
}

class Clip {
  const Clip(this.title, this.lines, this.questions);
  final String title;
  final List<List<String>> lines; // [ألماني، عربي]
  final List<Q> questions;
}

const clips = [
  Clip('في السوق', [
    ['Was kostet ein Kilo Tomaten?', 'كم ثمن كيلو الطماطم؟'],
    ['Zwei Euro fünfzig.', 'يوروان وخمسون سنتاً.'],
    ['Gut, ein Kilo Tomaten, bitte.', 'حسناً، كيلو طماطم من فضلك.'],
  ], [
    Q('Was kauft die Frau?', 'ماذا تشتري المرأة؟', [['Ein Kilo Äpfel', 'كيلو تفاح'], ['Ein Kilo Tomaten', 'كيلو طماطم'], ['Eine Tüte Kartoffeln', 'كيس بطاطس']], 1),
    Q('Wie viel kostet ein Kilo Tomaten?', 'كم ثمن كيلو الطماطم؟', [['1,50 €', '1.50 يورو'], ['2,50 €', '2.50 يورو'], ['3,50 €', '3.50 يورو']], 1),
    Q('Wo ist die Frau?', 'أين توجد المرأة؟', [['Auf dem Markt', 'في السوق'], ['Beim Arzt', 'عند الطبيب'], ['In der Schule', 'في المدرسة']], 0),
  ]),
  Clip('في محطة القطار', [
    ['Entschuldigung, wann fährt der nächste Zug nach Köln?', 'عفواً، متى يغادر القطار التالي إلى كولونيا؟'],
    ['Um vierzehn Uhr zwanzig, von Gleis drei.', 'في الساعة الثانية وعشرين دقيقة ظهراً، من الرصيف ثلاثة.'],
    ['Danke! Wo bekomme ich eine Fahrkarte?', 'شكراً! أين أحصل على تذكرة؟'],
    ['Am Automaten, da vorne links.', 'من الآلة، هناك أمامك على اليسار.'],
  ], [
    Q('Wohin möchte die Person fahren?', 'إلى أين يريد الشخص أن يسافر؟', [['Nach Berlin', 'إلى برلين'], ['Nach Köln', 'إلى كولونيا'], ['Nach Bonn', 'إلى بون']], 1),
    Q('Von welchem Gleis fährt der Zug?', 'من أي رصيف يغادر القطار؟', [['Gleis drei', 'الرصيف ثلاثة'], ['Gleis eins', 'الرصيف واحد'], ['Gleis sieben', 'الرصيف سبعة']], 0),
    Q('Wo bekommt man die Fahrkarte?', 'أين يحصل على التذكرة؟', [['Im Zug', 'في القطار'], ['Im Café', 'في المقهى'], ['Am Automaten', 'من الآلة']], 2),
  ]),
];

// ---------------- القراءة ----------------
const readingTitle = 'Mein Tag';
const readingText = 'Ich stehe um sieben Uhr auf. Dann trinke ich Kaffee und fahre mit dem Bus zur Arbeit. Am Abend koche ich mit meiner Frau.';
// رقم الكلمة في النص ← [الكلمة، المعنى، النطق، ملاحظة]
const readingGloss = {
  1: ['stehe … auf', 'أستيقظ / أنهض', 'شْتِيهِه … آوْف', 'فعل منفصل: aufstehen. الجزء auf ينتقل إلى آخر الجملة.'],
  7: ['trinke', 'أشرب', 'تْرِينْكِه', 'من الفعل trinken.'],
  11: ['fahre', 'أذهب (بوسيلة نقل)', 'فَارِه', 'fahren للمواصلات، و gehen للمشي.'],
  16: ['Arbeit', 'العمل', 'أَرْبَايْت', 'اسم مؤنث: die Arbeit. zur = zu der.'],
  19: ['koche', 'أطبخ', 'كُوخِه', 'من الفعل kochen.'],
};
const readingQuestions = [
  Q('Wann steht er auf?', 'متى يستيقظ؟', [['Um sechs Uhr', 'في السادسة'], ['Um sieben Uhr', 'في السابعة'], ['Um acht Uhr', 'في الثامنة']], 1),
  Q('Wie fährt er zur Arbeit?', 'كيف يذهب إلى العمل؟', [['Mit dem Auto', 'بالسيارة'], ['Mit dem Bus', 'بالحافلة'], ['Mit dem Fahrrad', 'بالدراجة']], 1),
  Q('Was macht er am Abend?', 'ماذا يفعل في المساء؟', [['Er kocht mit seiner Frau.', 'يطبخ مع زوجته.'], ['Er sieht fern.', 'يشاهد التلفاز.'], ['Er trinkt Kaffee.', 'يشرب القهوة.']], 0),
];

// ---------------- الكتابة ----------------
const writingTasks = [
  ['اسمي محمد.', 'Ich heiße Mohamed.'],
  ['أنا من المغرب وأسكن في برلين.', 'Ich komme aus Marokko und wohne in Berlin.'],
  ['أشرب القهوة كل صباح.', 'Ich trinke jeden Morgen Kaffee.'],
  ['أين محطة الحافلات؟', 'Wo ist die Bushaltestelle?'],
  ['غداً أذهب إلى الطبيب.', 'Morgen gehe ich zum Arzt.'],
  ['أستيقظ في الساعة السابعة.', 'Ich stehe um sieben Uhr auf.'],
  ['هل يمكنك مساعدتي من فضلك؟', 'Können Sie mir bitte helfen?'],
  ['أريد أن أتعلم الألمانية بسرعة.', 'Ich möchte schnell Deutsch lernen.'],
];

// ---------------- القواعد ----------------
class GEx {
  const GEx(this.q, this.ar, this.options, this.answer, this.tags);
  final String q, ar;
  final List<String> options;
  final int answer;
  final String tags;
}

class Lesson {
  const Lesson(this.title, this.titleDe, this.summary, this.examples, this.exercises);
  final String title, titleDe;
  final List<String> summary;
  final List<Ex> examples;
  final List<GEx> exercises;
}

const lessonNames = ['الأدوات', 'التصريف', 'ترتيب الجملة', 'الأفعال المنفصلة', 'الإعراب'];

const lessons = [
  Lesson('الأدوات der / die / das', 'Artikel', [
    'لكل اسم ألماني أداة: der للمذكّر، die للمؤنث، das للمحايد.',
    'الجمع يأخذ die دائماً: die Kinder، die Freunde.',
    'احفظ الاسم مع أداته دائماً، فهي جزء من الكلمة.',
    'الكلمات المنتهية بـ -ung و -heit و -keit مؤنثة، والمنتهية بـ -chen محايدة.',
  ], [
    Ex('Der Kaffee ist heiß.', 'القهوة ساخنة.', 'دِيرْ كَافِيه إِسْت هَايْس'),
    Ex('Die Tür ist offen.', 'الباب مفتوح.', 'دِي تُورْ إِسْت أُوفِن'),
    Ex('Das Wasser ist kalt.', 'الماء بارد.', 'دَاس فَاسَر إِسْت كَالْت'),
  ], [
    GEx('___ Zeitung liegt auf dem Tisch.', 'الجريدة موجودة على الطاولة.', ['der', 'die', 'das'], 1, 'د1'),
    GEx('___ Kind spielt im Garten.', 'الطفل يلعب في الحديقة.', ['der', 'die', 'das'], 2, 'د1'),
  ]),
  Lesson('تصريف الأفعال في الحاضر', 'Präsens', [
    'احذف -en من المصدر ثم أضف النهاية: ich -e، du -st، er/sie/es -t.',
    'wir -en، ihr -t، sie/Sie -en. مثال: wohnen ← ich wohne، du wohnst.',
    'الفعلان sein و haben شاذّان، احفظهما أولاً: ich bin، ich habe.',
  ], [
    Ex('Ich wohne in Berlin.', 'أسكن في برلين.', 'إِشْ فُونِه إِن بِيرْلِين'),
    Ex('Wo arbeitest du?', 'أين تعمل؟', 'فُو أَرْبَايْتِسْت دُو؟'),
    Ex('Wir haben heute Zeit.', 'عندنا وقت اليوم.', 'فِيرْ هَابِن هُويْتِه تْسَايْت'),
  ], [
    GEx('Woher ___ du?', 'من أين أنت؟', ['komme', 'kommst', 'kommt'], 1, 'د2'),
    GEx('___ Kaffee ___ sehr gut.', 'طعم القهوة جيد جداً.', ['Der … schmeckt', 'Die … schmeckst', 'Das … schmecken'], 0, 'د1 + د2'),
  ]),
  Lesson('الفعل في المكان الثاني', 'Satzstellung', [
    'في الجملة الخبرية يأتي الفعل دائماً في المكان الثاني.',
    'إذا بدأت بالزمن أو المكان ينتقل الفاعل إلى ما بعد الفعل: Heute arbeite ich.',
    'في سؤال W (wo, was, wann) الفعل ثانياً، وفي سؤال نعم/لا الفعل أولاً.',
  ], [
    Ex('Heute arbeite ich nicht.', 'اليوم لا أعمل.', 'هُويْتِه أَرْبَايْتِه إِشْ نِشْت'),
    Ex('Morgen fahren wir nach Hamburg.', 'غداً نسافر إلى هامبورغ.', 'مُورْغِن فَارِن فِيرْ نَاخ هَامْبُورْغ'),
    Ex('Was machst du am Wochenende?', 'ماذا تفعل في عطلة نهاية الأسبوع؟', 'فَاس مَاخْسْت دُو آم فُوخِنْ إِنْدِه؟'),
  ], [
    GEx('اختر الجملة الصحيحة:', 'اليوم لا أعمل.', ['Heute ich arbeite nicht.', 'Heute arbeite ich nicht.', 'Heute arbeite nicht ich.'], 1, 'د3'),
    GEx('اختر الجملة الصحيحة:', 'في عطلة نهاية الأسبوع نزور الأصدقاء.', ['Am Wochenende besuchen wir die Freunde.', 'Am Wochenende wir besuchen die Freunde.', 'Am Wochenende besuchst wir der Freunde.'], 0, 'د1 + د2 + د3'),
  ]),
  Lesson('الأفعال المنفصلة', 'Trennbare Verben', [
    'بعض الأفعال تبدأ ببادئة تنفصل عنها: aufstehen، einkaufen، anrufen، mitkommen.',
    'الجزء الأساسي يُصرَّف ويبقى في المكان الثاني، والبادئة تذهب إلى آخر الجملة.',
    'aufstehen ← Ich stehe um sieben Uhr auf.',
    'البادئة تُنطق بقوة: AUF-stehen، AN-rufen.',
  ], [
    Ex('Ich stehe um sieben Uhr auf.', 'أستيقظ في الساعة السابعة.', 'إِشْ شْتِيهِه أُومْ زِيبِن أُوهْر آوْف'),
    Ex('Rufst du mich später an?', 'هل تتصل بي لاحقاً؟', 'رُوفْسْت دُو مِيشْ شْبِيتَر آن؟'),
    Ex('Kommst du mit?', 'هل تأتي معنا؟', 'كُومْسْت دُو مِيت؟'),
  ], [
    GEx('Ich ___ jeden Tag um sechs Uhr ___.', 'أستيقظ كل يوم في السادسة.', ['stehe … auf', 'aufstehe … —', 'steht … auf'], 0, 'د2 + د4'),
    GEx('Wann ___ du mich ___?', 'متى تتصل بي؟', ['ruft … an', 'rufst … an', 'anrufst … —'], 1, 'د2 + د4'),
    GEx('اختر الجملة الصحيحة:', 'غداً يفتح السوبرماركت باكراً.', ['Morgen der Supermarkt macht früh auf.', 'Morgen aufmacht die Supermarkt früh.', 'Morgen macht der Supermarkt früh auf.'], 2, 'د1 + د2 + د3 + د4'),
    GEx('___ Kinder ___ heute ___.', 'الأطفال يأتون معنا اليوم.', ['Die … kommen … mit', 'Das … kommt … mit', 'Der … mitkommen … —'], 0, 'د1 + د2 + د4'),
  ]),
  Lesson('حالات الإعراب: Akkusativ و Dativ', 'Akkusativ & Dativ', [
    'المفعول به (Akkusativ): يتغيّر المذكّر فقط: der ← den، ein ← einen.',
    'بعد mit و zu و bei و von نستعمل Dativ: der ← dem، die ← der، das ← dem.',
    'zu + dem = zum، zu + der = zur. مثال: Ich gehe zur Arbeit.',
  ], [
    Ex('Ich nehme den Bus.', 'آخذ الحافلة.', 'إِشْ نِيمِه دِين بُوس'),
    Ex('Ich fahre mit dem Zug.', 'أسافر بالقطار.', 'إِشْ فَارِه مِيت دِيم تْسُوك'),
    Ex('Ich gehe zur Ärztin.', 'أذهب إلى الطبيبة.', 'إِشْ غِيهِه تْسُورْ إِيرْتْسْتِين'),
  ], [
    GEx('Ich fahre mit ___ Bus zur Arbeit.', 'أذهب إلى العمل بالحافلة.', ['den', 'dem', 'der'], 1, 'د5'),
    GEx('اختر الجملة الصحيحة:', 'اليوم أتصل بصديقتي.', ['Heute rufe ich meine Freundin an.', 'Heute rufe ich meiner Freundin an.', 'Heute ich rufe meine Freundin an.'], 0, 'د2 + د3 + د4 + د5'),
    GEx('Am Abend ___ wir ___ Film.', 'في المساء نشاهد فيلماً.', ['sieht … ein', 'sehen … einen', 'sehen … ein'], 1, 'د1 + د2 + د3 + د5'),
  ]),
];

// ---------------- الكلمات الأساسية ----------------
class Cat {
  const Cat(this.id, this.ar, this.de, this.icon);
  final String id, ar, de;
  final IconData icon;
}

const cats = [
  Cat('body', 'الإنسان', 'Der Mensch', Icons.accessibility_new_rounded),
  Cat('family', 'العائلة', 'Die Familie', Icons.family_restroom_rounded),
  Cat('house', 'البيت', 'Das Haus', Icons.home_rounded),
  Cat('food', 'الطعام والشراب', 'Essen und Trinken', Icons.restaurant_rounded),
  Cat('clothes', 'الملابس', 'Die Kleidung', Icons.checkroom_rounded),
  Cat('colors', 'الألوان', 'Die Farben', Icons.palette_rounded),
  Cat('numbers', 'الأرقام', 'Die Zahlen', Icons.pin_rounded),
  Cat('animals', 'الحيوانات', 'Die Tiere', Icons.pets_rounded),
  Cat('city', 'المدينة والمواصلات', 'Stadt und Verkehr', Icons.directions_bus_rounded),
  Cat('work', 'العمل', 'Die Arbeit', Icons.work_rounded),
  Cat('time', 'الوقت والأيام', 'Zeit und Tage', Icons.schedule_rounded),
  Cat('weather', 'الطقس', 'Das Wetter', Icons.wb_cloudy_rounded),
  Cat('health', 'الصحة والطبيب', 'Gesundheit', Icons.local_hospital_rounded),
  Cat('shop', 'التسوّق', 'Einkaufen', Icons.shopping_bag_rounded),
];

/// كلمات قسم الإنسان (جاهزة بدون إنترنت).
const bodyWords = [
  {'art': 'der', 'de': 'Kopf', 'ar': 'الرأس', 'pron': 'دِيرْ كُوبْف', 'pl': 'die Köpfe', 'ex': 'Mein Kopf tut weh.', 'exAr': 'رأسي يؤلمني.', 'icon': 'face'},
  {'art': 'das', 'de': 'Haar', 'ar': 'الشعر', 'pron': 'دَاس هَار', 'pl': 'die Haare', 'ex': 'Sie hat lange Haare.', 'exAr': 'شعرها طويل.', 'icon': 'hair'},
  {'art': 'das', 'de': 'Auge', 'ar': 'العين', 'pron': 'دَاس آوْغِه', 'pl': 'die Augen', 'ex': 'Er hat braune Augen.', 'exAr': 'عيناه بنّيتان.', 'icon': 'eye'},
  {'art': 'das', 'de': 'Ohr', 'ar': 'الأذن', 'pron': 'دَاس أُوهْر', 'pl': 'die Ohren', 'ex': 'Mein Ohr tut weh.', 'exAr': 'أذني تؤلمني.', 'icon': 'ear'},
  {'art': 'die', 'de': 'Nase', 'ar': 'الأنف', 'pron': 'دِي نَازِه', 'pl': 'die Nasen', 'ex': 'Meine Nase läuft.', 'exAr': 'أنفي يسيل (عندي زكام).', 'icon': 'nose'},
  {'art': 'der', 'de': 'Mund', 'ar': 'الفم', 'pron': 'دِيرْ مُونْت', 'pl': 'die Münder', 'ex': 'Öffnen Sie bitte den Mund.', 'exAr': 'افتح فمك من فضلك.', 'icon': 'mouth'},
  {'art': 'der', 'de': 'Zahn', 'ar': 'السنّ', 'pron': 'دِيرْ تْسَان', 'pl': 'die Zähne', 'ex': 'Ich putze mir die Zähne.', 'exAr': 'أنظّف أسناني.', 'icon': 'tooth'},
  {'art': 'die', 'de': 'Hand', 'ar': 'اليد', 'pron': 'دِي هَانْت', 'pl': 'die Hände', 'ex': 'Wasch dir die Hände!', 'exAr': 'اغسل يديك!', 'icon': 'hand'},
  {'art': 'der', 'de': 'Finger', 'ar': 'الإصبع', 'pron': 'دِيرْ فِينْغَر', 'pl': 'die Finger', 'ex': 'Ich habe mir in den Finger geschnitten.', 'exAr': 'جرحت إصبعي.', 'icon': 'finger'},
  {'art': 'der', 'de': 'Arm', 'ar': 'الذراع', 'pron': 'دِيرْ آرْم', 'pl': 'die Arme', 'ex': 'Mein Arm ist gebrochen.', 'exAr': 'ذراعي مكسورة.', 'icon': 'arm'},
  {'art': 'das', 'de': 'Bein', 'ar': 'الساق / الرِّجل', 'pron': 'دَاس بَايْن', 'pl': 'die Beine', 'ex': 'Mir tun die Beine weh.', 'exAr': 'ساقاي تؤلمانني.', 'icon': 'leg'},
  {'art': 'der', 'de': 'Fuß', 'ar': 'القدم', 'pron': 'دِيرْ فُوس', 'pl': 'die Füße', 'ex': 'Ich gehe zu Fuß.', 'exAr': 'أذهب مشياً على الأقدام.', 'icon': 'foot'},
];

const bodyIcons = <String, IconData>{
  'face': Icons.face_rounded,
  'hair': Icons.face_3_rounded,
  'eye': Icons.visibility_rounded,
  'ear': Icons.hearing_rounded,
  'nose': Icons.air_rounded,
  'mouth': Icons.sentiment_satisfied_alt_rounded,
  'tooth': Icons.mood_rounded,
  'hand': Icons.back_hand_rounded,
  'finger': Icons.touch_app_rounded,
  'arm': Icons.fitness_center_rounded,
  'leg': Icons.directions_walk_rounded,
  'foot': Icons.do_not_step_rounded,
};
