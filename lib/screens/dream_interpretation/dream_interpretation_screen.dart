import 'package:flutter/material.dart';
import 'package:flutter_app/modules/dreams/models/dream.dart';
import 'package:flutter_app/modules/dreams/repositories/dream_repository.dart';
import 'package:flutter_app/modules/interpretations/models/dream_symbol.dart';
import 'package:flutter_app/modules/interpretations/providers/interpretation_provider.dart';
import 'package:flutter_app/modules/users/providers/user_provider.dart';
import 'package:flutter_app/router/app_router.dart';
import 'package:flutter_app/utils/res/app_colors.dart';
import 'package:flutter_app/utils/res/app_strings.dart';
import 'package:flutter_app/widgets/lumen_app_bar.dart';
import 'package:flutter_app/widgets/lumen_card.dart';
import 'package:flutter_app/widgets/lumen_chip.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class DreamInterpretationScreen extends StatefulWidget {
  final String dreamId;
  const DreamInterpretationScreen({super.key, required this.dreamId});

  @override
  State<DreamInterpretationScreen> createState() =>
      _DreamInterpretationScreenState();
}

class _DreamInterpretationScreenState extends State<DreamInterpretationScreen> {
  final _interp = InterpretationProvider();
  final _dreamRepo = DreamRepository();
  Dream? _dream;
  bool _dreamLoading = true;
  String? _dreamError;
  bool _contentExpanded = false;

  @override
  void initState() {
    super.initState();
    _loadDream();
    _interp.startFor(widget.dreamId);
  }

  Future<void> _loadDream() async {
    final res = await _dreamRepo.getById(widget.dreamId);
    if (!mounted) return;
    final is2xx =
        res != null && res.statusCode >= 200 && res.statusCode < 300;
    setState(() {
      if (is2xx && res.data != null) {
        _dream = res.data;
      } else {
        _dreamError = res?.message ?? 'Failed to load dream';
      }
      _dreamLoading = false;
    });
  }

