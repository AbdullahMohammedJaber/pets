import 'package:pets/managment/auth/helper_auth.dart';

class ApiHeaders {
  static Map<String, String> get headers => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    ...requestHeaders,
  };

  /// Headers that can change while the app runs (session token).
  /// `DioClient` re-applies these on every request. The app is English only.
  static Map<String, String> get requestHeaders {
    const lang = 'en';
    final token = HelperAuth.accessToken;
    return {
      'Accept-Language': lang,
      'lang': lang,
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }
}
