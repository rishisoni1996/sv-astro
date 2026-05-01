import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app/modules/auth/models/auth_response.dart';
import 'package:flutter_app/utils/api_utils/api_config.dart';
import 'package:flutter_app/utils/api_utils/base_response.dart';
import 'package:flutter_app/utils/deep_link_handler.dart';
import 'package:flutter_app/utils/shared_preferences_utils/share_preferences_utils.dart';
import 'package:go_router/go_router.dart';

/// Lumen backend endpoint catalog. Endpoints are relative to [ApiConfig.baseUrl].
class ApiConsts {
  ApiConsts._();

  // Auth
  static const String authRegisterAPI = "/auth/register";
  static const String authLoginEmailAPI = "/auth/login/email";
  static const String authGoogleAPI = "/auth/google";
  static const String authAppleAPI = "/auth/apple";
  static const String authRefreshAPI = "/auth/refresh";
  static const String authLogoutAPI = "/auth/logout";
  static const String authDeleteMeAPI = "/auth/me";

  // Users
  static const String usersMeAPI = "/users/me";
  static const String usersBirthChartAPI = "/users/me/birth-chart";
  static String usersOnboardingAPI(int step) => "/users/me/onboarding/$step";

  // Dreams
  static const String dreamsAPI = "/dreams";
  static String dreamByIdAPI(String id) => "/dreams/$id";

  // Interpretations
  static String dreamInterpretationAPI(String dreamId) =>
      "/dreams/$dreamId/interpretation";

  // Patterns
  static const String patternsAPI = "/patterns";
  static const String patternsSymbolsAPI = "/patterns/symbols";

  // Readings (tarot)
  static const String readingsAPI = "/readings";
  static const String readingsDailyAPI = "/readings/daily";
  static const String readingsPullAPI = "/readings/pull";
  static String readingSaveAPI(String id) => "/readings/$id/save";
  static String readingByIdAPI(String id) => "/readings/$id";

  // Guidance
  static const String guidanceDailyAPI = "/guidance/daily";
  static const String guidanceSignRevealsAPI = "/guidance/sign-reveals";
  static const String guidanceSignRevealsRegenerateAPI =
      "/guidance/sign-reveals/regenerate";

  // Subscriptions
  static const String subscriptionsPlansAPI = "/subscriptions/plans";
  static const String subscriptionsMeAPI = "/subscriptions/me";
  static const String subscriptionsValidateAPI = "/subscriptions/validate";
  static const String subscriptionsRestoreAPI = "/subscriptions/restore";
}

class ApiClient {
  static ApiClient? _instance;
  static late Dio dio;
  static bool _isRefreshing = false;

  static ApiClient instance() {
    if (_instance == null) {
      _instance = ApiClient();
      dio = Dio(
        BaseOptions(
          baseUrl: ApiConfig.baseUrl,
          connectTimeout:
              const Duration(seconds: ApiConfig.connectionTimeoutSeconds),
          headers: {
            "Accept": "application/json",
            "Content-Type": "application/json",
          },
        ),
      );
      setInterceptor();
    }
    return _instance!;
  }

