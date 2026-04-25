import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart' as share_plus;
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import '../models/kural.dart';
import '../providers/favorites_provider.dart';
import '../theme/app_theme.dart';
import 'share_card.dart';

class KuralCard extends StatefulWidget {
  final Kural kural;
  final bool isDaily;
  final VoidCallback? onSwipeLeft;
  final VoidCallback? onSwipeRight;

  const KuralCard({
    super.key,
    required this.kural,
    this.isDaily = false,
    this.onSwipeLeft,
    this.onSwipeRight,
  });

  @override
  State<KuralCard> createState() => _KuralCardState();
}

class _KuralCardState extends State<KuralCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 350),
      vsync: this,
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 0.9), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.0), weight: 40),
    ]).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _showToast(BuildContext context, String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.only(bottom: 80, left: 48, right: 48),
      ),
    );
  }

  void _handleFavorite(BuildContext context) {
    final provider = context.read<FavoritesProvider>();
    provider.toggleFavorite(widget.kural.number);
    _animController.forward(from: 0);
    _showToast(
      context,
      provider.isFavorited(widget.kural.number)
          ? 'Added to favorites ♥'
          : 'Removed from favorites',
    );
  }

  Future<void> _handleShare(BuildContext context) async {
    final cardKey = GlobalKey();

    // Show a loading indicator
    _showToast(context, 'Creating share card...');

    // Insert the share card offscreen using an Overlay
    final overlay = Overlay.of(context);
    final entry = OverlayEntry(
      builder: (_) => Positioned(
        left: -2000,
        top: -2000,
        child: RepaintBoundary(
          key: cardKey,
          child: ShareCardWidget(kural: widget.kural),
        ),
      ),
    );
    overlay.insert(entry);

    // Wait for the widget to render
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      final imageBytes = await captureShareCard(cardKey);
      entry.remove();

      if (imageBytes == null) {
        // Fallback to text share
        _shareAsText();
        return;
      }

      final tempDir = await getTemporaryDirectory();
      final file = File(
        '${tempDir.path}/thirukkural_${widget.kural.number}.png',
      );
      await file.writeAsBytes(imageBytes);

      await share_plus.Share.shareXFiles(
        [share_plus.XFile(file.path)],
        text:
            'திருக்குறள் ${widget.kural.number} — ${widget.kural.englishTranslation}',
      );
    } catch (e) {
      entry.remove();
      debugPrint('Share failed: $e');
      _shareAsText();
    }
  }

  void _shareAsText() {
    final k = widget.kural;
    final shareText =
        '${k.tamilVerse}\n\n${k.englishTranslation}\n\n— Thirukkural ${k.number}';
    share_plus.Share.share(shareText);
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isFav = context.watch<FavoritesProvider>().isFavorited(widget.kural.number);

    return GestureDetector(
      onTap: _toggleExpanded,
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity == null) return;
        // Swipe left → next
        if (details.primaryVelocity! < -200) {
          widget.onSwipeLeft?.call();
        }
        // Swipe right → previous
        else if (details.primaryVelocity! > 200) {
          widget.onSwipeRight?.call();
        }
      },
      child: AnimatedSize(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        alignment: Alignment.topCenter,
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D2F2F2F),
                blurRadius: 12,
                spreadRadius: 0,
                offset: Offset(0, 2),
              ),
              BoxShadow(
                color: Color(0x082F2F2F),
                blurRadius: 4,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Kural number badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0x197A4E2D), Color(0x0D7A4E2D)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'குறள் ${widget.kural.number}',
                    style: theme.textTheme.labelMedium,
                  ),
                ),

                const SizedBox(height: 20),

                // Tamil verse
                Text(
                  widget.kural.tamilVerse,
                  style: widget.isDaily
                      ? theme.textTheme.displayMedium
                      : theme.textTheme.headlineLarge,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 16),

                // Divider
                Container(
                  width: 48,
                  height: 1.5,
                  decoration: BoxDecoration(
                    color: AppColors.accentSoft,
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),

                const SizedBox(height: 20),

                // English translation
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    '"${widget.kural.englishTranslation}"',
                    style: widget.isDaily
                        ? theme.textTheme.bodyLarge
                            ?.copyWith(fontSize: 16.5)
                        : theme.textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                ),

                // Expand hint (when collapsed)
                if (!_isExpanded) ...[
                  const SizedBox(height: 12),
                  AnimatedOpacity(
                    opacity: _isExpanded ? 0.0 : 1.0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 22,
                      color: AppColors.textMuted.withValues(alpha: 0.5),
                    ),
                  ),
                ],

                // Expandable meaning sections
                if (_isExpanded) ...[
                  const SizedBox(height: 20),

                  // Tamil meaning section
                  _buildMeaningSection(
                    context,
                    label: 'பொருள் · TAMIL MEANING',
                    content: widget.kural.tamilMeaning,
                    style: theme.textTheme.bodyMedium!,
                  ),

                  const SizedBox(height: 12),

                  // English meaning section
                  _buildMeaningSection(
                    context,
                    label: 'MEANING · ENGLISH',
                    content: widget.kural.englishMeaning,
                    style: theme.textTheme.bodySmall!,
                  ),
                ],

                const SizedBox(height: 20),

                // Footer divider
                Container(
                  height: 1,
                  color: AppColors.border,
                ),

                const SizedBox(height: 16),

                // Action buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Favorite button
                    ScaleTransition(
                      scale: _scaleAnimation,
                      child: _ActionPill(
                        icon: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          size: 16,
                          color: isFav ? AppColors.favorite : AppColors.textMuted,
                        ),
                        label: isFav ? 'Favorited' : 'Favorite',
                        isActive: isFav,
                        activeColor: AppColors.favorite,
                        onTap: () => _handleFavorite(context),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Share button
                    _ActionPill(
                      icon: const Icon(
                        Icons.ios_share,
                        size: 16,
                        color: AppColors.textMuted,
                      ),
                      label: 'Share',
                      isActive: false,
                      onTap: () => _handleShare(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMeaningSection(
    BuildContext context, {
    required String label,
    required String content,
    required TextStyle style,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 12),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Color(0x99E5DDD3),
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 6),
          Text(content, style: style),
        ],
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  final Widget icon;
  final String label;
  final bool isActive;
  final Color? activeColor;
  final VoidCallback onTap;

  const _ActionPill({
    required this.icon,
    required this.label,
    required this.isActive,
    this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isActive
                  ? (activeColor ?? AppColors.accent).withValues(alpha: 0.25)
                  : AppColors.border,
            ),
            color: isActive
                ? (activeColor ?? AppColors.accent).withValues(alpha: 0.05)
                : Colors.transparent,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 12.8,
                  fontWeight: FontWeight.w500,
                  color: isActive
                      ? (activeColor ?? AppColors.accent)
                      : AppColors.textMuted,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
