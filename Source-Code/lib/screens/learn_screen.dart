import 'package:material_ui/material_ui.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Learn Heritage')),
      body: const Center(
        child: Text('Traditional jewellery learning modules'),
      ),
    );
  }
}