  static setInterceptor() {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _requestInterceptor,
        onResponse: _responseInterceptor,
        onError: (DioException error, ErrorInterceptorHandler handler) async {
          final req = error.requestOptions;
          final method = req.method;
          final endpoint = req.path;
          final status = error.response?.statusCode;

          String payload = '';
          if (req.data != null) {
            try {
              payload = jsonEncode(req.data);
            } catch (_) {
              payload = req.data.toString();
            }
          }
          if (req.queryParameters.isNotEmpty) {
            try {
              final qp = jsonEncode(req.queryParameters);
              payload = payload.isEmpty ? 'query=$qp' : '$payload  query=$qp';
            } catch (_) {}
          }

          debugPrint("✗ $method $endpoint  [${status ?? 'no-status'}]");
          if (payload.isNotEmpty) debugPrint("  Payload: $payload");
          if (error.response?.data != null) {
            try {
              debugPrint("  Response: ${jsonEncode(error.response!.data)}");
            } catch (e) {
              debugPrint("  Response: [Error encoding: $e]");
            }
          } else if (error.message != null) {
            debugPrint("  Error: ${error.message}");
          }

          if (error.response?.statusCode == 401) {
            // Public auth endpoints — a 401 here means "wrong credentials" or
            // "invalid token", not "session expired". Let the caller handle it.
            const publicAuthPaths = {
              ApiConsts.authRegisterAPI,
              ApiConsts.authLoginEmailAPI,
              ApiConsts.authGoogleAPI,
              ApiConsts.authAppleAPI,
            };
            if (publicAuthPaths.contains(error.requestOptions.path)) {
              return handler.next(error);
            }

            // Refresh endpoint itself returning 401 → real session expiry.
            if (error.requestOptions.path == ApiConsts.authRefreshAPI) {
              _handleSessionExpired();
              return handler.next(error);
            }

            // No stored access token = caller wasn't authenticated to begin
            // with. Don't trigger session-expired; just surface the error.
            final storedToken =
                SharedPrefUtil.getString(SharedPrefEnum.USER_TOKEN);
            if (storedToken == null || storedToken.isEmpty) {
              return handler.next(error);
            }

            // Authenticated request → try silent token refresh and retry.
            final refreshed = await _refreshToken();
            if (refreshed) {
              try {
                final newToken = SharedPrefUtil.getString(
                  SharedPrefEnum.USER_TOKEN,
                );
                error.requestOptions.headers["Authorization"] =
                    "Bearer $newToken";
                final response = await dio.fetch(error.requestOptions);
                return handler.resolve(response);
              } catch (retryError) {
                _handleSessionExpired();
                return handler.next(error);
              }
            } else {
              _handleSessionExpired();
            }
          }
          return handler.next(error);
        },
      ),
    );
  }

  /// Refresh the access token using the stored refresh token.
  ///
  /// Per the Lumen API: POST `/auth/refresh` with body `{ "refreshToken": "..." }`
  /// and **no** Authorization header. Returns a fresh [AuthResponse] (the old
  /// refresh token is now invalid — this is single-use rotation).
  static Future<bool> _refreshToken() async {
    if (_isRefreshing) return false;
    _isRefreshing = true;

    try {
      final refreshToken = SharedPrefUtil.getString(
        SharedPrefEnum.REFRESH_TOKEN,
      );

      if (refreshToken == null || refreshToken.isEmpty) {
        _isRefreshing = false;
        return false;
      }

      // Separate Dio instance to avoid running our auth/refresh interceptor on
      // the refresh call itself (would cause loops on 401).
      final refreshDio = Dio(
        BaseOptions(
          baseUrl: ApiConfig.baseUrl,
          connectTimeout:
              const Duration(seconds: ApiConfig.connectionTimeoutSeconds),
          headers: {
            "Accept": "application/json",
            "Content-Type": "application/json",
          },
        ),
      );

      log("------------------------------------------------------------>");
      log("Attempting token refresh", name: "TOKEN_REFRESH");
      log("------------------------------------------------------------>");

      final response = await refreshDio.post(
        ApiConsts.authRefreshAPI,
        data: {'refreshToken': refreshToken},
      );

      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        final body = response.data as Map<String, dynamic>;
        final dataNode = body['data'] is Map<String, dynamic>
            ? body['data'] as Map<String, dynamic>
            : body;
        final auth = AuthResponse.fromJson(dataNode);

        await SharedPrefUtil.save(SharedPrefEnum.USER_TOKEN, auth.accessToken);
        await SharedPrefUtil.save(
          SharedPrefEnum.REFRESH_TOKEN,
          auth.refreshToken,
        );
        await SharedPrefUtil.save(
          SharedPrefEnum.TOKEN_EXPIRES,
          auth.tokenExpires.toString(),
        );

        log("Token refresh successful", name: "TOKEN_REFRESH");
        _isRefreshing = false;
        return true;
      }

      _isRefreshing = false;
      return false;
    } catch (e) {
      log("Token refresh failed: $e", name: "TOKEN_REFRESH");
      _isRefreshing = false;
      return false;
    }
  }

  static _responseInterceptor(
    Response response,
    ResponseInterceptorHandler handler,
  ) {
    final req = response.requestOptions;
    final method = req.method;
    final endpoint = req.path;
    final status = response.statusCode;

    String payload = '';
    if (req.data != null) {
      try {
        payload = jsonEncode(req.data);
      } catch (_) {
        payload = req.data.toString();
      }
    }
    if (req.queryParameters.isNotEmpty) {
      try {
        final qp = jsonEncode(req.queryParameters);
        payload = payload.isEmpty ? 'query=$qp' : '$payload  query=$qp';
      } catch (_) {}
    }

    debugPrint("→ $method $endpoint  [$status]");
    if (payload.isNotEmpty) debugPrint("  Payload: $payload");
    try {
      debugPrint("  Response: ${jsonEncode(response.data)}");
    } catch (e) {
      debugPrint("  Response: [Error encoding: $e]");
    }

    return handler.next(response);
  }

  static _requestInterceptor(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    String? authToken = SharedPrefUtil.getString(SharedPrefEnum.USER_TOKEN);
    if (authToken != null && authToken.isNotEmpty) {
      options.headers["Authorization"] = "Bearer $authToken";
    }

    log("|___________________________________________________________|");
    log("|___________________________________________________________|");
    log(options.path, name: options.method);
    log(jsonEncode(options.headers), name: "HEADER");
    if (options.data != null) {
      log(jsonEncode(options.data), name: "DATA");
    }
    if (options.queryParameters.isNotEmpty) {
      log(jsonEncode(options.queryParameters), name: "PARAMS");
    }
    log("------------------------------------------------------------>");
    return handler.next(options);
  }

  /// Build a [BaseResponse] that surfaces a Lumen-shaped error envelope.
  ///
  /// The backend returns:
  /// ```
  /// { "statusCode": 422, "message": "...", "error": { "message": [...], "error": "...", "statusCode": 422 } }
  /// ```
  /// where `error.message` may be a `List<String>` (validator failures),
  /// a single string, or absent. We prefer the most specific available value:
  /// 1. `error.message` joined with `\n` (validator array)
  /// 2. `error.message` as string
  /// 3. `error` as string
  /// 4. top-level `message`
  /// 5. fallback "Request failed"
  static BaseResponse<T> _errorResponse<T>(DioException error) {
    final raw = error.response?.data;
    String message = "Request failed";
    Map<String, dynamic>? errorMap;

    if (raw is Map<String, dynamic>) {
      final inner = raw["error"];
      if (inner is Map<String, dynamic>) {
        errorMap = inner;
        final innerMsg = inner["message"];
        if (innerMsg is List && innerMsg.isNotEmpty) {
          message = innerMsg.map((e) => e.toString()).join("\n");
        } else if (innerMsg is String && innerMsg.isNotEmpty) {
          message = innerMsg;
        } else if (raw["message"] is String &&
            (raw["message"] as String).isNotEmpty) {
          message = raw["message"] as String;
        }
      } else if (inner is String && inner.isNotEmpty) {
        message = inner;
      } else if (raw["message"] is String &&
          (raw["message"] as String).isNotEmpty) {
        message = raw["message"] as String;
      }
    } else if (error.message != null && error.message!.isNotEmpty) {
      message = error.message!;
    }

    return BaseResponse<T>(
      statusCode: error.response?.statusCode ?? 500,
      message: message,
      errors: errorMap,
    );
  }

  Future<BaseResponse<T>?> get<T>(
    String api, {
    Map<String, dynamic>? queryParams,
    Map<String, dynamic>? data,
    T Function(Map<String, dynamic>)? mapper,
    T Function(List<dynamic>)? listMapper,
  }) async {
    try {
      Response response = await dio.get(
        api,
        queryParameters: queryParams,
        data: data,
      );
      if (mapper == null && listMapper == null) {
        return BaseResponse(
          statusCode: response.statusCode ?? 500,
          message: _successMessage(response.data),
          data: response.data as T?,
        );
      }
      return BaseResponse.fromDioResponse(
        response,
        mapper: mapper,
        listMapper: listMapper,
      );
    } on DioException catch (error) {
      return _errorResponse<T>(error);
    }
  }

  Future<BaseResponse<T>?> post<T>(
    String api,
    Map<String, dynamic> body, {
    T Function(Map<String, dynamic>)? mapper,
    T Function(List<dynamic>)? listMapper,
  }) async {
    try {
      Response response = await dio.post(api, data: body);
      if (mapper == null && listMapper == null) {
        return BaseResponse(
          statusCode: response.statusCode ?? 500,
          message: _successMessage(response.data),
          data: response.data as T?,
        );
      }
      return BaseResponse.fromDioResponse(
        response,
        mapper: mapper,
        listMapper: listMapper,
      );
    } on DioException catch (error) {
      return _errorResponse<T>(error);
    }
  }

  Future<BaseResponse<T>?> put<T>(
    String api,
    Map<String, dynamic> body, {
    T Function(Map<String, dynamic>)? mapper,
    T Function(List<dynamic>)? listMapper,
  }) async {
    try {
      Response response = await dio.put(api, data: body);
      if (mapper == null && listMapper == null) {
        return BaseResponse(
          statusCode: response.statusCode ?? 500,
          message: _successMessage(response.data),
          data: response.data as T?,
        );
      }
      return BaseResponse.fromDioResponse(
        response,
        mapper: mapper,
        listMapper: listMapper,
      );
    } on DioException catch (error) {
      return _errorResponse<T>(error);
    }
  }

  Future<BaseResponse<T>?> patch<T>(
    String api,
    Map<String, dynamic> body, {
    T Function(Map<String, dynamic>)? mapper,
    T Function(List<dynamic>)? listMapper,
  }) async {
    try {
      Response response = await dio.patch(api, data: body);
      if (mapper == null && listMapper == null) {
        return BaseResponse(
          statusCode: response.statusCode ?? 500,
          message: _successMessage(response.data),
          data: response.data as T?,
        );
      }
      return BaseResponse.fromDioResponse(
        response,
        mapper: mapper,
        listMapper: listMapper,
      );
    } on DioException catch (error) {
      return _errorResponse<T>(error);
    }
  }

  Future<BaseResponse<T>?> delete<T>(
    String api, {
    Map<String, dynamic>? body,
    T Function(Map<String, dynamic>)? mapper,
    T Function(List<dynamic>)? listMapper,
  }) async {
    try {
      Response response = await dio.delete(api, data: body);
      if (mapper == null && listMapper == null) {
        return BaseResponse(
          statusCode: response.statusCode ?? 500,
          message: _successMessage(response.data),
          data: response.data as T?,
        );
      }
      return BaseResponse.fromDioResponse(
        response,
        mapper: mapper,
        listMapper: listMapper,
      );
    } on DioException catch (error) {
      return _errorResponse<T>(error);
    }
  }

  static String _successMessage(dynamic data) {
    if (data is Map<String, dynamic> && data["message"] is String) {
      return data["message"] as String;
    }
    return "Success";
  }

  /// Handle session expired (401 + failed refresh).
  /// Clears session and surfaces a dialog that returns the user to /welcome.
  static void _handleSessionExpired() async {
    final context = navigatorKey.currentContext;
    if (context == null) return;

    await SharedPrefUtil.save(SharedPrefEnum.IS_LOGGED_IN, false);
    await SharedPrefUtil.remove(SharedPrefEnum.USER_TOKEN);
    await SharedPrefUtil.remove(SharedPrefEnum.REFRESH_TOKEN);
    await SharedPrefUtil.remove(SharedPrefEnum.TOKEN_EXPIRES);
    await SharedPrefUtil.remove(SharedPrefEnum.USER_DATA);

    if (!context.mounted) return;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Session expired'),
          content: const Text('Your session has ended. Please log in again.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                final ctx = navigatorKey.currentContext;
                if (ctx != null && ctx.mounted) {
                  ctx.go('/welcome');
                }
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}
