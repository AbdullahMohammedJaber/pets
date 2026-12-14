import 'package:pets/core/data/datasource/mock/mock_store.dart';
import 'package:pets/core/data/datasource/profile/profile_data_source.dart';
import 'package:pets/core/data/response/profile/profile_model.dart';
import 'package:pets/core/server/result.dart';

class ProfileMockDataSource implements ProfileDataSource {
  final _store = MockStore.instance;

  static const _terms =
      'It is a long established fact that a reader will be distract by the '
      'readable content of a page when looking at its layout. The point of '
      'using Lorem Ipsum is that it has a more-or-less normal distribution of '
      'letters, as opposed to using \'Content here, content here\', making it '
      'look like readable English. Many desktop publishing packages and web '
      'page editors now use Lorem Ipsum as their default model text, and a '
      'search for \'lorem ipsum\' will uncover many web sites still in their '
      'infancy. Various versions have evolved over the years, sometimes by '
      'accident, sometimes on purpose (injected humour and the like)';

  @override
  Future<ApiResult<UserProfile>> getProfile() => MockStore.ok(_store.profile);

  @override
  Future<ApiResult<dynamic>> updateProfile(UserProfile profile) {
    _store.profile = profile;
    return MockStore.ok<dynamic>(true);
  }

  @override
  Future<ApiResult<List<AddressModel>>> getAddresses() =>
      MockStore.ok(List.of(_store.addresses));

  @override
  Future<ApiResult<dynamic>> addAddress(AddressModel address) {
    final list = _store.addresses;
    if (address.isDefault || list.isEmpty) _markDefault(null);
    list.add(
      AddressModel(
        id: _store.nextId(),
        name: address.name,
        details: address.details,
        latitude: address.latitude,
        longitude: address.longitude,
        isDefault: address.isDefault || list.isEmpty,
      ),
    );
    return MockStore.ok<dynamic>(true);
  }

  @override
  Future<ApiResult<dynamic>> deleteAddress(String id) {
    _store.addresses.removeWhere((a) => a.id == id);
    return MockStore.ok<dynamic>(true);
  }

  @override
  Future<ApiResult<dynamic>> setDefaultAddress(String id) {
    _markDefault(id);
    return MockStore.ok<dynamic>(true);
  }

  void _markDefault(String? id) {
    final list = _store.addresses;
    for (var i = 0; i < list.length; i++) {
      list[i] = list[i].copyWith(isDefault: list[i].id == id);
    }
  }

  @override
  Future<ApiResult<dynamic>> sendComplaint(String text, {String? imagePath}) =>
      MockStore.ok<dynamic>(true);

  @override
  Future<ApiResult<String>> getTerms() => MockStore.ok('$_terms\n$_terms');
}
