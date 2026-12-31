import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../models/jewellery_piece.dart';

/// Renders a jewellery photograph from local assets with a graceful styled fallback.
class JewelleryPhoto extends StatelessWidget {
  const JewelleryPhoto({
    super.key,
    required this.piece,
    this.fit = BoxFit.cover,
    this.fallbackIconSize = 30,
  });

  final JewelleryPiece piece;
  final BoxFit fit;
  final double fallbackIconSize;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      piece.imagePath,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      semanticLabel: piece.name,
      gaplessPlayback: true,
      errorBuilder: (context, _, _) {
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                piece.accentColor,
                Color.lerp(piece.accentColor, AppColors.maroonDeep, 0.45)!,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: Container(
              width: fallbackIconSize * 2,
              height: fallbackIconSize * 2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.16),
                border: Border.all(
                  color: AppColors.goldLight.withValues(alpha: 0.7),
                  width: 1.4,
                ),
              ),
              child: Icon(
                piece.icon,
                color: AppColors.goldSoft,
                size: fallbackIconSize,
              ),
            ),
          ),
        );
      },
    );
  }
}
