import 'package:material_ui/material_ui.dart';

import '../widgets/orniva_empty_state.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Learn Heritage')),
      body: const OrnivaEmptyState(
        icon: Icons.menu_book_outlined,
        title: 'Traditional jewellery learning modules',
        message: 'Explore Kundan, Temple, Meenakari, and Tarakasi heritage crafts.',
      ),
    );
  }
}
