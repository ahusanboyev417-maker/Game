import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const RacerUiApp());
}

class RacerUiApp extends StatelessWidget {
  const RacerUiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Turbo Drift UI',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B0F17),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFFB703),
          secondary: Color(0xFF00E5FF),
        ),
      ),
      home: const GarageScreen(),
    );
  }
}

class GarageScreen extends StatefulWidget {
  const GarageScreen({super.key});

  @override
  State<GarageScreen> createState() => _GarageScreenState();
}

class _GarageScreenState extends State<GarageScreen> {
  int credits = 12500;
  int diamonds = 450;
  int carIndex = 0;
  int upgradeLv = 1;

  final cars = const [
    ('APEX RS', 'Top Speed: 380 KM/H', Color(0xFFE63946)),
    ('TOKYO GT', 'Drift: 92%', Color(0xFF3A86FF)),
    ('SOLAR X', 'Nitro: MAX', Color(0xFFFFBE0B)),
  ];

  @override
  Widget build(BuildContext context) {
    final car = cars[carIndex];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Racer_X • Lv 24'),
        actions: [
          Chip(label: Text('$credits CR')),
          const SizedBox(width: 6),
          Chip(label: Text('$diamonds GEM')),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => setState(() => carIndex = (carIndex - 1 + cars.length) % cars.length),
                  icon: const Icon(Icons.chevron_left, size: 32),
                ),
                Expanded(
                  child: Container(
                    height: 220,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        colors: [car.$3.withValues(alpha: 0.35), const Color(0xFF141B29)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      border: Border.all(color: car.$3.withValues(alpha: 0.7)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.directions_car_filled, size: 96, color: car.$3),
                        const SizedBox(height: 8),
                        Text(car.$1, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        Text(car.$2, style: const TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => carIndex = (carIndex + 1) % cars.length),
                  icon: const Icon(Icons.chevron_right, size: 32),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      if (credits < 2000) return;
                      setState(() {
                        credits -= 2000;
                        upgradeLv++;
                      });
                    },
                    child: Text('UPGRADE (Lv.$upgradeLv)'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LoadingTrackScreen(carName: car.$1, color: car.$3),
                        ),
                      );
                    },
                    child: const Text('RACE SELECT'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class LoadingTrackScreen extends StatefulWidget {
  final String carName;
  final Color color;
  const LoadingTrackScreen({super.key, required this.carName, required this.color});

  @override
  State<LoadingTrackScreen> createState() => _LoadingTrackScreenState();
}

class _LoadingTrackScreenState extends State<LoadingTrackScreen> {
  double progress = 0;

  @override
  void initState() {
    super.initState();
    Timer.periodic(const Duration(milliseconds: 120), (t) {
      if (!mounted) return t.cancel();
      setState(() => progress += 0.08);
      if (progress >= 1) {
        t.cancel();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => RaceHudScreen(carName: widget.carName, color: widget.color)),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Loading Track: Tokyo Nightway...', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            LinearProgressIndicator(value: progress.clamp(0, 1), minHeight: 10),
            const SizedBox(height: 10),
            Text('${(progress.clamp(0, 1) * 100).round()}%'),
          ],
        ),
      ),
    );
  }
}

class RaceHudScreen extends StatefulWidget {
  final String carName;
  final Color color;
  const RaceHudScreen({super.key, required this.carName, required this.color});

  @override
  State<RaceHudScreen> createState() => _RaceHudScreenState();
}

class _RaceHudScreenState extends State<RaceHudScreen> {
  double speed = 0;
  double nitro = 0;
  double lane = 0; // -1, 0, 1
  int lap = 1;
  bool finished = false;
  Timer? loop;

  @override
  void initState() {
    super.initState();
    loop = Timer.periodic(const Duration(milliseconds: 120), (t) {
      if (!mounted || finished) return;
      setState(() {
        final target = nitro > 10 ? 380.0 : 230.0;
        speed += (target - speed) * 0.12;
        nitro = (nitro + (speed > 170 ? 4 : -6)).clamp(0, 100);
        if (speed > 350 && lap < 3) lap++;
        if (lap == 3 && nitro > 80) {
          finished = true;
          t.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    loop?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF141829), Color(0xFF07090F)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          Positioned(
            top: 48,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('POS: ${finished ? "1/8" : "4/8"}  •  LAP $lap/3', style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(widget.carName, style: TextStyle(color: widget.color, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Align(
            alignment: Alignment(lane * 0.55, 0.45),
            child: Icon(Icons.directions_car_filled, size: 110, color: widget.color),
          ),
          Positioned(
            left: 20,
            bottom: 28,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${speed.round()}', style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w900)),
                const Text('KM/H', style: TextStyle(color: Colors.white60)),
              ],
            ),
          ),
          Positioned(
            right: 20,
            bottom: 28,
            child: Row(
              children: [
                IconButton.filled(onPressed: () => setState(() => lane = (lane - 1).clamp(-1, 1)), icon: const Icon(Icons.arrow_left)),
                const SizedBox(width: 8),
                IconButton.filled(onPressed: () => setState(() => lane = (lane + 1).clamp(-1, 1)), icon: const Icon(Icons.arrow_right)),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => setState(() => nitro = (nitro + 35).clamp(0, 100)),
                  child: Text('NITRO ${nitro.round()}%'),
                ),
              ],
            ),
          ),
          if (finished)
            Center(
              child: Card(
                color: const Color(0xFF182032),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('1ST PLACE', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFFFFB703))),
                      const SizedBox(height: 8),
                      const Text('REWARDS: 8,000 CR • 500 XP'),
                      const SizedBox(height: 16),
                      FilledButton(onPressed: () => Navigator.pop(context), child: const Text('GARAGE')),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
