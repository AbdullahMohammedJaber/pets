import 'package:pets/core/data/request/provider/search_filters.dart';
import 'package:pets/core/data/response/common/paged_response.dart';
import 'package:pets/core/data/response/provider/city_model.dart';
import 'package:pets/core/data/response/provider/provider_model.dart';
import 'package:pets/core/server/dio_helper.dart';
import 'package:pets/core/server/result.dart';
import 'package:pets/core/server/servise.dart';

abstract class ProviderDataSource {
  Future<ApiResult<List<ServiceCategory>>> getCategories();

  Future<ApiResult<List<CityModel>>> getCities();

  /// One page of the clinics matching [filters].
  Future<ApiResult<PagedResponse<ProviderModel>>> search(
    SearchFilters filters, {
    int page = 1,
    int pageSize = 50,
  });

  Future<ApiResult<ProviderModel>> getProvider(String id);
}

/// What the backend can't filter or sort by itself, done on the returned
/// page: the minimum rating, and the sort order in case `SortBy` is ignored.
List<ProviderModel> refineResults(
  List<ProviderModel> results,
  SearchFilters filters,
) {
  final list = [
    for (final p in results)
      if (filters.minRating == null || p.rating >= filters.minRating!) p,
  ];
  switch (filters.sortBy) {
    case SortBy.topRated:
      list.sort((a, b) => b.rating.compareTo(a.rating));
    case SortBy.lowestPrice:
      list.sort((a, b) => a.startingPrice.compareTo(b.startingPrice));
    case null:
      break;
  }
  return list;
}

class ProviderDataSourceImpl implements ProviderDataSource {
  final DioClient _client;

  ProviderDataSourceImpl(this._client);

  /// `data` is either the list or a page `{items, ...}`. Items the backend
  /// marks `isActive: false` are left out.
  List<Map<String, dynamic>> _items(dynamic json) {
    var data = json is Map ? json['data'] : json;
    if (data is Map) data = data['items'];
    return [
      for (final item in data as List? ?? const [])
        if (item is Map && item['isActive'] != false)
          Map<String, dynamic>.from(item),
    ];
  }

  @override
  Future<ApiResult<List<ServiceCategory>>> getCategories() => _client.request(
    path: ApiService.categories,
    method: 'GET',
    queryParameters: {'PageNumber': 1, 'PageSize': 100, 'IsActive': true},
    converter: (json) => _items(json).map(ServiceCategory.fromJson).toList(),
    debugLogLabel: 'service-categories',
  );

  @override
  Future<ApiResult<List<CityModel>>> getCities() => _client.request(
    path: ApiService.cities,
    method: 'GET',
    converter: (json) => _items(json).map(CityModel.fromJson).toList(),
    debugLogLabel: 'cities',
  );

  @override
  Future<ApiResult<PagedResponse<ProviderModel>>> search(
    SearchFilters filters, {
    int page = 1,
    int pageSize = 50,
  }) => _client.request(
    path: ApiService.search,
    method: 'GET',
    queryParameters: filters.toQuery(page: page, pageSize: pageSize),
    converter: (json) {
      final paged = PagedResponse.fromJson(json, ProviderModel.fromJson);
      return PagedResponse(
        items: refineResults(paged.items, filters),
        totalCount: paged.totalCount,
        pageNumber: paged.pageNumber,
        pageSize: paged.pageSize,
        totalPages: paged.totalPages,
      );
    },
    debugLogLabel: 'Home/search',
  );

  @override
  Future<ApiResult<ProviderModel>> getProvider(String id) => _client.request(
    path: ApiService.path(ApiService.providerDetails, {'id': id}),
    method: 'GET',
    converter:
        (json) => ProviderModel.fromJson(
          Map<String, dynamic>.from(
            json is Map && json['data'] is Map ? json['data'] : json,
          ),
        ),
    debugLogLabel: 'Home/clinic-details',
  );
}
