import 'package:material_ui/material_ui.dart';

import '../widgets/orniva_empty_state.dart';
import '../widgets/orniva_page_container.dart';

class DesignScreen extends StatelessWidget {
  const DesignScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Design Studio')),
      body: const OrnivaPageContainer(
        child: OrnivaEmptyState(
          icon: Icons.auto_awesome_outlined,
          title: 'Create custom jewellery concepts',
          message: 'Combine traditional metals, gemstones, craft styles, and motifs.',
        ),
      ),
    );
  }
}
