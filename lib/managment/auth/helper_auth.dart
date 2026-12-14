import 'package:pets/core/data/response/auth/auth_response.dart';
import 'package:pets/util/storge/storge.dart';
import 'package:pets/util/storge/storge_key.dart';

/// Session persistence for the signed-in user, backed by [AppStorage].
class HelperAuth {
  HelperAuth._();

  static bool get isLoggedIn =>
      AppStorage.read<bool>(StorageKeys.isLoggedIn) ?? false;

  /// Browsing without an account ("Continue as guest"): the main shell is
  /// open but nothing tied to a user (pets, bookings, chat...) is loaded.
  static bool get isGuest => !isLoggedIn;

  static String? get accessToken =>
      AppStorage.read<String>(StorageKeys.accessToken);

  static String? get refreshToken =>
      AppStorage.read<String>(StorageKeys.refreshToken);

  /// Raw `data` of the last login response.
  static Map<String, dynamic>? get userData {
    final data = AppStorage.read(StorageKeys.userData);
    return data is Map ? Map<String, dynamic>.from(data) : null;
  }

  /// The signed-in user, rebuilt from the persisted login `data`.
  static AuthResponse? get currentUser {
    final data = userData;
    return data == null ? null : AuthResponse.fromJson(data);
  }

  static Future<void> saveSession(AuthResponse auth) async {
    await AppStorage.write(StorageKeys.accessToken, auth.accessToken);
    await AppStorage.write(StorageKeys.refreshToken, auth.refreshToken);
    await AppStorage.write(StorageKeys.userData, auth.raw);
    await AppStorage.write(StorageKeys.isLoggedIn, true);
  }

  /// Stores the tokens returned by `Auth/refresh-token`. A missing refresh
  /// token keeps the current one (some backends don't rotate it).
  static Future<void> updateTokens(AuthResponse auth) async {
    await AppStorage.write(StorageKeys.accessToken, auth.accessToken);
    if (auth.refreshToken != null && auth.refreshToken!.isNotEmpty) {
      await AppStorage.write(StorageKeys.refreshToken, auth.refreshToken);
    }
  }

  static bool get onboardingSeen =>
      AppStorage.read<bool>(StorageKeys.onboardingSeen) ?? false;

  static Future<void> setOnboardingSeen() =>
      AppStorage.write(StorageKeys.onboardingSeen, true);

  /// Whether the session should survive an app restart ("Remember me").
  static bool get rememberMe =>
      AppStorage.read<bool>(StorageKeys.rememberMe) ?? false;

  static Future<void> setRememberMe(bool value) =>
      AppStorage.write(StorageKeys.rememberMe, value);

  static Future<void> logout() async {
    await AppStorage.remove(StorageKeys.isLoggedIn);
    await AppStorage.remove(StorageKeys.userData);
    await AppStorage.remove(StorageKeys.accessToken);
    await AppStorage.remove(StorageKeys.refreshToken);
  }
}
