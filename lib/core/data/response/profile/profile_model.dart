import 'package:equatable/equatable.dart';
import 'package:pets/core/server/servise.dart';

/// `data` of `Customer/profile`. The response's field names aren't
/// documented yet, so the request's names and common variants are read.
class UserProfile extends Equatable {
  final String name;

  /// With its country code, e.g. `+96512345678`.
  final String phone;
  final String email;

  /// A URL, or a picked photo's file path until it's uploaded.
  final String? avatar;

  const UserProfile({
    required this.name,
    required this.phone,
    required this.email,
    this.avatar,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    String text(dynamic v) => v == null ? '' : '$v';
    return UserProfile(
      name: text(json['fullName'] ?? json['userName'] ?? json['name']),
      phone: text(json['phoneNumber'] ?? json['phone']),
      email: text(json['email']),
      avatar: ApiService.fileUrl(
        json['avatarUrl'] ??
            json['avatar'] ??
            json['profileImage'] ??
            json['imageUrl'],
      ),
    );
  }

  /// Text fields of the `Customer/profile` form; the photo goes as `Avatar`.
  Map<String, dynamic> toFormFields() => {
    'FullName': name,
    'Email': email,
    'PhoneNumber': phone,
  };

  @override
  List<Object?> get props => [name, phone, email, avatar];
}

/// A saved location ("Home · Kuwait \ Kuwait \ Alshouich"), an item of
/// `Customer/addresses`. [isDefault] is the one picked on Home.
class AddressModel extends Equatable {
  final String id;
  final String name;
  final String details;
  final double? latitude;
  final double? longitude;
  final bool isDefault;

  const AddressModel({
    required this.id,
    required this.name,
    required this.details,
    this.latitude,
    this.longitude,
    this.isDefault = false,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    double? number(dynamic v) =>
        v is num ? v.toDouble() : double.tryParse('${v ?? ''}');
    return AddressModel(
      id: '${json['id'] ?? json['addressId']}',
      name: '${json['locationName'] ?? json['name'] ?? ''}',
      details: '${json['addressDetails'] ?? json['details'] ?? ''}',
      latitude: number(json['latitude'] ?? json['lat']),
      longitude: number(json['longitude'] ?? json['lng']),
      isDefault: json['isDefault'] == true,
    );
  }

  /// Body of `POST Customer/addresses`.
  Map<String, dynamic> toJson() => {
    'locationName': name,
    'addressDetails': details,
    'latitude': latitude,
    'longitude': longitude,
    'isDefault': isDefault,
  };

  AddressModel copyWith({bool? isDefault}) => AddressModel(
    id: id,
    name: name,
    details: details,
    latitude: latitude,
    longitude: longitude,
    isDefault: isDefault ?? this.isDefault,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    details,
    latitude,
    longitude,
    isDefault,
  ];
}
