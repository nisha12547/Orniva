import 'package:material_ui/material_ui.dart';

import '../constants/app_spacing.dart';

/// Constrains page content width and applies consistent responsive padding.
class OrnivaPageContainer extends StatelessWidget {
  const OrnivaPageContainer({
    super.key,
    required this.child,
    this.maxWidth = AppSpacing.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final horizontal = AppSpacing.horizontalPadding(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontal),
          child: child,
        ),
      ),
    );
  }
}
