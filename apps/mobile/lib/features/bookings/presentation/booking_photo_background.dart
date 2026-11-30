// kit-boundary: uses the domain types of another feature directly; features export no public index yet.
import 'package:material_ui/material_ui.dart';

import '../../../theme/tokens.dart';
import '../../venues/presentation/photos.dart';

/// The photo of the sport at the top of the screen, which fades into the background
/// downwards.
class BookingPhotoBackground extends StatelessWidget {
  const BookingPhotoBackground({super.key, required this.sport});

  final String sport;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: 440,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PhotoWithScrim(
            image: sportPhoto(sport),
            child: const SizedBox.expand(),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.6, 1],
                colors: [p.bgBase.withValues(alpha: 0), p.bgBase],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
