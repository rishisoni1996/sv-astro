import 'package:flutter/material.dart';

/// Global navigator key, attached to [GoRouter] in `app_router.dart`.
/// Used by [ApiClient] to surface session-expired dialogs from interceptor
/// callbacks where no [BuildContext] is in scope.
final GlobalKey<NavigatorState> navigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');

class DeepLinkHandler {
  DeepLinkHandler._();
}
