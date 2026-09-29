import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppLogo extends StatelessWidget {
  final double height;
  final double? width;
  final bool showText;
  final bool darkBackground;

  const AppLogo({
    super.key,
    this.height = 42,
    this.width,
    this.showText = true,
    this.darkBackground = true,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      height: height,
      width: width,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        // Fallback custom painted logo if asset load fails
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: darkBackground ? AppTheme.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.duckYellow.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: AppTheme.duckYellow,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.sensors_rounded, color: Colors.black, size: 18),
              ),
              if (showText) ...[
                const SizedBox(width: 8),
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: height * 0.45,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                      color: darkBackground ? Colors.white : Colors.black,
                    ),
                    children: const [
                      TextSpan(text: 'Duck'),
                      TextSpan(
                        text: 'Sense',
                        style: TextStyle(color: AppTheme.duckYellow),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
