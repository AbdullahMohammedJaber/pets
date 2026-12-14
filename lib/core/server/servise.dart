bool testMode = false;

/// Store screenshots: every feature answers from the mock data, so the
/// screens are full of realistic content. Only via
/// `flutter run --dart-define=STORE_DEMO=true`; never in store builds.
const bool storeDemo = bool.fromEnvironment('STORE_DEMO');

/// Features not wired to the backend yet answer with local mock data. Set to
/// false once every data source talks to the real API.
bool useMockData = true;

/// Features already wired to the real API, whatever [useMockData] says.
bool useMockAuth = storeDemo;
bool useMockNotifications = storeDemo;
bool useMockPets = storeDemo;

/// Profile, addresses and complaints are live; terms still answer from mock
/// data inside `ProfileDataSourceImpl` (the backend has no endpoint yet).
bool useMockProfile = storeDemo;

/// Bookings are live; new ones still need real provider / branch / service /
/// team member ids, which only arrive once providers are wired.
bool useMockBookings = storeDemo;

/// Home's service categories, cities, provider search and clinic details.
bool useMockProviders = storeDemo;

/// Conversations (keyed by conversation id), history and sending (REST),
/// plus the chat and notification SignalR hubs.
bool useMockChat = storeDemo;

/// Endpoints of the Pets backend. Paths are relative to [domain]. Paths
/// containing `{param}` should be built with [ApiService.path].
class ApiService {
  ApiService._();
  static String url = 'https://api.petly.online';
  static String domain =
      testMode
          ? "https://api.petly.online/api/"
          : "https://api.petly.online/api/";

  /// A file path from the backend (`/uploads/...`) as a full URL.
  static String? fileUrl(dynamic value) {
    final path = value == null ? '' : '$value'.trim();
    if (path.isEmpty) return null;
    if (path.startsWith('http')) return path;
    return '$url${path.startsWith('/') ? '' : '/'}$path';
  }

  /// Replaces `{key}` placeholders, e.g.
  /// `ApiService.path(ApiService.someDetails, {'id': 5})`.
  static String path(String endpoint, Map<String, Object> params) {
    var result = endpoint;
    params.forEach((key, value) {
      result = result.replaceAll('{$key}', Uri.encodeComponent('$value'));
    });
    return result;
  }

  // Auth
  static String login = "Auth/login";
  static String register = "Auth/register-customer";
  // The backend has no refresh endpoint yet: a 401 ends the session.
  static String refreshToken = "Auth/refresh-token";

  /// `?email=`; sends the code for both sign up and password reset.
  static String resendOtp = "Auth/resend-otp";
  static String verifyOtp = "Auth/verify-email-otp";
  static String resetPassword = "Auth/reset-password";
  static String changePassword = "Auth/change-password";

  /// DELETE with `{password}`: permanently deletes the signed-in account.
  static String deleteAccount = "Auth/delete-account";
  static String updateFcmToken = "Auth/update-fcm-token";

  // Pets (multipart form: Name, PetTypeId, PetBreedId, Gender, ..., Image)
  static String pets = "Customer/pets";
  static String petDetails = "Customer/pets/{id}";
  // Lookups for the pet form. Only served under Admin for now.
  static String petTypes = "Admin/pet-types";
  static String petBreeds = "Admin/pet-types/{id}/breeds";

  /// `?PageNumber=&PageSize=&IsActive=`. Only served under Admin for now.
  static String categories = "Admin/service-categories";

  /// `data: [{id, nameAr, nameEn}]`, not paged. Only served under Admin.
  static String cities = "Admin/cities";

  // Providers (clinics)
  /// `?Search=&ServiceCategoryId=&PetTypeId=&CityId=&MinPrice=&MaxPrice=
  /// &SelectedDate=&SelectedTime=&SortBy=&SortDirection=&PageNumber=&PageSize=`.
  static String search = "Home/search";
  static String providerDetails = "Home/clinic-details/{id}";

  // TODO: confirm the endpoints below with the backend.

  // Bookings (`bookingDate` "yyyy-MM-dd", `startTime` "HH:mm")
  /// GET `?PageNumber=&PageSize=`, or POST `CreateBookingDto`.
  static String bookings = "customer/bookings";
  static String bookingDetails = "customer/bookings/{id}";
  static String cancelBooking = "customer/bookings/{id}/cancel";
  static String rescheduleBooking = "customer/bookings/{id}/reschedule";

  /// `?BranchId=&ServiceId=&TeamMemberId=&Date=`.
  static String availableTimes = "customer/bookings/available-times";

  // Payments
  /// POST (empty body); answers with the gateway page opened in a web view.
  static String initiatePayment = "Payments/initiate/{bookingId}";

  /// Where the gateway sends the web view back (`?paymentId=&bookingId=`);
  /// reaching it ends the payment page.
  static String paymentCallback = "Payments/callback";

  // Chat, keyed by conversation id. Opening the history marks the received
  // messages read (there's no read endpoint).
  /// `?PageNumber=&PageSize=&Search=`.
  static String conversations = "Chat/conversations";

  /// POST `StartConversationDto` `{providerProfileId, messageText,
  /// attachmentUrl?}`: the first message to a clinic.
  static String startConversation = "Chat/conversations/start";

  /// `?PageNumber=&PageSize=`.
  static String chatHistory = "Chat/history/{id}";

  /// POST `SendMessageDto` `{conversationId, messageText, attachmentUrl?}`.
  static String sendMessage = "Chat";

  // SignalR hubs (JWT passed as `access_token`).
  static String get chatHub => '$url/hubs/chat';
  static String get notificationsHub => '$url/hubs/notifications';

  // Notifications

  /// `?PageNumber=&PageSize=`.
  static String notifications = "notifications";
  static String readNotification = "notifications/{id}/read";
  static String unreadNotifications = "notifications/unread-count";

  // Profile
  /// GET, or PUT as a form: FullName, Email, PhoneNumber, Avatar (file).
  static String profile = "Customer/profile";
  static String addresses = "Customer/addresses";
  static String addressDetails = "Customer/addresses/{id}";
  static String defaultAddress = "Customer/addresses/{id}/set-default";

  /// Form: Text, Image (optional file).
  static String complaints = "Customer/complaints";
  static String terms = "Settings/terms";
}
