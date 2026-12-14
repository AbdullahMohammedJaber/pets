import 'package:pets/core/data/datasource/profile/profile_data_source.dart';
import 'package:pets/core/data/response/profile/profile_model.dart';
import 'package:pets/core/server/result.dart';

abstract class ProfileRepo {
  Future<ApiResult<UserProfile>> getProfile();

  Future<ApiResult<dynamic>> updateProfile(UserProfile profile);

  Future<ApiResult<List<AddressModel>>> getAddresses();

  Future<ApiResult<dynamic>> addAddress(AddressModel address);

  Future<ApiResult<dynamic>> deleteAddress(String id);

  Future<ApiResult<dynamic>> setDefaultAddress(String id);

  Future<ApiResult<dynamic>> sendComplaint(String text, {String? imagePath});

  Future<ApiResult<String>> getTerms();
}

class ProfileRepoImpl implements ProfileRepo {
  final ProfileDataSource _dataSource;

  ProfileRepoImpl(this._dataSource);

  @override
  Future<ApiResult<UserProfile>> getProfile() => _dataSource.getProfile();

  @override
  Future<ApiResult<dynamic>> updateProfile(UserProfile profile) =>
      _dataSource.updateProfile(profile);

  @override
  Future<ApiResult<List<AddressModel>>> getAddresses() =>
      _dataSource.getAddresses();

  @override
  Future<ApiResult<dynamic>> addAddress(AddressModel address) =>
      _dataSource.addAddress(address);

  @override
  Future<ApiResult<dynamic>> deleteAddress(String id) =>
      _dataSource.deleteAddress(id);

  @override
  Future<ApiResult<dynamic>> setDefaultAddress(String id) =>
      _dataSource.setDefaultAddress(id);

  @override
  Future<ApiResult<dynamic>> sendComplaint(String text, {String? imagePath}) =>
      _dataSource.sendComplaint(text, imagePath: imagePath);

  @override
  Future<ApiResult<String>> getTerms() => _dataSource.getTerms();
}
