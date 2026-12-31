import 'package:material_ui/material_ui.dart';

import '../widgets/orniva_empty_state.dart';
import '../widgets/orniva_page_container.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Explore Heritage')),
      body: const OrnivaPageContainer(
        child: OrnivaEmptyState(
          icon: Icons.explore_outlined,
          title: 'Traditional jewellery learning modules',
          message: 'Explore Kundan, Temple, Meenakari, and Tarakasi heritage crafts.',
        ),
      ),
    );
  }
}
