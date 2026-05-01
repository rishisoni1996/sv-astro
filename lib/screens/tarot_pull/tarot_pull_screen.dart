import 'package:flutter/material.dart';
import 'package:flutter_app/modules/readings/models/reading.dart';
import 'package:flutter_app/modules/readings/providers/reading_provider.dart';
import 'package:flutter_app/router/app_router.dart';
import 'package:flutter_app/utils/res/app_colors.dart';
import 'package:flutter_app/utils/res/app_strings.dart';
import 'package:flutter_app/widgets/painters/tarot_fan_painter.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class TarotPullScreen extends StatefulWidget {
  const TarotPullScreen({super.key});

  @override
  State<TarotPullScreen> createState() => _TarotPullScreenState();
}

class _TarotPullScreenState extends State<TarotPullScreen> {
  late final ReadingProvider _readings;

  @override
  void initState() {
    super.initState();
    _readings = ReadingProvider();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _readings.loadSaved();
    });
  }

  @override
  void dispose() {
    _readings.dispose();
    super.dispose();
  }

  Future<void> _onCardTap(int index) async {
    final reading = await _readings.pull();
    if (!mounted) return;
    if (reading != null) {
      await context.push(AppRoutes.tarotMeaning, extra: reading);
      if (!mounted) return;
      _readings.loadSaved();
    } else if (_readings.errorMessage != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.bgCard,
            behavior: SnackBarBehavior.floating,
            content: Text(
              _readings.errorMessage!,
              style: const TextStyle(color: AppColors.textPrimary),
            ),
          ),
        );
    }
  }

  Future<void> _openSaved(Reading reading) async {
    await context.push(AppRoutes.tarotMeaning, extra: reading);
    if (!mounted) return;
    _readings.loadSaved();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ReadingProvider>.value(
      value: _readings,
      child: Consumer<ReadingProvider>(
        builder: (context, readings, _) {
          return Stack(
            children: [
              Column(
                children: [
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        Text(
                          AppStrings.tarotPullHeading,
                          style: Theme.of(context).textTheme.displayMedium,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          AppStrings.tarotPullSubheading,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  TarotFan(
                    cardCount: 11,
                    onCardTap: readings.isPulling ? (_) {} : _onCardTap,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    AppStrings.tarotDeckName,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textTertiary,
                      letterSpacing: 1.3,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: _SavedList(
                      readings: readings.saved,
                      onTap: _openSaved,
                    ),
                  ),
                ],
              ),
              if (readings.isPulling)
                const Positioned.fill(
                  child: ColoredBox(
                    color: Color(0x99000000),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.accentPurple,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SavedList extends StatelessWidget {
  final List<Reading> readings;
  final ValueChanged<Reading> onTap;
  const _SavedList({required this.readings, required this.onTap});

  @override
  Widget build(BuildContext context) {
    if (readings.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            'SAVED',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.textTertiary,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            itemCount: readings.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, idx) => _SavedTile(
              reading: readings[idx],
              onTap: () => onTap(readings[idx]),
            ),
          ),
        ),
      ],
    );
  }
}

class _SavedTile extends StatelessWidget {
  final Reading reading;
  final VoidCallback onTap;
  const _SavedTile({required this.reading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final card = reading.card;
    final keywords = card.keywords.take(3).join(' · ');
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.bgBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF2B0F3A), Color(0xFF0B0B1A)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.accentPurple.withValues(alpha: 0.45),
                  ),
                ),
                child: Text(
                  card.numeral,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentGold,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    if (keywords.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        keywords,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.accentTeal,
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppColors.textTertiary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
