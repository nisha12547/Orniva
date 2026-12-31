import 'package:material_ui/material_ui.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Collection')),
      body: const Center(
        child: Text('No saved designs or bookmarks yet'),
      ),
    );
  }
}
