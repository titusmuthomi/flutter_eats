import 'package:flutter/material.dart';

/// Network image with loading and error placeholders.
class RecipeImage extends StatelessWidget {
  final String url;
  final BoxFit fit;

  const RecipeImage({super.key, required this.url, this.fit = BoxFit.cover});

  Widget _placeholder(IconData icon) => Container(
        color: Colors.grey.shade800,
        alignment: Alignment.center,
        child: Icon(icon, color: Colors.white54, size: 40),
      );

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return _placeholder(Icons.restaurant);
    return Image.network(
      url,
      fit: fit,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        final total = progress.expectedTotalBytes;
        return Container(
          color: Colors.grey.shade800,
          alignment: Alignment.center,
          child: CircularProgressIndicator(
            value: total == null ? null : progress.cumulativeBytesLoaded / total,
          ),
        );
      },
      errorBuilder: (context, error, stack) => _placeholder(Icons.broken_image),
    );
  }
}
