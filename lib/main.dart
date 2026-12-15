import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';

import 'data.dart';

const kMilk = Color(0xFFFAF6EC);
const kGreen = Color(0xFF14523F);
const kBright = Color(0xFF2ECC71);
const kGold = Color(0xFFD4A62A);
const kInk = Color(0xFF12332A);

String bn(int n) {
  const d = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
  return n.toString().split('').map((c) => d[int.parse(c)]).join();
}

void main() => runApp(const TasbihApp());

class TasbihApp extends StatelessWidget {
  const TasbihApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'তসবিহ',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: kMilk,
        colorScheme: ColorScheme.fromSeed(seedColor: kGreen, surface: kMilk),
        appBarTheme: const AppBarTheme(
          backgroundColor: kMilk,
          foregroundColor: kInk,
          elevation: 0,
          centerTitle: true,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class MenuCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const MenuCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Material(
        color: kGreen,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(icon, color: kGold, size: 36),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.white70),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('তসবিহ')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              MenuCard(
                title: 'নামাজের পরের জিকির',
                subtitle: 'ফজর, জোহর, আসর, মাগরিব, এশা',
                icon: Icons.mosque_outlined,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PrayerListPage()),
                ),
              ),
              MenuCard(
                title: 'যেকোনো সময়ের জিকির',
                subtitle: 'সাধারণ জিকির ও রুকিয়ার দোয়া',
                icon: Icons.favorite_border,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AnyTimePage()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class PrayerListPage extends StatelessWidget {
  const PrayerListPage({super.key});

  static const items = [
    ['fajr', 'ফজরের পর'],
    ['dhuhr', 'জোহরের পর'],
    ['asr', 'আসরের পর'],
    ['maghrib', 'মাগরিবের পর'],
    ['isha', 'এশার পর'],
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('নামাজের পরের জিকির')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            for (final it in items)
              MenuCard(
                title: it[1],
                subtitle: 'ধাপে ধাপে জিকির',
                icon: Icons.access_time,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CounterPage(
                      title: '${it[1]}র জিকির',
                      keyName: 'after_${it[0]}',
                      steps: afterSalahSteps(it[0], v34: false),
                      altSteps: afterSalahSteps(it[0], v34: true),
                      labelA: 'তাহলীলসহ',
                      labelB: '৩৩-৩৩-৩৪',
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class AnyTimePage extends StatelessWidget {
  const AnyTimePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('যেকোনো সময়ের জিকির')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              MenuCard(
                title: 'সাধারণ জিকির',
                subtitle: 'সহীহ হাদিসের জিকিরসমূহ',
                icon: Icons.auto_awesome,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CounterPage(
                      title: 'সাধারণ জিকির',
                      keyName: 'general',
                      steps: generalList,
                    ),
                  ),
                ),
              ),
              MenuCard(
                title: 'রুকিয়ার দোয়া',
                subtitle: 'কুরআন ও সহীহ হাদিসের রুকিয়া',
                icon: Icons.shield_outlined,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CounterPage(
                      title: 'রুকিয়ার দোয়া',
                      keyName: 'ruqyah',
                      steps: ruqyahList,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CounterPage extends StatefulWidget {
  final String title;
  final String keyName;
  final List<Zikr> steps;
  final List<Zikr>? altSteps;
  final String labelA;
  final String labelB;

  const CounterPage({
    super.key,
    required this.title,
    required this.keyName,
    required this.steps,
    this.altSteps,
    this.labelA = '',
    this.labelB = '',
  });

  @override
  State<CounterPage> createState() => _CounterPageState();
}

Future<void> buzz(int ms) async {
  try {
    final has = await Vibration.hasVibrator();
    if (has == true) {
      Vibration.vibrate(duration: ms);
    } else {
      HapticFeedback.heavyImpact();
    }
  } catch (_) {
    HapticFeedback.heavyImpact();
  }
}

class _CounterPageState extends State<CounterPage> {
  int variant = 0;
  int idx = 0;
  int count = 0;
  bool flash = false;
  Timer? timer;
  SharedPreferences? prefs;

  List<Zikr> get steps =>
      (variant == 1 && widget.altSteps != null) ? widget.altSteps! : widget.steps;

  String get pk => '${widget.keyName}_$variant';

  @override
  void initState() {
    super.initState();
    init();
  }

  Future<void> init() async {
    final p = await SharedPreferences.getInstance();
    prefs = p;
    if (!mounted) return;
    setState(() {
      variant = widget.altSteps == null ? 0 : (p.getInt('${widget.keyName}_v') ?? 0);
      restore();
    });
  }

  void restore() {
    final p = prefs;
    if (p == null) return;
    var i = p.getInt('${pk}_i') ?? 0;
    var c = p.getInt('${pk}_c') ?? 0;
    if (i < 0 || i > steps.length) {
      i = 0;
      c = 0;
    }
    if (i < steps.length && c >= steps[i].count) c = 0;
    idx = i;
    count = c;
  }

  void save() {
    prefs?.setInt('${pk}_i', idx);
    prefs?.setInt('${pk}_c', count);
  }

  void switchVariant(int v) {
    setState(() {
      variant = v;
      flash = false;
      restore();
    });
    prefs?.setInt('${widget.keyName}_v', v);
  }

  void tap() {
    if (idx >= steps.length) return;
    final z = steps[idx];
    final finished = count + 1 >= z.count;

    buzz(finished ? 300 : 40);

    timer?.cancel();
    setState(() {
      flash = true;
      if (finished) {
        idx++;
        count = 0;
      } else {
        count++;
      }
    });
    timer = Timer(const Duration(seconds: 1), () {
      if (mounted) setState(() => flash = false);
    });
    save();
  }

  void goStep(int d) {
    setState(() {
      idx = (idx + d).clamp(0, steps.length).toInt();
      count = 0;
    });
    save();
  }

  void resetAll() {
    setState(() {
      idx = 0;
      count = 0;
      flash = false;
    });
    save();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = idx >= steps.length;
    final Zikr? z = done ? null : steps[idx];
    final size = (MediaQuery.of(context).size.width * 0.6).clamp(170.0, 260.0).toDouble();

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Column(
            children: [
              if (widget.altSteps != null)
                SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: 0, label: Text(widget.labelA)),
                    ButtonSegment(value: 1, label: Text(widget.labelB)),
                  ],
                  selected: {variant},
                  onSelectionChanged: (s) => switchVariant(s.first),
                ),
              const SizedBox(height: 8),
              Text(
                done ? 'সম্পূর্ণ হয়েছে' : 'ধাপ ${bn(idx + 1)}/${bn(steps.length)}',
                style: TextStyle(color: kInk.withAlpha(150), fontSize: 15),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: done
                        ? const Text(
                            'আলহামদুলিল্লাহ, সব জিকির সম্পূর্ণ হয়েছে।',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 20, color: kInk),
                          )
                        : Column(
                            children: [
                              Text(
                                z!.arabic,
                                textAlign: TextAlign.center,
                                textDirection: TextDirection.rtl,
                                style: const TextStyle(
                                    fontSize: 26, height: 1.9, color: kInk),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                z.bangla,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontSize: 16, height: 1.5, color: kGreen),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                z.source,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 13, color: kInk.withAlpha(140)),
                              ),
                              if (z.note.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  z.note,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      fontSize: 14, color: Color(0xFF8A6A0A)),
                                ),
                              ],
                            ],
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: tap,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: size,
                  height: size,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: flash ? kBright : kGreen,
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x26000000),
                        blurRadius: 14,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: done
                      ? const Icon(Icons.check, color: Colors.white, size: 90)
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              bn(count),
                              style: TextStyle(
                                fontSize: size * 0.3,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '/ ${bn(z!.count)}',
                              style: const TextStyle(fontSize: 22, color: kGold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'বাকি ${bn(z.count - count)}',
                              style: const TextStyle(
                                  fontSize: 14, color: Colors.white70),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: idx > 0 ? () => goStep(-1) : null,
                    child: const Text('আগের ধাপ'),
                  ),
                  OutlinedButton.icon(
                    onPressed: resetAll,
                    icon: const Icon(Icons.refresh),
                    label: const Text('শূন্য করুন'),
                  ),
                  TextButton(
                    onPressed: !done ? () => goStep(1) : null,
                    child: const Text('পরের ধাপ'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
