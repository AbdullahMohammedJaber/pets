import 'package:easy_localization/easy_localization.dart';
import 'package:pets/core/data/response/booking/booking_model.dart';
import 'package:pets/core/data/response/chat/chat_model.dart';
import 'package:pets/core/data/response/notification/notification_model.dart';
import 'package:pets/core/data/response/pet/pet_model.dart';
import 'package:pets/core/data/response/profile/profile_model.dart';
import 'package:pets/core/data/response/provider/provider_model.dart';
import 'package:pets/core/server/result.dart';
import 'package:pets/managment/auth/helper_auth.dart';
import 'package:pets/util/constants/app_assets.dart';

/// In-memory data behind the mock data sources (see `useMockData`). Changes
/// (a new pet, a booking, a sent message) last until the app restarts.
class MockStore {
  MockStore._();

  static final MockStore instance = MockStore._();

  static const _delay = Duration(milliseconds: 600);

  /// A successful [ApiResult] after a short, network-like delay.
  static Future<ApiResult<T>> ok<T>(T data) async {
    await Future.delayed(_delay);
    return ApiResult.success(data, statusCode: 200);
  }

  int _nextId = 100;

  String nextId() => '${_nextId++}';

  // ---------------------------------------------------------------- Pets

  /// The bundled pet kinds as backend pet types; ids start at 1.
  static List<PetTypeModel> get petTypes => [
    for (final type in PetType.values)
      PetTypeModel(
        id: type.index + 1,
        name: type.labelKey.tr(),
        icon: type.image,
      ),
  ];

  late final List<PetModel> pets = [
    PetModel(
      id: '1',
      name: 'Max',
      type: petTypes[PetType.dog.index],
      breed: const PetBreedModel(id: 100, name: 'Golden Retriever'),
      gender: PetGender.male,
      age: '3y,2m',
      weightKg: 12,
      heightCm: 40,
      nutrition: 'Fiber needed',
      image: AppAssets.mockPet,
    ),
    PetModel(
      id: '2',
      name: 'Luna',
      type: petTypes[PetType.cat.index],
      breed: const PetBreedModel(id: 200, name: 'Persian'),
      gender: PetGender.female,
      age: '1y,4m',
      weightKg: 4,
      heightCm: 25,
      nutrition: 'Protein rich',
    ),
  ];

  // ------------------------------------------------- Categories & providers

  List<ServiceCategory> get categories => [
    ServiceCategory(
      id: 'veterinary',
      name: 'home.categories.veterinary'.tr(),
      image: AppAssets.categoryVeterinary,
    ),
    ServiceCategory(
      id: 'grooming',
      name: 'home.categories.grooming'.tr(),
      image: AppAssets.categoryGrooming,
    ),
    ServiceCategory(
      id: 'boarding',
      name: 'home.categories.boarding'.tr(),
      image: AppAssets.categoryBoarding,
    ),
    ServiceCategory(
      id: 'home_service',
      name: 'home.categories.home_service'.tr(),
      image: AppAssets.categoryHomeService,
    ),
    ServiceCategory(
      id: 'dog_walking',
      name: 'home.categories.dog_walking'.tr(),
      image: AppAssets.categoryDogWalking,
    ),
    ServiceCategory(
      id: 'training',
      name: 'home.categories.training'.tr(),
      image: AppAssets.categoryTraining,
    ),
  ];

  static const _about =
      'At PawCare Clinic, we care for your pets like family. From check ups '
      'and vaccinations to grooming and dental care, we’re here to keep them '
      'healthy, comfortable, and happy.';

  static const _team = [
    TeamMember(
      id: '1',
      name: 'Dr.Sara Ahmad',
      bio: _about,
      image: AppAssets.mockDoctor,
    ),
    TeamMember(
      id: '2',
      name: 'Dr.Julia Sam',
      bio: _about,
      image: AppAssets.mockDoctor,
    ),
    TeamMember(
      id: '3',
      name: 'Dr.Omar Khaled',
      bio: _about,
      image: AppAssets.mockDoctor,
    ),
  ];

  static const _branches = [
    Branch(
      id: '1',
      name: 'Downtown Branche',
      address: 'Salem Al Mubarak Street, Salmiya, Kuwait',
      mapImage: AppAssets.mockMap,
      hours: [
        OpeningHours(days: 'Mon-Fri', hours: '9:00 AM - 6:00 PM'),
        OpeningHours(days: 'Sat-Sun', hours: '7:00 AM - 6:00 PM'),
      ],
    ),
    Branch(
      id: '2',
      name: 'Hawalli Branche',
      address: 'Tunis Street, Hawalli, Kuwait',
      mapImage: AppAssets.mockMap,
      hours: [
        OpeningHours(days: 'Mon-Fri', hours: '10:00 AM - 8:00 PM'),
        OpeningHours(days: 'Sat-Sun', hours: '10:00 AM - 4:00 PM'),
      ],
    ),
  ];

