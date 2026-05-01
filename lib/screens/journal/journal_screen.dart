import 'package:flutter/material.dart';
import 'package:flutter_app/modules/dreams/models/dream.dart';
import 'package:flutter_app/modules/dreams/providers/dream_provider.dart';
import 'package:flutter_app/modules/dreams/repositories/dream_repository.dart';
import 'package:flutter_app/router/app_router.dart';
import 'package:flutter_app/utils/res/app_colors.dart';
import 'package:flutter_app/utils/res/app_strings.dart';
import 'package:flutter_app/widgets/lumen_chip.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  late final DreamProvider _provider;
  bool _searching = false;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _provider = DreamProvider();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider.load();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _provider.dispose();
    super.dispose();
  }

  Future<void> _refresh() => _provider.load(filter: _provider.filter, search: _searchCtrl.text);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<DreamProvider>.value(
      value: _provider,
      child: Consumer<DreamProvider>(
        builder: (context, dreams, _) {
          return RefreshIndicator(
            onRefresh: _refresh,
            color: AppColors.accentPurple,
            backgroundColor: AppColors.bgCard,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _searching
                          ? TextField(
                              controller: _searchCtrl,
                              autofocus: true,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 16,
                              ),
                              cursorColor: AppColors.accentPurple,
                              textInputAction: TextInputAction.search,
                              onSubmitted: (q) =>
                                  dreams.load(filter: dreams.filter, search: q),
                              decoration: const InputDecoration(
                                hintText: 'Search dreams…',
                                hintStyle: TextStyle(
                                  color: AppColors.textTertiary,
                                  fontSize: 16,
                                ),
                                border: InputBorder.none,
                                isCollapsed: true,
                              ),
                            )
                          : Text(
                              AppStrings.journalTitle,
                              style: Theme.of(context).textTheme.displayMedium,
                            ),
                    ),
                    _iconBtn(
                      _searching ? Icons.close : Icons.search,
                      () {
                        setState(() {
                          _searching = !_searching;
                          if (!_searching) {
                            _searchCtrl.clear();
                            dreams.load(filter: dreams.filter, search: '');
                          }
                        });
                      },
                    ),
                    const SizedBox(width: 8),
                    _iconBtn(
                      Icons.tune,
                      () => context.push(AppRoutes.dreamPatterns),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    _filterTab(
                      AppStrings.journalAll,
                      DreamsFilter.all,
                      dreams,
                    ),
                    const SizedBox(width: 8),
                    _filterTab(
                      AppStrings.journalWeek,
                      DreamsFilter.week,
                      dreams,
                    ),
                    const SizedBox(width: 8),
                    _filterTab(
                      AppStrings.journalMonth,
                      DreamsFilter.month,
                      dreams,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (dreams.isLoading && dreams.dreams.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 60),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.accentPurple,
                      ),
                    ),
                  )
                else if (dreams.errorMessage != null && dreams.dreams.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(
                        dreams.errorMessage!,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  )
                else if (dreams.dreams.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 60),
                    child: Center(
                      child: Text(
                        'No dreams yet. Tap the mic to record your first.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textTertiary),
                      ),
                    ),
                  )
                else
                  ...dreams.dreams.map(
                    (d) => _DreamTile(
                      dream: d,
                      onTap: () => context.push(
                        '${AppRoutes.dreamInterpretation}/${d.id}',
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _filterTab(String label, DreamsFilter f, DreamProvider dreams) {
    final active = dreams.filter == f;
    const dur = Duration(milliseconds: 160);
    return AnimatedContainer(
      duration: dur,
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: active ? AppColors.accentPurple : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: active ? AppColors.accentPurple : AppColors.bgBorder,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: () => dreams.load(filter: f, search: _searchCtrl.text),
          borderRadius: BorderRadius.circular(20),
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.white.withValues(alpha: 0.04),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: AnimatedDefaultTextStyle(
              duration: dur,
              curve: Curves.easeOut,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: active ? AppColors.bgDeep : AppColors.textSecondary,
              ),
              child: Text(label),
            ),
          ),
        ),
      ),
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.bgBorder),
          ),
          child: Icon(icon, size: 18, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}

class _DreamTile extends StatelessWidget {
  final Dream dream;
  final VoidCallback onTap;
  const _DreamTile({required this.dream, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final title = (dream.title?.isNotEmpty ?? false)
        ? dream.title!
        : 'Untitled dream';
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 44,
                child: Column(
                  children: [
                    Text(
                      dream.dateNumber,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(
                            fontSize: 24,
                            color: AppColors.textPrimary,
                          ),
                    ),
                    Text(
                      dream.dateDay,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textTertiary,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 14),
                width: 1,
                height: 64,
                color: AppColors.bgBorder,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontSize: 18),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      dream.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        ...dream.typeTags.map(
                          (t) => LumenChip(
                            label: t,
                            selected: true,
                            tone: LumenChipTone.purple,
                            small: true,
                          ),
                        ),
                        ...dream.emotionTags.map(
                          (t) => LumenChip(
                            label: t,
                            selected: true,
                            tone: LumenChipTone.gold,
                            small: true,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
