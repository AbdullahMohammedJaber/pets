import 'package:pets/core/data/datasource/auth/auth_data_source.dart';
import 'package:pets/core/data/datasource/auth/auth_mock_data_source.dart';
import 'package:pets/core/data/datasource/booking/booking_data_source.dart';
import 'package:pets/core/data/datasource/booking/booking_mock_data_source.dart';
import 'package:pets/core/data/datasource/chat/chat_data_source.dart';
import 'package:pets/core/data/datasource/chat/chat_mock_data_source.dart';
import 'package:pets/core/data/datasource/notification/notification_data_source.dart';
import 'package:pets/core/data/datasource/notification/notification_mock_data_source.dart';
import 'package:pets/core/data/datasource/pets/pets_data_source.dart';
import 'package:pets/core/data/datasource/pets/pets_mock_data_source.dart';
import 'package:pets/core/data/datasource/profile/profile_data_source.dart';
import 'package:pets/core/data/datasource/profile/profile_mock_data_source.dart';
import 'package:pets/core/data/datasource/provider/provider_data_source.dart';
import 'package:pets/core/data/datasource/provider/provider_mock_data_source.dart';
import 'package:pets/core/data/repo/auth/auth_repo.dart';
import 'package:pets/core/data/repo/booking/booking_repo.dart';
import 'package:pets/core/data/repo/chat/chat_repo.dart';
import 'package:pets/core/data/repo/notification/notification_repo.dart';
import 'package:pets/core/data/repo/pets/pets_repo.dart';
import 'package:pets/core/data/repo/profile/profile_repo.dart';
import 'package:pets/core/data/repo/provider/provider_repo.dart';
import 'package:pets/core/domain/usecase/app_use_cases.dart';
import 'package:pets/core/domain/usecase/auth/auth_use_case.dart';
import 'package:pets/core/server/dio_helper.dart';
import 'package:pets/core/server/servise.dart';

/// Builds every use case with its repo and data source, e.g.
///
/// ```dart
/// final authUseCase = AuthUseCase(
///   AuthRepoImpl(AuthDataSourceImpl(DioClient())),
/// );
/// ```
///
/// While [useMockData] is on, the mock data sources are used instead (auth,
/// notifications, pets, profile and bookings have their own switches).
/// Cubits read their use case from here: `UserCaseState().authUseCase`.
class UserCaseState {
  static final UserCaseState _instance = UserCaseState._();

  factory UserCaseState() => _instance;

  UserCaseState._();

  final _client = DioClient();

  late final authUseCase = AuthUseCase(
    AuthRepoImpl(
      useMockAuth ? AuthMockDataSource() : AuthDataSourceImpl(_client),
    ),
  );

  late final petsUseCase = PetsUseCase(
    PetsRepoImpl(
      useMockPets ? PetsMockDataSource() : PetsDataSourceImpl(_client),
    ),
  );

  late final providerUseCase = ProviderUseCase(
    ProviderRepoImpl(
      useMockProviders
          ? ProviderMockDataSource()
          : ProviderDataSourceImpl(_client),
    ),
  );

  late final bookingUseCase = BookingUseCase(
    BookingRepoImpl(
      useMockBookings
          ? BookingMockDataSource()
          : BookingDataSourceImpl(_client),
    ),
  );

  late final chatUseCase = ChatUseCase(
    ChatRepoImpl(
      useMockChat ? ChatMockDataSource() : ChatDataSourceImpl(_client),
    ),
  );

  late final notificationUseCase = NotificationUseCase(
    NotificationRepoImpl(
      useMockNotifications
          ? NotificationMockDataSource()
          : NotificationDataSourceImpl(_client),
    ),
  );

  late final profileUseCase = ProfileUseCase(
    ProfileRepoImpl(
      useMockProfile ? ProfileMockDataSource() : ProfileDataSourceImpl(_client),
    ),
  );
}
