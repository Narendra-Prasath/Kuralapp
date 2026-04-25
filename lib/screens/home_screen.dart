import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../data/kurals_data.dart';
import '../theme/app_theme.dart';
import '../widgets/kural_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _currentIndex;
  late KuralsDataService _service;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _service = context.read<KuralsDataService>();
    _currentIndex = _getDailyKuralIndex();
  }

  int _getDailyKuralIndex() {
    final now = DateTime.now();
    final startOfYear = DateTime(now.year, 1, 1);
    final dayOfYear = now.difference(startOfYear).inDays;
    return dayOfYear % _service.length;
  }

  String _formatDate() {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final now = DateTime.now();
    return '${now.day} ${months[now.month - 1]} ${now.year}';
  }

  void _goToNext() {
    setState(() {
      _currentIndex = (_currentIndex + 1) % _service.length;
    });
  }

  void _goToPrevious() {
    setState(() {
      _currentIndex = (_currentIndex - 1 + _service.length) % _service.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final allKurals = _service.allKurals;
    final currentKural = allKurals[_currentIndex];
    final isDailyIndex = _currentIndex == _getDailyKuralIndex();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Daily label row
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                Text(
                  isDailyIndex ? '☀ ' : '📖 ',
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  isDailyIndex ? "TODAY'S KURAL" : "KURAL ${currentKural.number}",
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMuted,
                    letterSpacing: 0.5,
                  ),
                ),
                const Spacer(),
                Text(
                  _formatDate(),
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textMuted.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),

          // Kural card with swipe support
          KuralCard(
            key: ValueKey(currentKural.number),
            kural: currentKural,
            isDaily: isDailyIndex,
            onSwipeLeft: _goToNext,
            onSwipeRight: _goToPrevious,
          ),

          // Swipe hint
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '← swipe to navigate →',
                style: GoogleFonts.inter(
                  fontSize: 11.5,
                  color: AppColors.textMuted.withValues(alpha: 0.5),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
