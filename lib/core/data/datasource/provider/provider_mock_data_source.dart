import 'package:pets/core/data/datasource/mock/mock_store.dart';
import 'package:pets/core/data/datasource/provider/provider_data_source.dart';
import 'package:pets/core/data/request/provider/search_filters.dart';
import 'package:pets/core/data/response/common/paged_response.dart';
import 'package:pets/core/data/response/provider/city_model.dart';
import 'package:pets/core/data/response/provider/provider_model.dart';
import 'package:pets/core/server/result.dart';

/// Filters and sorts the mock providers the way the backend would.
class ProviderMockDataSource implements ProviderDataSource {
  final _store = MockStore.instance;

  @override
  Future<ApiResult<List<ServiceCategory>>> getCategories() =>
      MockStore.ok(_store.categories);

  double _lowestPrice(ProviderModel p) =>
      p.services.isEmpty
          ? double.infinity
          : p.services.map((s) => s.price).reduce((a, b) => a < b ? a : b);

  @override
  Future<ApiResult<List<CityModel>>> getCities() => MockStore.ok(const [
    CityModel(id: 1, nameAr: 'العاصمة', nameEn: 'Capital'),
    CityModel(id: 2, nameAr: 'حولي', nameEn: 'Hawalli'),
    CityModel(id: 3, nameAr: 'الفروانية', nameEn: 'Farwaniya'),
    CityModel(id: 4, nameAr: 'الأحمدي', nameEn: 'Ahmadi'),
    CityModel(id: 5, nameAr: 'الجهراء', nameEn: 'Jahra'),
    CityModel(id: 6, nameAr: 'مبارك الكبير', nameEn: 'Mubarak Al-Kabeer'),
  ]);

  @override
  Future<ApiResult<PagedResponse<ProviderModel>>> search(
    SearchFilters f, {
    int page = 1,
    int pageSize = 50,
  }) {
    final query = f.query.trim().toLowerCase();
    final results =
        _store.providers.where((p) {
          if (query.isNotEmpty &&
              !p.name.toLowerCase().contains(query) &&
              !p.services.any((s) => s.name.toLowerCase().contains(query))) {
            return false;
          }
          if (f.category != null && !p.categoryIds.contains(f.category!.id)) {
            return false;
          }
          final price = _lowestPrice(p);
          if (f.minPrice != null && price < f.minPrice!) return false;
          if (f.maxPrice != null && price > f.maxPrice!) return false;
          return true;
        }).toList();
    final refined = refineResults(results, f);
    // Mock providers have no startingPrice: sort by their services instead.
    if (f.sortBy == SortBy.lowestPrice) {
      refined.sort((a, b) => _lowestPrice(a).compareTo(_lowestPrice(b)));
    }
    return MockStore.ok(
      PagedResponse(
        items: refined,
        totalCount: refined.length,
        pageSize: pageSize,
        totalPages: 1,
      ),
    );
  }

  @override
  Future<ApiResult<ProviderModel>> getProvider(String id) async {
    final provider = _store.providers.where((p) => p.id == id).firstOrNull;
    if (provider == null) {
      await Future.delayed(const Duration(milliseconds: 300));
      return ApiResult.failed(statusCode: 404);
    }
    return MockStore.ok(provider);
  }
}
