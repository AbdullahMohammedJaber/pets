import 'package:equatable/equatable.dart';
import 'package:pets/core/data/response/pet/pet_model.dart';
import 'package:pets/core/server/servise.dart';
import 'package:pets/util/constants/app_assets.dart';

/// Kinds of services providers offer, with their illustration (Filters'
/// "Service Type", a provider's "Our Services").
enum ServiceType {
  vetConsultation(AppAssets.serviceVet),
  checkups(AppAssets.serviceCheckups),
  vaccinations(AppAssets.serviceVaccinations),
  careCleaning(AppAssets.serviceCareCleaning),
  hairNails(AppAssets.serviceHairNails),
  dental(AppAssets.serviceDental),
  homeCare(AppAssets.serviceHomeCare),
  otherCare(AppAssets.serviceOtherCare);

  final String icon;

  const ServiceType(this.icon);

  String get labelKey => 'filters.service_types.$name';

  static ServiceType fromName(String? value) => values.firstWhere(
    (t) => t.name == value,
    orElse: () => ServiceType.otherCare,
  );
}

/// A service category on Home ("Veterinary", "Grooming"...). [image] is an
/// asset or URL.
class ServiceCategory extends Equatable {
  final String id;
  final String name;
  final String image;

  const ServiceCategory({
    required this.id,
    required this.name,
    required this.image,
  });

  factory ServiceCategory.fromJson(Map<String, dynamic> json) =>
      ServiceCategory(
        id: '${json['id']}',
        name: '${json['name'] ?? ''}',
        image:
            ApiService.fileUrl(
              json['iconUrl'] ?? json['icon'] ?? json['image'],
            ) ??
            '',
      );

  @override
  List<Object?> get props => [id, name, image];
}

/// The first non-null of [keys] in [json].
dynamic _pick(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    if (json[key] != null) return json[key];
  }
  return null;
}

String _text(Map<String, dynamic> json, List<String> keys) =>
    '${_pick(json, keys) ?? ''}';

double _number(Map<String, dynamic> json, List<String> keys) {
  final v = _pick(json, keys);
  return v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
}

double? _coordinate(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}');

/// A bookable service of a provider ("Vaccinations · 15 Mins · $25").
/// [image] is the backend's picture; without one the [type] illustration is
/// shown.
class ProviderService extends Equatable {
  final String id;
  final String name;
  final ServiceType type;
  final int durationMinutes;
  final double price;
  final String image;

  const ProviderService({
    required this.id,
    required this.name,
    required this.type,
    required this.durationMinutes,
    required this.price,
    this.image = '',
  });

  /// clinic-details' `{serviceId, title, iconUrl, price, durationMinutes}`.
  factory ProviderService.fromJson(Map<String, dynamic> json) =>
      ProviderService(
        id: _text(json, ['serviceId', 'id']),
        name: _text(json, ['title', 'name', 'serviceName']),
        type: ServiceType.fromName(_pick(json, ['type'])?.toString()),
        durationMinutes: _number(json, ['durationMinutes', 'duration']).toInt(),
        price: _number(json, ['price']),
        image:
            ApiService.fileUrl(_pick(json, ['imageUrl', 'image', 'iconUrl'])) ??
            '',
      );

  @override
  List<Object?> get props => [id, name, type, durationMinutes, price, image];
}

class TeamMember extends Equatable {
  final String id;
  final String name;
  final String bio;
  final String image;

  const TeamMember({
    required this.id,
    required this.name,
    required this.bio,
    required this.image,
  });

  /// clinic-details' `{specialistId, name, avatarUrl, description}`; the
  /// id is what bookings send as `teamMemberId`.
  factory TeamMember.fromJson(Map<String, dynamic> json) {
    final specialization = _text(json, ['specialization']);
    final description = _text(json, ['description', 'bio']);
    return TeamMember(
      id: _text(json, ['specialistId', 'teamMemberId', 'memberId', 'id']),
      name: _text(json, ['name', 'fullName']),
      bio: [specialization, description].where((t) => t.isNotEmpty).join('\n'),
      image:
          ApiService.fileUrl(
            _pick(json, ['avatarUrl', 'avatar', 'imageUrl', 'image']),
          ) ??
          '',
    );
  }

  @override
  List<Object?> get props => [id, name, bio, image];
}

/// Opening hours line, e.g. "Mon-Fri · 9:00 AM - 6:00 PM".
class OpeningHours extends Equatable {
  final String days;
  final String hours;

  const OpeningHours({required this.days, required this.hours});

  factory OpeningHours.fromJson(Map<String, dynamic> json) => OpeningHours(
    days: _text(json, ['daysRange', 'days']),
    hours: _text(json, ['timeRange', 'hours']),
  );

  @override
  List<Object?> get props => [days, hours];
}

/// A branch of a clinic. The backend gives its coordinates; [mapImage] is
/// only set by the mock data.
class Branch extends Equatable {
  final String id;
  final String name;
  final String address;
  final String mapImage;
  final double? latitude;
  final double? longitude;
  final List<OpeningHours> hours;

  const Branch({
    required this.id,
    required this.name,
    required this.address,
    this.mapImage = '',
    this.latitude,
    this.longitude,
    required this.hours,
  });

