import 'package:flutter/material.dart';
import 'package:flutter_app/data/mock_data.dart';
import 'package:flutter_app/modules/auth/providers/auth_provider.dart';
import 'package:flutter_app/modules/users/models/user.dart' as lumen;
import 'package:flutter_app/modules/users/providers/user_provider.dart';
import 'package:flutter_app/router/app_router.dart';
import 'package:flutter_app/utils/res/app_colors.dart';
import 'package:flutter_app/utils/res/app_strings.dart';
import 'package:flutter_app/widgets/lumen_button.dart';
import 'package:flutter_app/widgets/lumen_card.dart';
import 'package:flutter_app/widgets/painters/birth_chart_painter.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class YouScreen extends StatelessWidget {
  const YouScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: Consumer2<UserProvider, AuthProvider>(
        builder: (context, userProv, authProv, _) {
          final lumen.User? user = userProv.user;
          final mock = MockData.currentUser;
          final name = user?.name ?? mock.name;
          final initials = user?.initials.isNotEmpty == true
              ? user!.initials
              : mock.initials;
          final dreamCount = user?.dreamCount ?? mock.dreamCount;
          final memberSince = user?.memberSince ?? mock.memberSince;
          final isPremium = user?.isPremium ?? mock.isPremium;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.avatarGradient,
                    ),
                    child: Text(
                      initials,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: AppColors.bgDeep,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name,
                            style: Theme.of(context).textTheme.headlineSmall),
                        const SizedBox(height: 4),
                        Text(
                          '$dreamCount dreams logged · Member since $memberSince',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              LumenCard(
                child: Row(
                  children: [
                    const BirthChart(size: 84),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            AppStrings.youChartTitle,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textTertiary,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(AppStrings.youChartSigns,
                              style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 6),
                          Text(AppStrings.youChartMeta,
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (isPremium)
                LumenCard(
                  onTap: () => context.push(AppRoutes.paywallA),
                  gradient: AppColors.goldCardGradient,
                  border: AppColors.accentGold.withValues(alpha: 0.5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.auto_awesome,
                              color: AppColors.accentGold, size: 18),
                          SizedBox(width: 8),
                          Text(
                            AppStrings.youPremiumLabel,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.accentGold,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(AppStrings.youPremiumRenews,
                          style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 14),
                      const Text(
                        AppStrings.youManageSub,
                        style: TextStyle(
                          color: AppColors.accentGold,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              if (isPremium) const SizedBox(height: 14),
              LumenCard(
                onTap: () => context.push(AppRoutes.paywallB),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    const Icon(Icons.workspace_premium_outlined,
                        color: AppColors.textSecondary, size: 18),
                    const SizedBox(width: 10),
                    Text(
                      'Preview Paywall B',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    const Spacer(),
                    const Icon(Icons.chevron_right,
                        color: AppColors.textTertiary),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              LumenButton(
                label: 'Sign out',
                variant: LumenButtonVariant.ghost,
                isLoading: authProv.isLoading,
                onPressed: () => _confirmLogout(context, authProv, userProv),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmLogout(
    BuildContext context,
    AuthProvider auth,
    UserProvider user,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        title: const Text('Sign out',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text(
          'You can sign back in any time with your email.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Sign out',
                style: TextStyle(color: AppColors.accentPurple)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await auth.logout();
    user.clearUser();
    if (!context.mounted) return;
    context.go(AppRoutes.welcome);
  }
}
