import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_app/modules/users/providers/user_provider.dart';
import 'package:flutter_app/router/app_router.dart';
import 'package:flutter_app/utils/api_utils/api_client.dart';
import 'package:flutter_app/utils/res/app_strings.dart';
import 'package:flutter_app/utils/res/app_theme.dart';
import 'package:flutter_app/utils/shared_preferences_utils/share_preferences_utils.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFF0B0B1A),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // SharedPreferences must be ready before any Dio request — the auth
  // interceptor reads the access token synchronously on every call.
  final prefs = await SharedPreferences.getInstance();
  SharedPrefUtil.setInstance(prefs);

  // Eagerly construct the singleton so the Dio interceptors are wired up
  // before the first navigation triggers an API call.
  ApiClient.instance();

  runApp(const LumenApp());
}

class LumenApp extends StatelessWidget {
  const LumenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: MaterialApp.router(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: buildLumenTheme(),
        routerConfig: buildRouter(),
      ),
    );
  }
}
