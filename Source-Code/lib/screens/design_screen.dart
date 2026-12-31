import 'package:material_ui/material_ui.dart';

class DesignScreen extends StatelessWidget {
  const DesignScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Design Studio')),
      body: const Center(
        child: Text('Create custom traditional jewellery concepts'),
      ),
    );
  }
}
