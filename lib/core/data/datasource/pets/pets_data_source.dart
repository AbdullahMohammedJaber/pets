import 'dart:io';

import 'package:pets/core/data/response/pet/pet_model.dart';
import 'package:pets/core/server/dio_helper.dart';
import 'package:pets/core/server/result.dart';
import 'package:pets/core/server/servise.dart';

abstract class PetsDataSource {
  Future<ApiResult<List<PetModel>>> getPets();

  Future<ApiResult<PetModel>> getPet(String id);

  /// [pet.image] may be a picked file's path; it's uploaded with the pet.
  Future<ApiResult<dynamic>> addPet(PetModel pet);

  Future<ApiResult<dynamic>> updatePet(PetModel pet);

  Future<ApiResult<dynamic>> deletePet(String id);

  /// Active pet types for the pet form.
  Future<ApiResult<List<PetTypeModel>>> getPetTypes();

  Future<ApiResult<List<PetBreedModel>>> getBreeds(int petTypeId);
}

class PetsDataSourceImpl implements PetsDataSource {
  final DioClient _client;

  PetsDataSourceImpl(this._client);

  /// `data` is either the list or a page `{items, ...}`. Items the backend
  /// marks `isActive: false` (disabled pet types / breeds) are left out.
  List<T> _list<T>(dynamic json, T Function(Map<String, dynamic>) parse) {
    var data = json is Map ? json['data'] : json;
    if (data is Map) data = data['items'];
    return [
      for (final item in data as List? ?? const [])
        if (item is Map && item['isActive'] != false)
          parse(Map<String, dynamic>.from(item)),
    ];
  }

  /// A local photo goes up as `Image`; a URL means the photo didn't change.
  Map<String, File>? _photo(PetModel pet) {
    final image = pet.image;
    if (image == null ||
        image.startsWith('assets/') ||
        image.startsWith('http')) {
      return null;
    }
    return {'Image': File(image)};
  }

  @override
  Future<ApiResult<List<PetModel>>> getPets() => _client.request(
    path: ApiService.pets,
    method: 'GET',
    converter: (json) => _list(json, PetModel.fromJson),
    debugLogLabel: 'Customer/pets',
  );

  @override
  Future<ApiResult<PetModel>> getPet(String id) => _client.request(
    path: ApiService.path(ApiService.petDetails, {'id': id}),
    method: 'GET',
    converter:
        (json) => PetModel.fromJson(
          Map<String, dynamic>.from(
            json is Map && json['data'] is Map ? json['data'] : json,
          ),
        ),
    debugLogLabel: 'Customer/pets/details',
  );

  @override
  Future<ApiResult<dynamic>> addPet(PetModel pet) => _client.request(
    path: ApiService.pets,
    method: 'POST',
    data: pet.toFormFields(),
    isMultipart: true,
    namedFiles: _photo(pet),
    debugLogLabel: 'Customer/pets/add',
  );

  @override
  Future<ApiResult<dynamic>> updatePet(PetModel pet) => _client.request(
    path: ApiService.path(ApiService.petDetails, {'id': pet.id}),
    method: 'PUT',
    data: pet.toFormFields(),
    isMultipart: true,
    namedFiles: _photo(pet),
    debugLogLabel: 'Customer/pets/update',
  );

  @override
  Future<ApiResult<dynamic>> deletePet(String id) => _client.request(
    path: ApiService.path(ApiService.petDetails, {'id': id}),
    method: 'DELETE',
    debugLogLabel: 'Customer/pets/delete',
  );

  @override
  Future<ApiResult<List<PetTypeModel>>> getPetTypes() => _client.request(
    path: ApiService.petTypes,
    method: 'GET',
    queryParameters: {'PageNumber': 1, 'PageSize': 100, 'IsActive': true},
    converter: (json) => _list(json, PetTypeModel.fromJson),
    debugLogLabel: 'pet-types',
  );

  @override
  Future<ApiResult<List<PetBreedModel>>> getBreeds(int petTypeId) =>
      _client.request(
        path: ApiService.path(ApiService.petBreeds, {'id': petTypeId}),
        method: 'GET',
        converter: (json) => _list(json, PetBreedModel.fromJson),
        debugLogLabel: 'pet-types/breeds',
      );
}
