import 'package:pets/core/data/datasource/provider/provider_data_source.dart';
import 'package:pets/core/data/request/provider/search_filters.dart';
import 'package:pets/core/data/response/common/paged_response.dart';
import 'package:pets/core/data/response/provider/city_model.dart';
import 'package:pets/core/data/response/provider/provider_model.dart';
import 'package:pets/core/server/result.dart';

abstract class ProviderRepo {
  Future<ApiResult<List<ServiceCategory>>> getCategories();

  Future<ApiResult<List<CityModel>>> getCities();

  Future<ApiResult<PagedResponse<ProviderModel>>> search(
    SearchFilters filters, {
    int page = 1,
    int pageSize = 50,
  });

  Future<ApiResult<ProviderModel>> getProvider(String id);
}

/// Cities rarely change, so they're fetched once per app run.
class ProviderRepoImpl implements ProviderRepo {
  final ProviderDataSource _dataSource;
  List<CityModel>? _cities;

  ProviderRepoImpl(this._dataSource);

  @override
  Future<ApiResult<List<ServiceCategory>>> getCategories() =>
      _dataSource.getCategories();

  @override
  Future<ApiResult<List<CityModel>>> getCities() async {
    if (_cities case final cities?) return ApiResult.success(cities);
    final result = await _dataSource.getCities();
    if (result.isSuccess) _cities = result.data;
    return result;
  }

  @override
  Future<ApiResult<PagedResponse<ProviderModel>>> search(
    SearchFilters filters, {
    int page = 1,
    int pageSize = 50,
  }) => _dataSource.search(filters, page: page, pageSize: pageSize);

  @override
  Future<ApiResult<ProviderModel>> getProvider(String id) =>
      _dataSource.getProvider(id);
}
