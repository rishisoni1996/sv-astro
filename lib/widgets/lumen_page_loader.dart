import 'package:flutter/material.dart';
import 'package:flutter_app/utils/res/app_colors.dart';

/// Translucent full-screen loader. Stack on top of any screen body and gate
/// visibility on the provider's `isLoading` flag.
class LumenPageLoader extends StatelessWidget {
  final bool visible;
  final String? label;

  const LumenPageLoader({
    super.key,
    this.visible = true,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();
    return Positioned.fill(
      child: AbsorbPointer(
        child: Container(
          color: AppColors.bgDeep.withValues(alpha: 0.6),
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 44,
                height: 44,
                child: CircularProgressIndicator(
                  strokeWidth: 2.6,
                  valueColor:
                      AlwaysStoppedAnimation<Color>(AppColors.accentPurple),
                ),
              ),
              if (label != null) ...[
                const SizedBox(height: 14),
                Text(
                  label!,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
