import 'package:equatable/equatable.dart';
import 'package:pets/core/server/servise.dart';
import 'package:pets/util/constants/app_assets.dart';

/// The pet kinds with a bundled picture. Pets themselves use the backend's
/// [PetTypeModel]; this enum still drives the provider filters and the mock
/// data.
enum PetType {
  dog(AppAssets.petDog),
  cat(AppAssets.petCat),
  rabbit(AppAssets.petRabbit),
  hamster(AppAssets.petHamster),
  bird(AppAssets.petBird),
  turtle(AppAssets.petTurtle),
  fish(AppAssets.petFish);

  final String image;

  const PetType(this.image);

  /// Translation key of the type's name, e.g. `pets.types.dog`.
  String get labelKey => 'pets.types.$name';

  static PetType? fromName(String? value) {
    for (final type in values) {
      if (type.name == value) return type;
    }
    return null;
  }
}

/// `Gender` of the backend: 1 = male, 2 = female.
enum PetGender {
  male(1),
  female(2);

  final int code;

  const PetGender(this.code);

  String get labelKey => 'pets.genders.$name';

  /// Reads the backend code (`1`) or a name (`"Male"`).
  static PetGender? from(dynamic value) {
    for (final gender in values) {
      if (value == gender.code ||
          '$value' == '${gender.code}' ||
          '$value'.toLowerCase() == gender.name) {
        return gender;
      }
    }
    return null;
  }
}

/// An item of `pet-types`. [icon] is a URL (or an asset in mock data).
class PetTypeModel extends Equatable {
  final int id;
  final String name;
  final String? icon;

  const PetTypeModel({required this.id, required this.name, this.icon});

  factory PetTypeModel.fromJson(Map<String, dynamic> json) => PetTypeModel(
    id: _int(json['id']) ?? 0,
    name: '${json['name'] ?? ''}',
    icon: ApiService.fileUrl(json['iconUrl'] ?? json['icon']),
  );

  @override
  List<Object?> get props => [id, name, icon];
}

/// An item of `pet-types/{id}/breeds`.
class PetBreedModel extends Equatable {
  final int id;
  final String name;

  const PetBreedModel({required this.id, required this.name});

  factory PetBreedModel.fromJson(Map<String, dynamic> json) =>
      PetBreedModel(id: _int(json['id']) ?? 0, name: '${json['name'] ?? ''}');

  @override
  List<Object?> get props => [id, name];
}

int? _int(dynamic v) => v is int ? v : int.tryParse('${v ?? ''}');

double? _double(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}');

/// A pet of the signed-in user. [image] is an asset path, a file path (a
/// photo picked on the device) or a URL — see `AppImage`.
class PetModel extends Equatable {
  final String id;
  final String name;
  final PetTypeModel type;
  final PetBreedModel? breed;
  final PetGender? gender;

  /// Free text, e.g. "3y,2m" or "12 Month".
  final String age;
  final double? weightKg;
  final double? heightCm;
  final String nutrition;
  final String notes;
  final String? image;

  const PetModel({
    required this.id,
    required this.name,
    required this.type,
    this.breed,
    this.gender,
    this.age = '',
    this.weightKg,
    this.heightCm,
    this.nutrition = '',
    this.notes = '',
    this.image,
  });

  /// The breed's name, shown as "Lineage".
  String get lineage => breed?.name ?? '';

  /// The response's field names aren't documented yet: the type and breed
  /// are read either as nested objects or as flat `petTypeId` /
  /// `petTypeName` fields.
  factory PetModel.fromJson(Map<String, dynamic> json) {
    String text(dynamic v) => v == null ? '' : '$v';

    final typeJson = json['petType'];
    final breedJson = json['petBreed'] ?? json['breed'];
    final breedId = _int(json['petBreedId']);
    final breedName = json['petBreedName'] ?? json['breedName'];

    return PetModel(
      id: text(json['id'] ?? json['petId']),
      name: text(json['name']),
      type:
          typeJson is Map
              ? PetTypeModel.fromJson(Map<String, dynamic>.from(typeJson))
              : PetTypeModel(
                id: _int(json['petTypeId']) ?? 0,
                name: text(json['petTypeName'] ?? json['typeName'] ?? typeJson),
                icon: ApiService.fileUrl(
                  json['petTypeIconUrl'] ?? json['typeIconUrl'],
                ),
              ),
      breed:
          breedJson is Map
              ? PetBreedModel.fromJson(Map<String, dynamic>.from(breedJson))
              : breedId == null && breedName == null && breedJson == null
              ? null
              : PetBreedModel(
                id: breedId ?? 0,
                name: text(breedName ?? breedJson),
              ),
      gender: PetGender.from(json['gender']),
      age: text(json['age']),
      weightKg: _double(json['weight']),
      heightCm: _double(json['height']),
      nutrition: text(
        json['nutriationsInfo'] ??
            json['nutritionsInfo'] ??
            json['nutritionInfo'] ??
            json['nutrition'],
      ),
      notes: text(json['notes']),
      image: ApiService.fileUrl(
        json['imageUrl'] ?? json['image'] ?? json['photoUrl'],
      ),
    );
  }

  /// Text fields of the `Customer/pets` form; empty values are left out.
  /// The photo is added separately as `Image`.
  Map<String, dynamic> toFormFields() => {
    'Name': name,
    'PetTypeId': type.id,
    if (breed != null && breed!.id != 0) 'PetBreedId': breed!.id,
    if (gender != null) 'Gender': gender!.code,
    if (weightKg != null) 'Weight': weightKg,
    if (heightCm != null) 'Height': heightCm,
    if (age.isNotEmpty) 'Age': age,
    // Spelled as the backend expects.
    if (nutrition.isNotEmpty) 'NutriationsInfo': nutrition,
    if (notes.isNotEmpty) 'Notes': notes,
  };

  PetModel copyWith({String? id, String? image}) => PetModel(
    id: id ?? this.id,
    name: name,
    type: type,
    breed: breed,
    gender: gender,
    age: age,
    weightKg: weightKg,
    heightCm: heightCm,
    nutrition: nutrition,
    notes: notes,
    image: image ?? this.image,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    type,
    breed,
    gender,
    age,
    weightKg,
    heightCm,
    nutrition,
    notes,
    image,
  ];
}
