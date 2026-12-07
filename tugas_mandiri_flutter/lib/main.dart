
import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: StopwatchApp(),
    ),
  );
}

class StopwatchApp extends StatefulWidget {
  const StopwatchApp({super.key});

  @override
  State<StopwatchApp> createState() => _StopwatchAppState();
}

class _StopwatchAppState extends State<StopwatchApp> {
  bool tampilkan = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stopwatch Raditya'),
        backgroundColor: Colors.green,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                setState(() {
                  tampilkan = !tampilkan;
                });
              },
              child: Text(
                tampilkan
                    ? 'Hapus Stopwatch (Uji dispose)'
                    : 'Tampilkan Stopwatch',
              ),
            ),
            const SizedBox(height: 20),
            if (tampilkan) const StopwatchSederhana(),
          ],
        ),
      ),
    );
  }
}

class StopwatchSederhana extends StatefulWidget {
  const StopwatchSederhana({super.key});

  @override
  State<StopwatchSederhana> createState() {
    debugPrint('createState: Stopwatch dibuat');
    return _StopwatchSederhanaState();
  }
}

class _StopwatchSederhanaState
    extends State<StopwatchSederhana> {
  Timer? _timer;
  int _detik = 0;
  bool _berjalan = false;

  @override
  void initState() {
    super.initState();
    debugPrint('initState: Stopwatch dimulai');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    debugPrint('didChangeDependencies: Dependensi siap');
  }

  void _mulai() {
    if (_berjalan) return;

    setState(() {
      _berjalan = true;
    });

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (!mounted) return;

        setState(() {
          _detik++;
        });
      },
    );

    debugPrint('Timer: Mulai');
  }

  void _jeda() {
    _timer?.cancel();
    _timer = null;

    setState(() {
      _berjalan = false;
    });

    debugPrint('Timer: Jeda');
  }

  void _reset() {
    _timer?.cancel();
    _timer = null;

    setState(() {
      _detik = 0;
      _berjalan = false;
    });

    debugPrint('Timer: Reset');
  }

  @override
  void deactivate() {
    debugPrint('deactivate: Stopwatch dilepas dari widget tree');
    super.deactivate();
  }

  @override
  void dispose() {
    debugPrint('dispose: Timer dibatalkan');
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('build: Tampilan diperbarui');

    final menit = (_detik ~/ 60).toString().padLeft(2, '0');
    final detik = (_detik % 60).toString().padLeft(2, '0');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.timer,
              size: 60,
              color: Colors.green,
            ),
            const SizedBox(height: 12),
            Text(
              '$menit:$detik',
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              children: [
                ElevatedButton(
                  onPressed: _berjalan ? null : _mulai,
                  child: const Text('Mulai'),
                ),
                ElevatedButton(
                  onPressed: _berjalan ? _jeda : null,
                  child: const Text('Jeda'),
                ),
                ElevatedButton(
                  onPressed: _reset,
                  child: const Text('Reset'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}