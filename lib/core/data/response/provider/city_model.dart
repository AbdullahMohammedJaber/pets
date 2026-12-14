import 'package:equatable/equatable.dart';

/// An item of `Admin/cities` (Kuwait's governorates).
class CityModel extends Equatable {
  final int id;
  final String nameAr;
  final String nameEn;

  const CityModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
  });

  factory CityModel.fromJson(Map<String, dynamic> json) {
    final en = '${json['nameEn'] ?? json['name'] ?? ''}';
    return CityModel(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      nameAr: '${json['nameAr'] ?? en}',
      nameEn: en,
    );
  }

  /// The name in [languageCode] (`ar` / `en`).
  String name(String languageCode) =>
      languageCode == 'ar' && nameAr.isNotEmpty ? nameAr : nameEn;

  @override
  List<Object?> get props => [id, nameAr, nameEn];
}
