import 'package:material_ui/material_ui.dart';

import '../widgets/orniva_empty_state.dart';
import '../widgets/orniva_page_container.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Collection')),
      body: const OrnivaPageContainer(
        child: OrnivaEmptyState(
          icon: Icons.bookmark_outline,
          title: 'No saved designs or bookmarks yet',
          message: 'Saved designs and bookmarked crafts are stored offline on this device.',
        ),
      ),
    );
  }
}
