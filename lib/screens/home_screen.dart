import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'active_session_screen.dart';
import 'driving_history_screen.dart';
import '../services/session_recorder.dart';
import '../widgets/app_widgets.dart';
import '../main.dart' show setThemePreference;

Widget _photoPreview(String path, double zoom, double x, double y) => ClipRect(
  child: Transform.scale(scale: zoom, alignment: Alignment(-x, -y), child: Image.file(File(path), width: double.infinity, height: double.infinity, fit: BoxFit.cover, alignment: Alignment(x, y), errorBuilder: (_, __, ___) => const CarIllustration())),
);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _starting = false;
  bool _useLocation = false;
  String? _photoPath;
  double _photoZoom = 1;
  double _photoX = 0;
  double _photoY = 0;
  int _illustration = 0;
  bool _showIllustration = false;

  @override
  void initState() {
    super.initState();
    _loadPhoto();
  }

  Future<void> _loadPhoto() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString('car_photo');
    final illustration = prefs.getInt('car_illustration') ?? 0;
    final showIllustration = prefs.getBool('show_illustration') ?? false;
    if (mounted) setState(() { _illustration = illustration; _showIllustration = showIllustration; });
    if (path != null && await File(path).exists() && mounted) {
      setState(() { _photoPath = path; _photoZoom = prefs.getDouble('photo_zoom') ?? 1; _photoX = prefs.getDouble('photo_x') ?? 0; _photoY = prefs.getDouble('photo_y') ?? 0; });
    }
  }

  Future<void> _choosePhoto(ImageSource source) async {
    try {
      final selected = await ImagePicker().pickImage(source: source, imageQuality: 85);
      if (selected == null) return;
      if (!mounted) return;
      double zoom = 1, x = 0, y = 0;
      final accepted = await showDialog<bool>(context: context, builder: (context) => StatefulBuilder(builder: (context, update) => AlertDialog(
        title: const Text('Adjust photo'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          ClipRRect(borderRadius: BorderRadius.circular(12), child: SizedBox(height: 124, width: double.infinity, child: _photoPreview(selected.path, zoom, x, y))),
          const Text('Zoom'), Slider(value: zoom, min: 1, max: 3, onChanged: (v) => update(() => zoom = v)),
          const Text('Horizontal position'), Slider(value: x, min: -1, max: 1, onChanged: (v) => update(() => x = v)),
          const Text('Vertical position'), Slider(value: y, min: -1, max: 1, onChanged: (v) => update(() => y = v)),
        ])),
        actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save'))],
      )));
      if (accepted != true) return;
      final directory = await getApplicationDocumentsDirectory();
      final saved = await File(selected.path).copy('${directory.path}/car_photo_${DateTime.now().microsecondsSinceEpoch}.jpg');
      final prefs = await SharedPreferences.getInstance();
      final oldPath = prefs.getString('car_photo');
      await prefs.setString('car_photo', saved.path);
      await prefs.setBool('show_illustration', false);
      await prefs.setDouble('photo_zoom', zoom);
      await prefs.setDouble('photo_x', x);
      await prefs.setDouble('photo_y', y);
      if (mounted) setState(() { _photoPath = saved.path; _showIllustration = false; _photoZoom = zoom; _photoX = x; _photoY = y; });
      if (oldPath != null && oldPath.startsWith('${directory.path}${Platform.pathSeparator}car_photo_')) {
        final old = File(oldPath);
        if (await old.exists()) await old.delete();
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not select the photo. Please try again.')));
    }
  }

  Future<void> _removePhoto() async {
    try {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString('car_photo');
    await prefs.remove('car_photo');
    if (mounted) setState(() => _photoPath = null);
    final directory = await getApplicationDocumentsDirectory();
    if (path != null && path.startsWith('${directory.path}${Platform.pathSeparator}car_photo_')) {
      final file = File(path);
      if (await file.exists()) await file.delete();
    }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not remove the photo. Please try again.')));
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
            Align(alignment: Alignment.centerRight, child: PopupMenuButton<ThemeMode>(tooltip: 'Appearance', onSelected: setThemePreference, itemBuilder: (_) => const [PopupMenuItem(value: ThemeMode.system, child: Text('System default')), PopupMenuItem(value: ThemeMode.light, child: Text('Light')), PopupMenuItem(value: ThemeMode.dark, child: Text('Dark'))], child: const Icon(Icons.brightness_6_outlined))),
            const SizedBox(height: 8),
            const Text('Driving behavior monitor', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
            const SizedBox(height: 18),
            if (_photoPath == null || _showIllustration) CarIllustration(variant: _illustration) else ClipRRect(borderRadius: BorderRadius.circular(12), child: SizedBox(height: 124, width: double.infinity, child: _photoPreview(_photoPath!, _photoZoom, _photoX, _photoY))),
            Wrap(spacing: 8, children: [
              TextButton.icon(onPressed: () => _choosePhoto(ImageSource.gallery), icon: const Icon(Icons.photo_library_outlined), label: const Text('Choose photo')),
              TextButton.icon(onPressed: () => _choosePhoto(ImageSource.camera), icon: const Icon(Icons.camera_alt_outlined), label: const Text('Take photo')),
              if (_photoPath != null) TextButton(onPressed: _removePhoto, child: const Text('Remove')),
              PopupMenuButton<int>(tooltip: 'Choose illustration', onSelected: (value) async { final prefs = await SharedPreferences.getInstance(); if (value >= 0) await prefs.setInt('car_illustration', value); await prefs.setBool('show_illustration', value >= 0); if (mounted) setState(() { if (value >= 0) _illustration = value; _showIllustration = value >= 0; }); }, itemBuilder: (_) => [if (_photoPath != null) const PopupMenuItem(value: -1, child: Text('My photo')), const PopupMenuItem(value: 0, child: Text('Car')), const PopupMenuItem(value: 1, child: Text('Electric car')), const PopupMenuItem(value: 2, child: Text('Van'))], child: const Padding(padding: EdgeInsets.all(12), child: Text('Appearance'))),
            ]),
            const SizedBox(height: 6),
            Text(_photoPath == null || _showIllustration ? 'Illustration' : 'Photo stored on this device', style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
            const SizedBox(height: 18),
            const Text('Record your driving session using phone sensors and review your journey afterwards.', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 14),
            Text('Explore speeding up, braking and turning.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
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
              style: OutlinedButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.primary, side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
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
