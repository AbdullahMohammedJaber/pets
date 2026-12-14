import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:pets/core/data/response/pet/pet_model.dart';
import 'package:pets/core/data/response/provider/city_model.dart';
import 'package:pets/core/data/response/provider/provider_model.dart';

/// Orders `Home/search` can sort by. [apiName] is sent as `SortBy`; the
/// results are sorted locally too (the backend's values are unconfirmed).
enum SortBy {
  topRated('rating', 'desc'),
  lowestPrice('price', 'asc');

  final String apiName;
  final String direction;

  const SortBy(this.apiName, this.direction);

  String get labelKey => 'filters.sort.$name';
}

/// Everything `Home/search` can be narrowed by. Null / empty fields don't
/// filter. The backend takes one category, pet type and city at a time.
class SearchFilters extends Equatable {
  final String query;

  /// The service category ("Service Type"); also set when the search was
  /// opened from a Home category.
  final ServiceCategory? category;
  final SortBy? sortBy;
  final PetTypeModel? petType;
  final CityModel? city;
  final double? minPrice;
  final double? maxPrice;

  /// Minimum rating; null means "Any". The backend has no rating filter, so
  /// it is applied to the returned results.
  final double? minRating;
  final DateTime? date;
  final TimeOfDay? time;

  const SearchFilters({
    this.query = '',
    this.category,
    this.sortBy,
    this.petType,
    this.city,
    this.minPrice,
    this.maxPrice,
    this.minRating,
    this.date,
    this.time,
  });

  /// Copy with [query] changed, keeping the other filters.
  SearchFilters withQuery(String value) => SearchFilters(
    query: value,
    category: category,
    sortBy: sortBy,
    petType: petType,
    city: city,
    minPrice: minPrice,
    maxPrice: maxPrice,
    minRating: minRating,
    date: date,
    time: time,
  );

  static String _two(int v) => v.toString().padLeft(2, '0');

  /// Query of `Home/search`.
  Map<String, dynamic> toQuery({int page = 1, int pageSize = 50}) => {
    'PageNumber': page,
    'PageSize': pageSize,
    if (query.isNotEmpty) 'Search': query,
    if (category != null) 'ServiceCategoryId': category!.id,
    if (petType != null) 'PetTypeId': petType!.id,
    if (city != null) 'CityId': city!.id,
    if (minPrice != null) 'MinPrice': minPrice,
    if (maxPrice != null) 'MaxPrice': maxPrice,
    if (date != null)
      'SelectedDate': '${date!.year}-${_two(date!.month)}-${_two(date!.day)}',
    if (time != null)
      'SelectedTime': '${_two(time!.hour)}:${_two(time!.minute)}:00',
    if (sortBy != null) ...{
      'SortBy': sortBy!.apiName,
      'SortDirection': sortBy!.direction,
    },
  };

  @override
  List<Object?> get props => [
    query,
    category?.id,
    sortBy,
    petType?.id,
    city?.id,
    minPrice,
    maxPrice,
    minRating,
    date,
    time,
  ];
}
