import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'active_session_screen.dart';
import 'driving_history_screen.dart';
import '../services/session_recorder.dart';
import '../widgets/app_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _starting = false;
  bool _useLocation = false;
  String? _photoPath;

  @override
  void initState() {
    super.initState();
    _loadPhoto();
  }

  Future<void> _loadPhoto() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString('car_photo');
    if (mounted && path != null && await File(path).exists()) {
      setState(() => _photoPath = path);
    }
  }

  Future<void> _choosePhoto(ImageSource source) async {
    try {
      final selected = await ImagePicker().pickImage(source: source, imageQuality: 85);
      if (selected == null) return;
      final directory = await getApplicationDocumentsDirectory();
      final saved = await File(selected.path).copy('${directory.path}/car_photo_${DateTime.now().microsecondsSinceEpoch}.jpg');
      final prefs = await SharedPreferences.getInstance();
      final oldPath = prefs.getString('car_photo');
      await prefs.setString('car_photo', saved.path);
      if (mounted) setState(() => _photoPath = saved.path);
      if (oldPath != null && oldPath.startsWith('${directory.path}${Platform.pathSeparator}car_photo_')) {
        final old = File(oldPath);
        if (await old.exists()) await old.delete();
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not select the photo. Please try again.')));
    }
  }

  Future<void> _removePhoto() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString('car_photo');
    await prefs.remove('car_photo');
    if (mounted) setState(() => _photoPath = null);
    final directory = await getApplicationDocumentsDirectory();
    if (path != null && path.startsWith('${directory.path}${Platform.pathSeparator}car_photo_')) {
      final file = File(path);
      if (await file.exists()) await file.delete();
    }
  }

  Future<void> _startSession() async {
    setState(() => _starting = true);
    final recorder = SessionRecorder();
    final sensorsReady = await recorder.start();
    if (!mounted) { await recorder.cancel(); return; }
    if (!sensorsReady) {
      setState(() => _starting = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(recorder.errorMessage!)));
      return;
    }
    if (_useLocation) {
      final locationError = await recorder.enableLocation();
      if (!mounted) { await recorder.cancel(); return; }
      if (locationError != null) {
        await recorder.cancel();
        if (mounted) {
          setState(() => _starting = false);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$locationError Start again with GPS off to continue without it.')));
        }
        return;
      }
    }
    setState(() => _starting = false);
    await Navigator.push(context, MaterialPageRoute(builder: (_) => ActiveSessionScreen(recorder: recorder)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const _TopRow(label: 'Driving research'),
            const SizedBox(height: 8),
            const Text('Driving Behavior Monitor', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
            const SizedBox(height: 18),
            if (_photoPath == null) const CarIllustration() else ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.file(File(_photoPath!), height: 124, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const CarIllustration())),
            Wrap(spacing: 8, children: [
              TextButton.icon(onPressed: () => _choosePhoto(ImageSource.gallery), icon: const Icon(Icons.photo_library_outlined), label: const Text('Choose photo')),
              TextButton.icon(onPressed: () => _choosePhoto(ImageSource.camera), icon: const Icon(Icons.camera_alt_outlined), label: const Text('Take photo')),
              if (_photoPath != null) TextButton(onPressed: _removePhoto, child: const Text('Remove')),
            ]),
            const SizedBox(height: 6),
            Text(_photoPath == null ? 'Illustrative image · not a recorded journey' : 'Your car photo is stored on this device.', style: const TextStyle(fontSize: 11, color: Colors.black54)),
            const SizedBox(height: 18),
            const Text('Record your driving session using phone sensors and review your journey afterwards.', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 14),
            const Text('Explore speeding up, braking and turning.', style: TextStyle(color: Colors.black54)),
            const MovementExamples(),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: darkGreen, borderRadius: BorderRadius.circular(12)),
              child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Before you begin', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                SizedBox(height: 10),
                Text('Start the session before driving. Do not use the app while driving.', style: TextStyle(color: Colors.white70)),
              ]),
            ),
            const SizedBox(height: 16),
            const _Notice(
              text: 'This app receives phone sensor readings during a session. Turning detection is experimental.',
            ),
            const SizedBox(height: 35),
            SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Record GPS route'), subtitle: const Text('Optional; collected only in the foreground. Viewing a map requests tiles online.'), value: _useLocation, onChanged: _starting ? null : (value) => setState(() => _useLocation = value)),
            PrimaryButton(label: _starting ? 'Checking phone sensors...' : 'Start driving session', onPressed: _starting ? () {} : _startSession),
            const SizedBox(height: 10),
            SizedBox(width: double.infinity, height: 48, child: OutlinedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DrivingHistoryScreen())),
              style: OutlinedButton.styleFrom(foregroundColor: darkGreen, side: const BorderSide(color: Color(0xFFDBDFD7)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              child: const Text('View driving history'),
            )),
          ]),
        ),
      ),
    );
  }
}

class _TopRow extends StatelessWidget {
  const _TopRow({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Row(children: [
    const CircleAvatar(radius: 17, backgroundColor: darkGreen, child: Text('DB', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white))),
    const Spacer(),
    Text(label, style: const TextStyle(fontSize: 10, letterSpacing: 1, color: mutedGreen, fontWeight: FontWeight.bold)),
  ]);
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity, padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: softGreen, borderRadius: BorderRadius.circular(10)),
    child: Text(text, style: const TextStyle(color: Colors.black54, fontSize: 12)),
  );
}
