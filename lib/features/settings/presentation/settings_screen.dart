import 'package:material_ui/material_ui.dart';

/// Placeholder. Sound, music and language settings come with Phase 3
/// (persistence) and Phase 5 (audio).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: const Center(child: Text('Ayarlar yakında eklenecek.')),
    );
  }
}
