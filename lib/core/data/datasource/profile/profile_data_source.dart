import 'dart:io';

import 'package:pets/core/data/datasource/profile/profile_mock_data_source.dart';
import 'package:pets/core/data/response/profile/profile_model.dart';
import 'package:pets/core/server/dio_helper.dart';
import 'package:pets/core/server/result.dart';
import 'package:pets/core/server/servise.dart';

abstract class ProfileDataSource {
  Future<ApiResult<UserProfile>> getProfile();

  /// [profile.avatar] may be a picked file's path; it's uploaded with it.
  Future<ApiResult<dynamic>> updateProfile(UserProfile profile);

  Future<ApiResult<List<AddressModel>>> getAddresses();

  Future<ApiResult<dynamic>> addAddress(AddressModel address);

  Future<ApiResult<dynamic>> deleteAddress(String id);

  Future<ApiResult<dynamic>> setDefaultAddress(String id);

  /// [imagePath] is an optional picked photo, sent as `Image`.
  Future<ApiResult<dynamic>> sendComplaint(String text, {String? imagePath});

  /// Terms & conditions text.
  Future<ApiResult<String>> getTerms();
}

class ProfileDataSourceImpl implements ProfileDataSource {
  final DioClient _client;

  /// Answers the calls not wired to the backend yet.
  // TODO: wire terms once the backend serves them, then drop this.
  final _mock = ProfileMockDataSource();

  ProfileDataSourceImpl(this._client);

  dynamic _data(dynamic json) =>
      json is Map && json['data'] != null ? json['data'] : json;

  @override
  Future<ApiResult<UserProfile>> getProfile() => _client.request(
    path: ApiService.profile,
    method: 'GET',
    converter:
        (json) => UserProfile.fromJson(Map<String, dynamic>.from(_data(json))),
    debugLogLabel: 'Customer/profile',
  );

  /// A picked photo (a file path) goes up as `Avatar`; a URL means the
  /// photo didn't change.
  @override
  Future<ApiResult<dynamic>> updateProfile(UserProfile profile) {
    final avatar = profile.avatar;
    final isNewPhoto =
        avatar != null &&
        !avatar.startsWith('http') &&
        !avatar.startsWith('assets/');
    return _client.request(
      path: ApiService.profile,
      method: 'PUT',
      data: profile.toFormFields(),
      isMultipart: true,
      namedFiles: isNewPhoto ? {'Avatar': File(avatar)} : null,
      debugLogLabel: 'Customer/profile/update',
    );
  }

  @override
  Future<ApiResult<List<AddressModel>>> getAddresses() => _client.request(
    path: ApiService.addresses,
    method: 'GET',
    converter: (json) {
      var data = _data(json);
      if (data is Map) data = data['items'];
      return [
        for (final item in data as List? ?? const [])
          AddressModel.fromJson(Map<String, dynamic>.from(item)),
      ];
    },
    debugLogLabel: 'Customer/addresses',
  );

  @override
  Future<ApiResult<dynamic>> addAddress(AddressModel address) =>
      _client.request(
        path: ApiService.addresses,
        method: 'POST',
        data: address.toJson(),
        debugLogLabel: 'Customer/addresses/add',
      );

  @override
  Future<ApiResult<dynamic>> deleteAddress(String id) => _client.request(
    path: ApiService.path(ApiService.addressDetails, {'id': id}),
    method: 'DELETE',
    debugLogLabel: 'Customer/addresses/delete',
  );

  @override
  Future<ApiResult<dynamic>> setDefaultAddress(String id) => _client.request(
    path: ApiService.path(ApiService.defaultAddress, {'id': id}),
    method: 'PATCH',
    // A body-less request is rejected by the server (411 Length Required).
    data: const <String, dynamic>{},
    debugLogLabel: 'Customer/addresses/set-default',
  );

  @override
  Future<ApiResult<dynamic>> sendComplaint(String text, {String? imagePath}) =>
      _client.request(
        path: ApiService.complaints,
        method: 'POST',
        data: {'Text': text},
        isMultipart: true,
        namedFiles: imagePath == null ? null : {'Image': File(imagePath)},
        debugLogLabel: 'Customer/complaints',
      );

  @override
  Future<ApiResult<String>> getTerms() => _mock.getTerms();
}
