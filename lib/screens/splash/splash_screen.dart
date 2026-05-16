import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_app/modules/users/providers/user_provider.dart';
import 'package:flutter_app/router/app_router.dart';
import 'package:flutter_app/utils/res/app_colors.dart';
import 'package:flutter_app/utils/res/app_strings.dart';
import 'package:flutter_app/utils/shared_preferences_utils/share_preferences_utils.dart';
import 'package:flutter_app/widgets/lumen_moon_glyph.dart';
import 'package:flutter_app/widgets/lumen_starfield.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _barController;

  @override
  void initState() {
    super.initState();
    _barController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..forward();
    // Run animation and gating in parallel; whichever finishes first waits.
    // Defer to post-frame so provider notifications from fetchMe() don't
    // fire during the first build.
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    final animation = Future.delayed(const Duration(milliseconds: 1800));
    final route = await _resolveRoute();
    await animation;
    if (!mounted) return;
    context.go(route);
  }

  Future<String> _resolveRoute() async {
    final loggedIn =
        SharedPrefUtil.getBool(SharedPrefEnum.IS_LOGGED_IN) ?? false;
    final accessToken = SharedPrefUtil.getString(SharedPrefEnum.USER_TOKEN);

    if (!loggedIn || accessToken == null || accessToken.isEmpty) {
      return AppRoutes.welcome;
    }

    // Hydrate user. If the access token is expired, the Dio interceptor will
    // silently rotate via /auth/refresh and retry. If refresh also fails,
    // the interceptor surfaces the session-expired dialog and routes to
    // /welcome on its own — in that case fetchMe() returns false and we
    // fall back to /welcome too.
    final ok = await context.read<UserProvider>().fetchMe();
    if (!mounted) return AppRoutes.welcome;
    return ok ? AppRoutes.homeToday : AppRoutes.welcome;
  }

  @override
  void dispose() {
    _barController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      body: Stack(
        children: [
          const Positioned.fill(child: LumenStarfield(starCount: 80)),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LumenMoonGlyph(size: 84),
                const SizedBox(height: 28),
                Text(
                  AppStrings.appName,
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge
                      ?.copyWith(fontSize: 52),
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.tagline,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: 160,
                  height: 3,
                  child: AnimatedBuilder(
                    animation: _barController,
                    builder: (_, __) => Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.bgBorder,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        FractionallySizedBox(
                          widthFactor: _barController.value,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: AppColors.moonGradient,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
