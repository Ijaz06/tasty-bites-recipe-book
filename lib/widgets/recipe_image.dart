
import 'package:material_ui/material_ui.dart';

class RecipeImage extends StatelessWidget {
  final String imagePath;
  final double? height;
  final double? width;
  final double borderRadius;
  final BoxFit fit;

  const RecipeImage({
    super.key,
    required this.imagePath,
    this.height,
    this.width,
    this.borderRadius = 16,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        height: height,
        width: width,
        color: const Color(0xFFFFF7F1),
        child: Image.asset(
          imagePath,
          height: height,
          width: width,
          fit: fit,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded || frame != null) {
              return child;
            }

            return SizedBox(
              height: height,
              width: width,
              child: const Center(
                child: CircularProgressIndicator(
                  color: Colors.deepOrange,
                  strokeWidth: 2,
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return SizedBox(
              height: height,
              width: width,
              child: const Center(
                child: Icon(
                  Icons.restaurant,
                  size: 40,
                  color: Colors.deepOrange,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