  /// clinic-details' `{branchId, branchName, address, latitude, longitude,
  /// workingHours: [{daysRange, timeRange}]}`.
  factory Branch.fromJson(Map<String, dynamic> json) => Branch(
    id: _text(json, ['branchId', 'id']),
    name: _text(json, ['branchName', 'name']),
    address: _text(json, ['address', 'addressDetails']),
    mapImage: _text(json, ['mapImage']),
    latitude: _coordinate(json['latitude']),
    longitude: _coordinate(json['longitude']),
    hours: [
      for (final h
          in _pick(json, ['workingHours', 'hours']) as List? ?? const [])
        if (h is Map) OpeningHours.fromJson(Map<String, dynamic>.from(h)),
    ],
  );

  @override
  List<Object?> get props => [id, name, address, latitude, longitude, hours];
}

class Review extends Equatable {
  final String author;
  final double rating;
  final String text;

  const Review({
    required this.author,
    required this.rating,
    required this.text,
  });

  /// `rating` + `comment` like `CreateReviewDto`; the author's field name is
  /// still unconfirmed.
  factory Review.fromJson(Map<String, dynamic> json) => Review(
    author: _text(json, [
      'customerName',
      'userName',
      'reviewerName',
      'fullName',
      'author',
    ]),
    rating: _number(json, ['rating']),
    text: _text(json, ['comment', 'text']),
  );

  @override
  List<Object?> get props => [author, rating, text];
}

/// A clinic or service provider: the summary shown in search results plus
/// the details of its profile page.
class ProviderModel extends Equatable {
  final String id;
  final String name;
  final String image;
  final String workingHours;
  final double rating;
  final int reviewsCount;
  final String address;
  final double distanceKm;
  final bool isOpen;
  final String about;
  final List<String> gallery;
  final List<PetTypeModel> petsWelcome;
  final List<ProviderService> services;
  final List<TeamMember> team;
  final List<Branch> branches;
  final List<Review> reviews;
  final String policy;

  /// Ids of the [ServiceCategory]s it offers, for category pages and filters.
  final List<String> categoryIds;

  /// Its cheapest service ("starting from"), 0 when unknown.
  final double startingPrice;
  final String city;

  /// Chats start with `providerProfileId` ([id]).
  bool get canChat => id.isNotEmpty;

  const ProviderModel({
    required this.id,
    required this.name,
    required this.image,
    required this.workingHours,
    required this.rating,
    required this.reviewsCount,
    this.address = '',
    this.distanceKm = 0,
    this.isOpen = true,
    this.about = '',
    this.gallery = const [],
    this.petsWelcome = const [],
    this.services = const [],
    this.team = const [],
    this.branches = const [],
    this.reviews = const [],
    this.policy = '',
    this.categoryIds = const [],
    this.startingPrice = 0,
    this.city = '',
  });

  /// Reads a `Home/search` item or `Home/clinic-details` (`providerProfileId`,
  /// `clinicName`, `logoUrl`, `averageRating`...), or the older field names.
  factory ProviderModel.fromJson(Map<String, dynamic> json) {
    dynamic pick(List<String> keys) => _pick(json, keys);
    String text(List<String> keys) => _text(json, keys);
    double number(List<String> keys) => _number(json, keys);

    List<T> list<T>(List<String> keys, T Function(Map<String, dynamic>) parse) {
      final value = pick(keys);
      return [
        for (final item in value is List ? value : const [])
          if (item is Map) parse(Map<String, dynamic>.from(item)),
      ];
    }

    return ProviderModel(
      id: text(['providerProfileId', 'id']),
      name: text(['clinicName', 'name']),
      image: ApiService.fileUrl(pick(['logoUrl', 'image'])) ?? '',
      workingHours: text(['workingHours']),
      rating: number(['averageRating', 'rating']),
      reviewsCount: number(['reviewsCount']).toInt(),
      address: text(['mainAddress', 'address']),
      distanceKm: number(['distance']),
      isOpen: pick(['isOpenNow', 'isOpen']) ?? true,
      about: text(['about']),
      gallery: [
        for (final g in pick(['galleryUrls', 'gallery']) as List? ?? const [])
          if (ApiService.fileUrl(g is Map ? g['imageUrl'] ?? g['url'] : g)
              case final url?)
            url,
      ],
      // Pet type objects `{id, name, iconUrl}` or just names; a name matching
      // a bundled kind ("Dog") borrows its picture when there's no icon.
      petsWelcome: [
        for (final p
            in pick(['acceptedPetTypes', 'petsWelcome']) as List? ?? const [])
          if (p is Map)
            PetTypeModel.fromJson(Map<String, dynamic>.from(p))
          else if ('$p'.isNotEmpty)
            PetTypeModel(id: 0, name: '$p'),
      ],
      services: list(['services'], ProviderService.fromJson),
      team: list(['teamMembers', 'team'], TeamMember.fromJson),
      branches: list(['branches'], Branch.fromJson),
      reviews: list(['latestReviews', 'reviews'], Review.fromJson),
      policy: text(['policy']),
      categoryIds: [
        for (final c in json['categoryIds'] as List? ?? const []) '$c',
      ],
      startingPrice: number(['startingPrice']),
      city: text(['cityName', 'city']),
    );
  }

  @override
  List<Object?> get props => [id, name, rating, reviewsCount];
}
