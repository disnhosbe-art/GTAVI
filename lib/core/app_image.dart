import 'package:flutter/material.dart';

/// Shows an image from assets. If the file does not exist yet,
/// it shows a nice placeholder instead (so the app never crashes).
/// To replace a placeholder: just drop the image in assets/images/
/// with the same name used in the data files.
class AppImage extends StatelessWidget {
  final String? asset;
  final double? width;
  final double? height;
  final BoxFit fit;
  final IconData icon;
  final BorderRadius radius;

  const AppImage({
    super.key,
    this.asset,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.icon = Icons.image_outlined,
    this.radius = BorderRadius.zero,
  });

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2B1B5A), Color(0xFF6A1B6E)],
        ),
      ),
      child: Center(child: Icon(icon, color: Colors.white38, size: 34)),
    );
  }


  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: radius,
      child: asset == null
          ? _placeholder()
          : Image.asset(
              asset!,
              width: width,
              height: height,
              fit: fit,
              errorBuilder: (_, __, ___) => _placeholder(),
            ),
    );
  }
}
