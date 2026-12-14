import 'package:pets/core/data/datasource/pets/pets_data_source.dart';
import 'package:pets/core/data/response/pet/pet_model.dart';
import 'package:pets/core/server/result.dart';

abstract class PetsRepo {
  Future<ApiResult<List<PetModel>>> getPets();

  Future<ApiResult<PetModel>> getPet(String id);

  Future<ApiResult<dynamic>> addPet(PetModel pet);

  Future<ApiResult<dynamic>> updatePet(PetModel pet);

  Future<ApiResult<dynamic>> deletePet(String id);

  Future<ApiResult<List<PetTypeModel>>> getPetTypes();

  Future<ApiResult<List<PetBreedModel>>> getBreeds(int petTypeId);
}

class PetsRepoImpl implements PetsRepo {
  final PetsDataSource _dataSource;

  PetsRepoImpl(this._dataSource);

  @override
  Future<ApiResult<List<PetModel>>> getPets() => _dataSource.getPets();

  @override
  Future<ApiResult<PetModel>> getPet(String id) => _dataSource.getPet(id);

  @override
  Future<ApiResult<dynamic>> addPet(PetModel pet) => _dataSource.addPet(pet);

  @override
  Future<ApiResult<dynamic>> updatePet(PetModel pet) =>
      _dataSource.updatePet(pet);

  @override
  Future<ApiResult<dynamic>> deletePet(String id) => _dataSource.deletePet(id);

  @override
  /// Fetched fresh every time the pet form opens (no caching).
  Future<ApiResult<List<PetTypeModel>>> getPetTypes() =>
      _dataSource.getPetTypes();

  @override
  Future<ApiResult<List<PetBreedModel>>> getBreeds(int petTypeId) =>
      _dataSource.getBreeds(petTypeId);
}
