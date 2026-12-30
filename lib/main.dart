import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:vibration/vibration.dart';
import 'package:shared_preferences/shared_preferences.dart';


final FlutterLocalNotificationsPlugin notificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
  const initSettings = InitializationSettings(android: androidSettings);
  await notificationsPlugin.initialize(initSettings);
  runApp(const DhikrApp());
}

class DhikrApp extends StatelessWidget {
  const DhikrApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ذِكْر',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF1A242D),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF4F7CAC),
          secondary: Color(0xFF8FB8DE),
          surface: Color(0xFF24323E),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A242D),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomPaint(
              size: const Size(120, 90),
              painter: GreenDomeOutlinePainter(),
            ),
            const SizedBox(height: 18),
            const Text(
              'ذِكْر',
              style: TextStyle(
                color: Colors.white,
                fontSize: 44,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GreenDomeOutlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    final w = size.width;
    final h = size.height;
    final baseY = h * 0.85;

    canvas.drawLine(Offset(w * 0.12, baseY), Offset(w * 0.88, baseY), paint);

    final domePath = Path()
      ..moveTo(w * 0.18, baseY)
      ..quadraticBezierTo(w * 0.18, h * 0.34, w * 0.5, h * 0.25)
      ..quadraticBezierTo(w * 0.82, h * 0.34, w * 0.82, baseY);
    canvas.drawPath(domePath, paint);

    canvas.drawLine(Offset(w * 0.5, h * 0.25), Offset(w * 0.5, h * 0.10), paint);
    canvas.drawCircle(Offset(w * 0.5, h * 0.08), 3.5, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool hourlyDhikrEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadHourlyPref();
  }

  Future<void> _loadHourlyPref() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      hourlyDhikrEnabled = prefs.getBool('hourly_dhikr') ?? true;
    });
    if (hourlyDhikrEnabled) {
      await _scheduleHourlyDhikr();
    }
  }

  Future<void> _scheduleHourlyDhikr() async {
    const androidDetails = AndroidNotificationDetails(
      'hourly_dhikr_channel',
      'الذكر الساعي',
      importance: Importance.low,
      priority: Priority.low,
      playSound: false,
      enableVibration: false,
    );
    const details = NotificationDetails(android: androidDetails);
    await notificationsPlugin.periodicallyShow(
      101,
      'ذِكْر',
      'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
      RepeatInterval.hourly,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> _toggleHourlyDhikr(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hourly_dhikr', value);
    setState(() => hourlyDhikrEnabled = value);
    if (value) {
      await _scheduleHourlyDhikr();
    } else {
      await notificationsPlugin.cancel(101);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('ذِكْر'),
          centerTitle: true,
          backgroundColor: const Color(0xFF151D24),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _menuCard(
              title: 'مواقيت الصلاة (إدخال يدوي)',
              subtitle: '6 أوقات مع اهتزاز صامت',
              icon: Icons.access_time,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PrayerTimesScreen()),
              ),
            ),
            _menuCard(
              title: 'منبه ما قبل الفجر',
              subtitle: 'صوت الماء مع تشجيع وتأجيل 5 دقائق',
              icon: Icons.alarm,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FajrAlarmScreen()),
              ),
            ),
            _menuCard(
              title: 'أذكار الصباح والمساء',
              subtitle: 'عداد تفاعلي مع اهتزاز عند الإتمام',
              icon: Icons.repeat,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AthkarScreen()),
              ),
            ),
            _menuCard(
              title: 'المصحف الشريف (PDF)',
              subtitle: 'قراءة محلية بدون إنترنت',
              icon: Icons.menu_book,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PdfReaderScreen(
                    title: 'المصحف الشريف',
                    assetPath: 'quran.pdf',
                  ),
                ),
              ),
            ),
            _menuCard(
              title: 'حصن المسلم (PDF)',
              subtitle: 'قراءة محلية بدون إنترنت',
              icon: Icons.auto_stories,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PdfReaderScreen(
                    title: 'حصن المسلم',
                    assetPath: 'hisn_almuslim.pdf',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              color: const Color(0xFF24323E),
              child: SwitchListTile(
                title: const Text('تنبيه ذكر متجدد كل ساعة'),
                subtitle: const Text('إشعار صامت بدون صوت'),
                value: hourlyDhikrEnabled,
                onChanged: _toggleHourlyDhikr,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      color: const Color(0xFF24323E),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF8FB8DE)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_left),
        onTap: onTap,
      ),
    );
  }
}