  @override
  void dispose() {
    _interp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<InterpretationProvider>.value(
      value: _interp,
      child: Consumer<InterpretationProvider>(
        builder: (context, interp, _) {
          final isPremium =
              context.watch<UserProvider>().user?.isPremium ?? false;
          final dream = _dream;
          final i = interp.interpretation;

          return Scaffold(
            backgroundColor: AppColors.bgDeep,
            body: SafeArea(
              child: Column(
                children: [
                  LumenAppBar(
                    title: dream?.dateNumber.isNotEmpty == true
                        ? '${dream!.dateDay} ${dream.dateNumber}'
                        : '',
                    actions: [
                      LumenAppBarAction(icon: Icons.ios_share, onTap: () {}),
                    ],
                  ),
                  if (_dreamLoading || (interp.isLoading && i == null))
                    const Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              color: AppColors.accentPurple,
                            ),
                            SizedBox(height: 18),
                            Text(
                              'Reading the dream…',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (_dreamError != null && dream == null)
                    Expanded(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            _dreamError!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                        children: [
                          if (dream != null) ...[
                            Wrap(
                              spacing: 6,
                              children: dream.typeTags
                                  .map(
                                    (t) => LumenChip(
                                      label: t,
                                      selected: true,
                                      tone: LumenChipTone.purple,
                                      small: true,
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              (dream.title?.isNotEmpty ?? false)
                                  ? dream.title!
                                  : 'Untitled dream',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 16),
                            _DreamContentCard(
                              content: dream.content,
                              expanded: _contentExpanded,
                              onToggle: () => setState(
                                () => _contentExpanded = !_contentExpanded,
                              ),
                            ),
                            const SizedBox(height: 22),
                          ],
                          if (i == null || i.status == 'pending' ||
                              i.status == 'processing')
                            const _InterpretingPlaceholder()
                          else if (i.status == 'failed')
                            _ErrorCard(
                              message:
                                  'Interpretation failed. Try again in a moment.',
                              onRetry: interp.isLoading
                                  ? null
                                  : () => interp.startFor(widget.dreamId),
                            )
                          else ...[
                            _Section(
                              icon: Icons.auto_awesome,
                              title: AppStrings.interpCoreMeaning,
                              body: i.coreMeaning ?? '',
                              tint: AppColors.accentPurple,
                            ),
                            const SizedBox(height: 16),
                            if (i.isPremiumLocked && !isPremium)
                              _LockedSections(
                                onUnlock: () =>
                                    context.push(AppRoutes.paywallA),
                              )
                            else ...[
                              _Section(
                                icon: Icons.visibility_outlined,
                                title: AppStrings.interpReveals,
                                body: i.whatReveals ?? '',
                                tint: AppColors.accentTeal,
                              ),
                              const SizedBox(height: 16),
                              _Section(
                                icon: Icons.wb_sunny_outlined,
                                title: AppStrings.interpGuidance,
                                body: i.guidance ?? '',
                                tint: AppColors.accentGold,
                              ),
                            ],
                            const SizedBox(height: 24),
                            if (i.symbols.isNotEmpty) ...[
                              Text(
                                AppStrings.interpSymbols,
                                style:
                                    Theme.of(context).textTheme.labelMedium,
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                height: 144,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: i.symbols.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(width: 12),
                                  itemBuilder: (_, idx) =>
                                      _SymbolCard(symbol: i.symbols[idx]),
                                ),
                              ),
                            ],
                          ],
                        ],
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

class _DreamContentCard extends StatelessWidget {
  final String content;
  final bool expanded;
  final VoidCallback onToggle;
  const _DreamContentCard({
    required this.content,
    required this.expanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.bodyLarge?.copyWith(
          fontSize: 14,
          color: AppColors.textPrimary,
          height: 1.5,
        );
    return LumenCard(
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tp = TextPainter(
            text: TextSpan(text: content, style: textStyle),
            maxLines: 3,
            textDirection: TextDirection.ltr,
          )..layout(maxWidth: constraints.maxWidth);
          final overflows = tp.didExceedMaxLines;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                content,
                maxLines: expanded ? null : 3,
                overflow: expanded ? null : TextOverflow.ellipsis,
                style: textStyle,
              ),
              if (overflows) ...[
                const SizedBox(height: 10),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onToggle,
                  child: Text(
                    expanded ? 'Show less' : AppStrings.interpReadFull,
                    style: const TextStyle(
                      color: AppColors.accentPurple,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _InterpretingPlaceholder extends StatelessWidget {
  const _InterpretingPlaceholder();

  @override
  Widget build(BuildContext context) {
    return LumenCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
      child: Column(
        children: [
          const CircularProgressIndicator(color: AppColors.accentPurple),
          const SizedBox(height: 18),
          Text(
            'Reading the symbols…',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textPrimary,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'This usually takes a few seconds.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const _ErrorCard({required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return LumenCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.error_outline, color: AppColors.accentGold),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(
                  Icons.refresh,
                  size: 16,
                  color: AppColors.accentPurple,
                ),
                label: const Text(
                  'Try again',
                  style: TextStyle(
                    color: AppColors.accentPurple,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final Color tint;
  const _Section({
    required this.icon,
    required this.title,
    required this.body,
    required this.tint,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: tint, size: 18),
            const SizedBox(width: 10),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: tint,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          body,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.textPrimary,
                fontSize: 15,
                height: 1.55,
              ),
        ),
      ],
    );
  }
}

class _LockedSections extends StatelessWidget {
  final VoidCallback onUnlock;
  const _LockedSections({required this.onUnlock});

  @override
  Widget build(BuildContext context) {
    return LumenCard(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
      gradient: AppColors.cardOverlay,
      border: AppColors.accentPurple.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.lock_outline,
                size: 18,
                color: AppColors.accentPurple,
              ),
              const SizedBox(width: 8),
              Text(
                'What this reveals · Guidance',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.accentPurple,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Unlock the deeper read of this dream — what it reveals about you, and the guidance it carries.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textPrimary,
                  height: 1.5,
                ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: onUnlock,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accentPurple,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.lock_outline,
                      size: 14,
                      color: AppColors.bgDeep,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Unlock',
                      style: TextStyle(
                        color: AppColors.bgDeep,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SymbolCard extends StatelessWidget {
  final DreamSymbol symbol;
  const _SymbolCard({required this.symbol});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 130,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.bgBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(symbol.emoji, style: const TextStyle(fontSize: 22)),
          const Spacer(),
          Text(
            symbol.name,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
          ),
          Text(
            '${symbol.occurrenceCount}×  ·  ${symbol.lastSeenLabel}',
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}
