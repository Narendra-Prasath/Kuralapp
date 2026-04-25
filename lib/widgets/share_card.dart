import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/kural.dart';
import '../theme/app_theme.dart';

/// A vertical story card (1080×1920) designed for WhatsApp Status sharing.
class ShareCardWidget extends StatelessWidget {
  final Kural kural;

  const ShareCardWidget({super.key, required this.kural});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1080,
      height: 1920,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFF7F3EE),
            Color(0xFFEDE5DA),
            Color(0xFFF2EDE6),
            Color(0xFFF7F3EE),
          ],
          stops: [0.0, 0.35, 0.7, 1.0],
        ),
      ),
      child: Stack(
        children: [
          // Decorative corner accents
          Positioned(
            top: 50,
            left: 50,
            child: _buildCornerDecor(),
          ),
          Positioned(
            top: 50,
            right: 50,
            child: Transform.scale(
              scaleX: -1,
              child: _buildCornerDecor(),
            ),
          ),
          Positioned(
            bottom: 50,
            left: 50,
            child: Transform.scale(
              scaleY: -1,
              child: _buildCornerDecor(),
            ),
          ),
          Positioned(
            bottom: 50,
            right: 50,
            child: Transform.rotate(
              angle: 3.14159,
              child: _buildCornerDecor(),
            ),
          ),

          // Main content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 90, vertical: 80),
            child: Column(
              children: [
                const SizedBox(height: 80),

                // Top: "Today's Kural" with sunrise emoji
                Text(
                  '🌅',
                  style: const TextStyle(fontSize: 52),
                ),

                const SizedBox(height: 24),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF7A4E2D).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: const Color(0xFF7A4E2D).withValues(alpha: 0.15),
                    ),
                  ),
                  child: Text(
                    "Today's Kural",
                    style: GoogleFonts.inter(
                      fontSize: 30,
                      fontWeight: FontWeight.w500,
                      color: AppColors.accent,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),

                const Spacer(flex: 3),

                // Middle: Tamil verse
                Text(
                  kural.tamilVerse,
                  style: GoogleFonts.notoSerifTamil(
                    fontSize: 54,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.8,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 56),

                // Decorative divider
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 1.5,
                      color: AppColors.accentSoft,
                    ),
                    const SizedBox(width: 20),
                    Text(
                      '✦',
                      style: TextStyle(
                        fontSize: 18,
                        color: AppColors.accentSoft,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Container(
                      width: 80,
                      height: 1.5,
                      color: AppColors.accentSoft,
                    ),
                  ],
                ),

                const Spacer(flex: 2),

                // Bottom: Short meaning (English translation)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    '"${kural.englishTranslation}"',
                    style: GoogleFonts.inter(
                      fontSize: 34,
                      fontWeight: FontWeight.w400,
                      fontStyle: FontStyle.italic,
                      color: AppColors.textSecondary,
                      height: 1.6,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                const Spacer(flex: 3),

                // Kural number
                Text(
                  'Thirukkural ${kural.number}',
                  style: GoogleFonts.inter(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accent,
                    letterSpacing: 1.0,
                  ),
                ),

                const SizedBox(height: 40),

                // Footer divider
                Container(
                  width: 140,
                  height: 1,
                  color: AppColors.border,
                ),

                const SizedBox(height: 24),

                // Footer branding
                Text(
                  'Shared from Daily Kural App',
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textMuted,
                    letterSpacing: 0.5,
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCornerDecor() {
    return SizedBox(
      width: 50,
      height: 50,
      child: CustomPaint(
        painter: _CornerDecorPainter(color: AppColors.accentSoft),
      ),
    );
  }
}

class _CornerDecorPainter extends CustomPainter {
  final Color color;

  _CornerDecorPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Captures the [ShareCardWidget] as a PNG image (1080×1920).
Future<Uint8List?> captureShareCard(
  GlobalKey repaintBoundaryKey,
) async {
  try {
    final boundary = repaintBoundaryKey.currentContext?.findRenderObject()
        as RenderRepaintBoundary?;
    if (boundary == null) return null;

    final image = await boundary.toImage(pixelRatio: 1.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  } catch (e) {
    debugPrint('Failed to capture share card: $e');
    return null;
  }
}
