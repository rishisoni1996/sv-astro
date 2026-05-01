import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_app/modules/interpretations/models/dream_symbol.dart';
import 'package:flutter_app/modules/patterns/models/emotional_theme.dart';
import 'package:flutter_app/modules/patterns/providers/patterns_provider.dart';
import 'package:flutter_app/modules/users/providers/user_provider.dart';
import 'package:flutter_app/router/app_router.dart';
import 'package:flutter_app/utils/res/app_colors.dart';
import 'package:flutter_app/utils/res/app_strings.dart';
import 'package:flutter_app/widgets/lumen_app_bar.dart';
import 'package:flutter_app/widgets/lumen_card.dart';
import 'package:flutter_app/widgets/painters/pie_chart_painter.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class PatternsScreen extends StatelessWidget {
  const PatternsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PatternsProvider()..load(),
      child: Consumer<PatternsProvider>(
        builder: (context, prov, _) {
          final p = prov.data;
          final isPremium =
              context.watch<UserProvider>().user?.isPremium ?? false;

          return Scaffold(
            backgroundColor: AppColors.bgDeep,
            body: SafeArea(
              child: Column(
                children: [
                  const LumenAppBar(showBack: true),
                  Expanded(
                    child: prov.isLoading && p == null
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.accentPurple,
                            ),
                          )
                        : prov.errorMessage != null && p == null
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Text(
                                    prov.errorMessage!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: prov.load,
                                color: AppColors.accentPurple,
                                backgroundColor: AppColors.bgCard,
                                child: ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.fromLTRB(
                                    24,
                                    0,
                                    24,
                                    32,
                                  ),
                                  children: [
                                    Text(
                                      AppStrings.patternsTitle,
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayMedium,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      AppStrings.patternsSubtitle,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                    const SizedBox(height: 28),
                                    if (p?.recurringSymbols.isNotEmpty ??
                                        false) ...[
                                      Text(
                                        AppStrings.patternsSymbols,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium
                                            ?.copyWith(
                                              color: AppColors.accentPurple,
                                              letterSpacing: 1.4,
                                            ),
                                      ),
                                      const SizedBox(height: 14),
                                      SizedBox(
                                        height: 150,
                                        child: ListView.separated(
                                          scrollDirection: Axis.horizontal,
                                          itemCount: p!.recurringSymbols.length,
                                          separatorBuilder: (_, __) =>
                                              const SizedBox(width: 12),
                                          itemBuilder: (_, i) => _SymbolTile(
                                            p.recurringSymbols[i],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 28),
                                    ],
                                    if (p?.themes.isNotEmpty ?? false) ...[
                                      Text(
                                        AppStrings.patternsThemes,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium
                                            ?.copyWith(
                                              color: AppColors.accentPurple,
                                              letterSpacing: 1.4,
                                            ),
                                      ),
                                      const SizedBox(height: 14),
                                      LumenCard(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 18,
                                          vertical: 20,
                                        ),
                                        child: Row(
                                          children: [
                                            PieChart(
                                              segments: p!.themes
                                                  .map(
                                                    (t) => PieSegment(
                                                      label: t.label,
                                                      percent: t.percent,
                                                      color: t.color,
                                                    ),
                                                  )
                                                  .toList(),
                                              size: 110,
                                              strokeWidth: 14,
                                            ),
                                            const SizedBox(width: 18),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  for (var i = 0;
                                                      i < p.themes.length;
                                                      i++) ...[
                                                    _LegendRow(
                                                      theme: p.themes[i],
                                                    ),
                                                    if (i != p.themes.length - 1)
                                                      const SizedBox(height: 10),
                                                  ],
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 28),
                                    ],
                                    _WeeklySummary(
                                      summary: p?.weeklySummary,
                                      locked: (p?.isSummaryLocked ?? true) &&
                                          !isPremium,
                                      onUnlock: () =>
                                          context.push(AppRoutes.paywallA),
                                    ),
                                  ],
                                ),
                              ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SymbolTile extends StatelessWidget {
  final DreamSymbol symbol;
  const _SymbolTile(this.symbol);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 158,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.bgBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(symbol.emoji, style: const TextStyle(fontSize: 26)),
          const Spacer(),
          Text(
            symbol.name,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Appeared ${symbol.occurrenceCount} times',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w400,
              height: 1.3,
            ),
          ),
          Text(
            'Last seen ${symbol.lastSeenLabel}',
            style: const TextStyle(
              color: AppColors.textTertiary,
              fontSize: 12,
              fontWeight: FontWeight.w400,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  final EmotionalTheme theme;
  const _LegendRow({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: theme.color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            theme.label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          '${theme.percent.toInt()}%',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _WeeklySummary extends StatelessWidget {
  final String? summary;
  final bool locked;
  final VoidCallback? onUnlock;
  const _WeeklySummary({
    required this.summary,
    required this.locked,
    this.onUnlock,
  });

  @override
  Widget build(BuildContext context) {
    final body = Text(
      summary ??
          'Your weekly summary unlocks once we have a few more dreams to read.',
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.textPrimary,
            fontSize: 15,
            height: 1.55,
          ),
    );

    final card = LumenCard(
      gradient: AppColors.cardOverlay,
      border: AppColors.accentPurple.withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppStrings.patternsWeekly,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.accentPurple,
                        letterSpacing: 1.4,
                      ),
                ),
              ),
              if (locked) const _PremiumBadge(),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'A week of containment and escape.',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
          ),
          const SizedBox(height: 14),
          if (locked)
            ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
              child: body,
            )
          else
            body,
        ],
      ),
    );

    if (!locked) return card;

    return GestureDetector(
      onTap: onUnlock,
      behavior: HitTestBehavior.opaque,
      child: card,
    );
  }
}

class _PremiumBadge extends StatelessWidget {
  const _PremiumBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.tagGoldBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.tagGoldBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.lock_outline,
            size: 11,
            color: AppColors.accentGold,
          ),
          const SizedBox(width: 4),
          Text(
            AppStrings.patternsPremium,
            style: const TextStyle(
              color: AppColors.accentGold,
              fontWeight: FontWeight.w700,
              fontSize: 10,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