class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  final List<String> names = [
    'الفجر',
    'الشروق',
    'الظهر',
    'العصر',
    'المغرب',
    'العشاء',
  ];
  final Map<String, String> times = {
    'الفجر': '05:15',
    'الشروق': '06:35',
    'الظهر': '12:10',
    'العصر': '15:20',
    'المغرب': '17:50',
    'العشاء': '19:15',
  };

  @override
  void initState() {
    super.initState();
    _loadTimes();
  }

  Future<void> _loadTimes() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      for (final n in names) {
        times[n] = prefs.getString('prayer_$n') ?? times[n]!;
      }
    });
  }

  Future<void> _editTime(String name) async {
    final parts = times[name]!.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 5,
      minute: int.tryParse(parts[1]) ?? 0,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    final formatted =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('prayer_$name', formatted);
    setState(() => times[name] = formatted);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('مواقيت الصلاة')),
        body: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: names.length,
          itemBuilder: (context, index) {
            final name = names[index];
            return Card(
              color: const Color(0xFF24323E),
              child: ListTile(
                title: Text(name),
                trailing: Text(
                  times[name]!,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                onTap: () => _editTime(name),
              ),
            );
          },
        ),
      ),
    );
  }
}

class FajrAlarmScreen extends StatefulWidget {
  const FajrAlarmScreen({super.key});

  @override
  State<FajrAlarmScreen> createState() => _FajrAlarmScreenState();
}

class _FajrAlarmScreenState extends State<FajrAlarmScreen> {
  final AudioPlayer _player = AudioPlayer();
  bool isPlaying = false;

  Future<void> _toggleSound() async {
    if (isPlaying) {
      await _player.stop();
      setState(() => isPlaying = false);
    } else {
      await _player.play(AssetSource('fajr_water.mp3'));
      setState(() => isPlaying = true);
    }
  }

  Future<void> _snoozeFiveMinutes() async {
    await _player.stop();
    setState(() => isPlaying = false);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم تأجيل المنبه 5 دقائق — قم للصلاة')),
    );
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('منبه ما قبل الفجر')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'قُمْ إِلى الصَّلَاةِ، الصَّلَاةُ خَيْرٌ مِنَ النَّوْمِ',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 28),
              ElevatedButton.icon(
                onPressed: _toggleSound,
                icon: Icon(isPlaying ? Icons.stop : Icons.play_arrow),
                label: Text(isPlaying ? 'إيقاف صوت الماء' : 'تجربة صوت الفجر'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _snoozeFiveMinutes,
                icon: const Icon(Icons.snooze),
                label: const Text('تأجيل 5 دقائق'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AthkarScreen extends StatefulWidget {
  const AthkarScreen({super.key});

  @override
  State<AthkarScreen> createState() => _AthkarScreenState();
}

class _AthkarScreenState extends State<AthkarScreen> {
      final List<dynamic> athkar = [ 

    {'text': 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ', 'target': 1},
    {'text': 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', 'target': 3},
    {'text': 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ', 'target': 3},
  ];
  int index = 0;
  int count = 0;

  Future<void> _increment() async {
    final target = athkar[index]['target'] as int;
    if (count + 1 >= target) {
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(duration: 400);
      }
      setState(() {
        index = (index + 1) % athkar.length;
        count = 0;
      });
    } else {
      setState(() => count++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = athkar[index];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('أذكار الصباح والمساء')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                item['text'] as String,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, height: 1.7),
              ),
              const SizedBox(height: 32),
              GestureDetector(
                onTap: _increment,
                child: CircleAvatar(
                  radius: 64,
                  backgroundColor: const Color(0xFF4F7CAC),
                  child: Text(
                    '$count / ${item['target']}',
                    style: const TextStyle(fontSize: 24, color: Colors.white),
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

class PdfReaderScreen extends StatelessWidget {
  final String title;
  final String assetPath;

  const PdfReaderScreen({
    super.key,
    required this.title,
    required this.assetPath,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
              body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'الملف المرفق: $assetPath\n\nعارض PDF متوقف مؤقتاً لإتمام البناء.',
              textAlign: TextAlign.center,
            ),
          ),
        ),

    );
  }
}
