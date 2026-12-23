import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const RoomZeroApp());

class Puzzle {
  final String title, story, answer, hint;
  const Puzzle(this.title, this.story, this.answer, this.hint);
}

const puzzles = <Puzzle>[
  Puzzle('آزمایشگاه زمان', 'چیزی که همیشه جلو می‌رود، اما پا ندارد چیست؟', 'زمان', 'همه ما آن را اندازه می‌گیریم.'),
  Puzzle('اتاق سایه‌ها', 'هرچه نور بیشتر شود، من هم ممکن است واضح‌تر شوم؛ اما خودم جسم نیستم. من چیست؟', 'سایه', 'روی زمین یا دیوار دیده می‌شوم.'),
  Puzzle('رمز اتم', 'کوچک‌ترین واحد سازنده یک عنصر که ویژگی‌های آن را حفظ می‌کند چیست؟', 'اتم', 'در کتاب علوم درباره‌اش خوانده‌ای.'),
  Puzzle('پیام بی‌صدا', 'بدون دهان حرف می‌زنم و بدون گوش پاسخ می‌دهم؛ در کوه‌ها شنیده می‌شوم. چیست؟', 'پژواک', 'صدای برگشتی است.'),
  Puzzle('اتاق آینه', 'هرچه از من برداری، بزرگ‌تر می‌شوم. چیست؟', 'چاله', 'در زمین ایجاد می‌شود.'),
  Puzzle('مدار پنهان', 'سیاره‌ای که به سیاره سرخ معروف است کدام است؟', 'مریخ', 'چهارمین سیاره منظومه شمسی است.'),
  Puzzle('نور گمشده', 'سرعت نور در خلأ تقریباً چند کیلومتر بر ثانیه است؟', '۳۰۰۰۰۰', 'عدد را بدون نقطه وارد کن.'),
  Puzzle('راز گیاه', 'گیاهان با کمک نور خورشید چه فرایندی انجام می‌دهند؟', 'فتوسنتز', 'نام علمی غذا‌سازی گیاه است.'),
  Puzzle('اتاق صفر', 'نام نیرویی که اجسام را به سوی زمین می‌کشد چیست؟', 'گرانش', 'باعث می‌شود روی زمین بمانیم.'),
  Puzzle('آخرین سیگنال', 'مرکز منظومه شمسی چیست؟', 'خورشید', 'یک ستاره است.'),
];

class RoomZeroApp extends StatelessWidget {
  const RoomZeroApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'ROOM 0',
    theme: ThemeData.dark(useMaterial3: true).copyWith(
      scaffoldBackgroundColor: const Color(0xFF090D19),
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF9B7CFF), brightness: Brightness.dark),
    ),
    home: const GamePage(),
  );
}

class GamePage extends StatefulWidget {
  const GamePage({super.key});
  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  int index = 0, coins = 0, solved = 0;
  String input = '', message = '';
  bool showHint = false;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      index = (p.getInt('level') ?? 0).clamp(0, puzzles.length - 1);
      coins = p.getInt('coins') ?? 0;
      solved = p.getInt('solved') ?? 0;
    });
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('level', index);
    await p.setInt('coins', coins);
    await p.setInt('solved', solved);
  }

  String norm(String s) => s.trim().replaceAll('‌','').replaceAll(' ','').toLowerCase();

  void check() {
    if (norm(input) == norm(puzzles[index].answer)) {
      setState(() {
        coins += 10; solved++; message = 'رمز درست است! ۱۰ سکه گرفتی.';
        if (index < puzzles.length - 1) index++;
        input = ''; showHint = false;
      });
      _save();
    } else {
      setState(() => message = 'جواب درست نیست؛ دوباره فکر کن.');
    }
  }

  void useHint() {
    if (coins < 5) {
      setState(() => message = 'برای راهنما حداقل ۵ سکه لازم داری.');
      return;
    }
    setState(() { coins -= 5; showHint = true; message = 'راهنما: ${puzzles[index].hint}'; });
    _save();
  }

  @override
  Widget build(BuildContext context) {
    final p = puzzles[index];
    return Scaffold(
      appBar: AppBar(
        title: const Text('ROOM 0  •  اتاق صفر', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Center(child: Text('🪙 $coins')))],
      ),
      body: SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(colors: [Color(0xFF211B42), Color(0xFF101A31)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            border: Border.all(color: const Color(0xFF59468D)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('پروژه محرمانه • پرونده ۰۰۱', style: TextStyle(color: Color(0xFFC7B6FF))),
            const SizedBox(height: 14),
            const Text('از اتاق صفر خارج شو', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text('هر پاسخ، یک قدم به حقیقت نزدیک‌ترت می‌کند.', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 18),
            LinearProgressIndicator(value: (solved / puzzles.length).clamp(0, 1), minHeight: 7, borderRadius: BorderRadius.circular(8)),
            const SizedBox(height: 8),
            Text('پیشرفت: $solved از ${puzzles.length} معما'),
          ]),
        ),
        const SizedBox(height: 22),
        Text('مرحله ${index + 1}', style: const TextStyle(color: Color(0xFFBBA6FF), fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(p.title, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: const Color(0xFF151D30), borderRadius: BorderRadius.circular(18)),
          child: Text(p.story, style: const TextStyle(fontSize: 18, height: 1.8)),
        ),
        const SizedBox(height: 16),
        TextField(
          textDirection: TextDirection.rtl,
          onChanged: (v) => input = v,
          onSubmitted: (_) => check(),
          decoration: InputDecoration(
            hintText: 'پاسخت را وارد کن...',
            filled: true, fillColor: const Color(0xFF151D30),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: check, icon: const Icon(Icons.lock_open), label: const Text('بررسی پاسخ'), style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52))),
        const SizedBox(height: 8),
        OutlinedButton.icon(onPressed: useHint, icon: const Icon(Icons.lightbulb_outline), label: const Text('راهنما • ۵ سکه')),
        if (showHint) Padding(padding: const EdgeInsets.only(top: 8), child: Text(p.hint, style: const TextStyle(color: Color(0xFFFFD580)))),
        if (message.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 14), child: Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFC7B6FF), fontSize: 15))),
        const SizedBox(height: 22),
        const Text('نسخه آزمایشی آفلاین • جدول رتبه‌بندی آنلاین در نسخه بعدی اضافه می‌شود.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 12)),
      ])),
    );
  }
}
