import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/data/request/provider/search_filters.dart';
import 'package:pets/core/data/response/provider/city_model.dart';
import 'package:pets/core/data/response/provider/provider_model.dart';
import 'package:pets/core/domain/usecase/app_use_cases.dart';
import 'package:pets/core/server/result.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/core/user_case_state/user_case_state.dart';

/// Home's service categories.
class CategoriesCubit extends DataCubit<List<ServiceCategory>> {
  final ProviderUseCase _useCase;

  CategoriesCubit({ProviderUseCase? useCase})
    : _useCase = useCase ?? UserCaseState().providerUseCase;

  @override
  Future<ApiResult<List<ServiceCategory>>> fetch() => _useCase.getCategories();
}

/// The cities offered by Filters.
class CitiesCubit extends DataCubit<List<CityModel>> {
  final ProviderUseCase _useCase;

  CitiesCubit({ProviderUseCase? useCase})
    : _useCase = useCase ?? UserCaseState().providerUseCase;

  @override
  Future<ApiResult<List<CityModel>>> fetch() => _useCase.getCities();
}

/// Every clinic matching fixed [filters] (e.g. one service category), a page
/// at a time: [load] fetches the first page, [loadMore] appends the next.
class ClinicsCubit extends DataCubit<List<ProviderModel>> {
  static const pageSize = 10;

  final SearchFilters filters;
  final ProviderUseCase _useCase;
  int _page = 1;
  bool _hasMore = false;
  bool _loadingMore = false;

  ClinicsCubit(this.filters, {ProviderUseCase? useCase})
    : _useCase = useCase ?? UserCaseState().providerUseCase;

  bool get hasMore => _hasMore;

  @override
  Future<ApiResult<List<ProviderModel>>> fetch() async {
    final result = await _useCase.search(filters, pageSize: pageSize);
    if (result.isSuccess) {
      _page = 1;
      _hasMore = result.data!.hasMore;
    }
    return result.map((paged) => paged.items);
  }

  Future<void> loadMore() async {
    if (!_hasMore || _loadingMore || state.isLoading) return;
    _loadingMore = true;
    final result = await _useCase.search(
      filters,
      page: _page + 1,
      pageSize: pageSize,
    );
    _loadingMore = false;
    if (isClosed || !result.isSuccess) return;
    _page++;
    _hasMore = result.data!.hasMore;
    setData([...?state.data, ...result.data!.items]);
  }
}

/// One provider's profile.
class ProviderCubit extends DataCubit<ProviderModel> {
  final String id;
  final ProviderUseCase _useCase;

  ProviderCubit(this.id, {ProviderUseCase? useCase})
    : _useCase = useCase ?? UserCaseState().providerUseCase;

  @override
  Future<ApiResult<ProviderModel>> fetch() => _useCase.getProvider(id);
}

class SearchState extends Equatable {
  final SearchFilters filters;
  final DataState<List<ProviderModel>> results;

  const SearchState({
    this.filters = const SearchFilters(),
    this.results = const DataState(),
  });

  SearchState copyWith({
    SearchFilters? filters,
    DataState<List<ProviderModel>>? results,
  }) => SearchState(
    filters: filters ?? this.filters,
    results: results ?? this.results,
  );

  @override
  List<Object?> get props => [filters, results];
}

/// Search results for the current [SearchFilters]; every change searches
/// again (only the latest answer is kept).
class SearchCubit extends Cubit<SearchState> {
  final ProviderUseCase _useCase;
  int _request = 0;

  SearchCubit({
    SearchFilters initial = const SearchFilters(),
    ProviderUseCase? useCase,
  }) : _useCase = useCase ?? UserCaseState().providerUseCase,
       super(SearchState(filters: initial));

  Future<void> search([SearchFilters? filters]) async {
    final current = filters ?? state.filters;
    final request = ++_request;
    emit(
      state.copyWith(
        filters: current,
        results: state.results.copyWith(status: DataStatus.loading),
      ),
    );
    final result = (await _useCase.search(current)).map((p) => p.items);
    if (isClosed || request != _request) return;
    emit(
      state.copyWith(
        results:
            result.isSuccess
                ? DataState(status: DataStatus.success, data: result.data)
                : state.results.copyWith(
                  status: DataStatus.failure,
                  message: failureMessage(result),
                ),
      ),
    );
  }

  void setQuery(String query) => search(state.filters.withQuery(query));
}