  static const _reviews = [
    Review(author: 'Dr.Sara Ahmad', rating: 5, text: _about),
    Review(author: 'Mona Ali', rating: 4, text: _about),
    Review(author: 'Ahmad Saleh', rating: 5, text: _about),
  ];

  ProviderModel _provider({
    required String id,
    required String name,
    required double rating,
    required int reviews,
    required double distance,
    required List<String> categoryIds,
    required List<ProviderService> services,
    List<PetType> pets = PetType.values,
    bool isOpen = true,
  }) {
    return ProviderModel(
      id: id,
      name: name,
      image: AppAssets.mockClinic,
      workingHours: 'Mon – Fri: 9:00 AM – 6:00 PM',
      rating: rating,
      reviewsCount: reviews,
      address: 'Salem Al Mubarak Street, Salmiya, Kuwait',
      distanceKm: distance,
      isOpen: isOpen,
      about: _about,
      gallery: const [
        AppAssets.mockProviderCover,
        AppAssets.mockProviderCover,
        AppAssets.mockProviderCover,
      ],
      petsWelcome: [for (final p in pets) petTypes[p.index]],
      services: services,
      team: _team,
      branches: _branches,
      reviews: _reviews,
      policy: _about,
      categoryIds: categoryIds,
    );
  }

  late final List<ProviderModel> providers = [
    _provider(
      id: 'p1',
      name: 'Pawcare Pet Clinic',
      rating: 4.8,
      reviews: 129,
      distance: 1.2,
      categoryIds: ['veterinary', 'grooming'],
      services: const [
        ProviderService(
          id: '1',
          name: 'Vaccinations',
          type: ServiceType.vaccinations,
          durationMinutes: 15,
          price: 25,
        ),
        ProviderService(
          id: '2',
          name: 'Care & Cleaning',
          type: ServiceType.careCleaning,
          durationMinutes: 10,
          price: 10,
        ),
        ProviderService(
          id: '3',
          name: 'Dental Services',
          type: ServiceType.dental,
          durationMinutes: 30,
          price: 77,
        ),
      ],
    ),
    _provider(
      id: 'p2',
      name: 'Happy Tails Clinic',
      rating: 4.5,
      reviews: 86,
      distance: 2.8,
      categoryIds: ['veterinary', 'home_service'],
      services: const [
        ProviderService(
          id: '4',
          name: 'Veterinary consultations',
          type: ServiceType.vetConsultation,
          durationMinutes: 30,
          price: 40,
        ),
        ProviderService(
          id: '5',
          name: 'Periodic check-ups',
          type: ServiceType.checkups,
          durationMinutes: 20,
          price: 30,
        ),
      ],
    ),
    _provider(
      id: 'p3',
      name: 'Furry Friends Grooming',
      rating: 4.2,
      reviews: 54,
      distance: 0.8,
      categoryIds: ['grooming'],
      pets: const [PetType.dog, PetType.cat, PetType.rabbit],
      services: const [
        ProviderService(
          id: '6',
          name: 'Cutting hair & nails',
          type: ServiceType.hairNails,
          durationMinutes: 45,
          price: 35,
        ),
        ProviderService(
          id: '7',
          name: 'Care & Cleaning',
          type: ServiceType.careCleaning,
          durationMinutes: 30,
          price: 20,
        ),
      ],
    ),
    _provider(
      id: 'p4',
      name: 'Pet Palace Boarding',
      rating: 3.9,
      reviews: 41,
      distance: 5.1,
      isOpen: false,
      categoryIds: ['boarding'],
      services: const [
        ProviderService(
          id: '8',
          name: 'Pet boarding (per night)',
          type: ServiceType.homeCare,
          durationMinutes: 1440,
          price: 15,
        ),
      ],
    ),
    _provider(
      id: 'p5',
      name: 'Walk & Wag',
      rating: 4.6,
      reviews: 73,
      distance: 3.4,
      categoryIds: ['dog_walking', 'home_service'],
      pets: const [PetType.dog],
      services: const [
        ProviderService(
          id: '9',
          name: 'Dog walking',
          type: ServiceType.otherCare,
          durationMinutes: 60,
          price: 12,
        ),
      ],
    ),
    _provider(
      id: 'p6',
      name: 'Paws Academy',
      rating: 4.4,
      reviews: 38,
      distance: 6.0,
      categoryIds: ['training'],
      pets: const [PetType.dog, PetType.cat],
      services: const [
        ProviderService(
          id: '10',
          name: 'Obedience training',
          type: ServiceType.otherCare,
          durationMinutes: 60,
          price: 50,
        ),
      ],
    ),
  ];

  // ------------------------------------------------------------ Bookings

