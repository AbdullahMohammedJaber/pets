/// `name@domain.tld`: letters, digits and `._%+-` before the `@`, dotted
/// domain labels after it, and a top-level domain of 2+ letters.
final _emailPattern = RegExp(
  r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}$',
);

bool isValidEmail(String value) => _emailPattern.hasMatch(value.trim());

/// `user@gmail.com` → `us***@gmail.com`, for "a code was sent to …".
String maskEmail(String email) {
  final at = email.indexOf('@');
  if (at <= 0) return email;
  final name = email.substring(0, at);
  final visible =
      name.length <= 2 ? name.substring(0, 1) : name.substring(0, 2);
  return '$visible***${email.substring(at)}';
}