  late final List<BookingModel> bookings = [
    BookingModel(
      id: 'bk1',
      clinicName: 'Pawcare Pet Clinic',
      petName: 'Max',
      branchName: 'Downtown Branche',
      serviceName: 'Vaccinations',
      specialistName: 'Dr.Sara Ahmad',
      appointment: DateTime.now().add(const Duration(days: 3, hours: 2)),
      paymentMethod: PaymentMethod.card,
      total: 25,
    ),
    BookingModel(
      id: 'bk2',
      clinicName: 'Furry Friends Grooming',
      petName: 'Luna',
      branchName: 'Hawalli Branche',
      serviceName: 'Care & Cleaning',
      specialistName: 'Dr.Julia Sam',
      appointment: DateTime.now().subtract(const Duration(days: 12)),
      paymentMethod: PaymentMethod.knet,
      total: 20,
      status: BookingStatus.completed,
    ),
    BookingModel(
      id: 'bk3',
      clinicName: 'Happy Tails Clinic',
      petName: 'Max',
      branchName: 'Downtown Branche',
      serviceName: 'Periodic check-ups',
      specialistName: 'Dr.Omar Khaled',
      appointment: DateTime.now().subtract(const Duration(days: 30)),
      paymentMethod: PaymentMethod.paypal,
      total: 30,
      status: BookingStatus.canceled,
    ),
  ];

  // ----------------------------------------------------- Chats & notices

  late final List<ConversationModel> conversations = [
    for (var i = 0; i < 5; i++)
      ConversationModel(
        id: 'c$i',
        // Pawcare (p1) and Furry Friends (p3) chats continue from their
        // profiles.
        providerProfileId: const ['', '', '', 'p1', 'p3'][i],
        name:
            const [
              'Dr.Julia Sam',
              'Dr.Sara Ahmad',
              'Dr.Omar Khaled',
              'Pawcare Pet Clinic',
              'Furry Friends Grooming',
            ][i],
        avatar: AppAssets.mockDoctor,
        lastMessage: 'Also Avoid giving any new treats & any food changes',
        lastMessageAt: DateTime.now().subtract(Duration(hours: i * 5)),
        unreadCount: i == 0 ? 3 : 0,
      ),
  ];

  final Map<String, List<MessageModel>> messages = {};

  List<MessageModel> messagesOf(String conversationId) => messages.putIfAbsent(
    conversationId,
    () {
      final start = DateTime.now().subtract(const Duration(minutes: 30));
      return [
        MessageModel(
          id: 'm1',
          text: 'Hi, my dog isn\'t feeling well.',
          isMine: true,
          sentAt: start,
          isRead: true,
        ),
        MessageModel(
          id: 'm2',
          text: 'Hello, What symptoms are you seeing?',
          isMine: false,
          sentAt: start.add(const Duration(minutes: 1)),
        ),
        MessageModel(
          id: 'm3',
          text: 'He seems a bit tired and didn’t finish his meal this morning.',
          isMine: true,
          sentAt: start.add(const Duration(minutes: 2)),
          isRead: true,
        ),
        MessageModel(
          id: 'm4',
          text: 'Is he drinking water normally? Any vomiting or fever?',
          isMine: false,
          sentAt: start.add(const Duration(minutes: 3)),
        ),
        MessageModel(
          id: 'm5',
          text: 'He’s drinking fine, no vomiting.',
          isMine: true,
          sentAt: start.add(const Duration(minutes: 4)),
          isRead: true,
        ),
        MessageModel(
          id: 'm6',
          text:
              'That’s a good sign. Keep him resting today and avoid any new '
              'treats or food changes.',
          isMine: false,
          sentAt: start.add(const Duration(minutes: 5)),
        ),
        MessageModel(
          id: 'm7',
          text: 'If he still won’t eat tomorrow, book a check-up and we’ll '
              'take a closer look 🐾',
          isMine: false,
          sentAt: start.add(const Duration(minutes: 5)),
        ),
        MessageModel(
          id: 'm8',
          text: 'Thank you, doctor! I’ll keep an eye on him.',
          isMine: true,
          sentAt: start.add(const Duration(minutes: 6)),
          isRead: true,
        ),
      ];
    },
  );

  late final List<NotificationModel> notifications = [
    for (var i = 0; i < 8; i++)
      NotificationModel(
        id: 'n$i',
        title: 'Dr.Julia Sam',
        body:
            'Neque porro quisquam est qui dolorem ipsum & quia dolor sit amet',
        createdAt: DateTime.now().subtract(Duration(hours: i * 3)),
        isRead: i >= 3,
      ),
  ];

  // ------------------------------------------------------------- Profile

  UserProfile? _profile;

  UserProfile get profile =>
      _profile ??= UserProfile(
        name: HelperAuth.currentUser?.userName ?? 'User Name',
        phone: '+96512345678',
        email: HelperAuth.currentUser?.email ?? 'user@gmail.com',
        avatar: AppAssets.mockUser,
      );

  set profile(UserProfile value) => _profile = value;

  final List<AddressModel> addresses = [
    const AddressModel(
      id: 'a1',
      name: 'Home',
      details: 'Kuwait \\ Kuwait \\ Alshouich',
      isDefault: true,
    ),
    const AddressModel(
      id: 'a2',
      name: 'Work',
      details: 'Kuwait \\ Hawalli \\ Salmiya',
    ),
  ];
}
