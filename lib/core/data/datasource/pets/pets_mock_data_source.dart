import 'package:pets/core/data/datasource/mock/mock_store.dart';
import 'package:pets/core/data/datasource/pets/pets_data_source.dart';
import 'package:pets/core/data/response/pet/pet_lineages.dart';
import 'package:pets/core/data/response/pet/pet_model.dart';
import 'package:pets/core/server/result.dart';

class PetsMockDataSource implements PetsDataSource {
  final _store = MockStore.instance;

  @override
  Future<ApiResult<List<PetModel>>> getPets() =>
      MockStore.ok(List.of(_store.pets));

  @override
  Future<ApiResult<PetModel>> getPet(String id) async {
    final pet = _store.pets.where((p) => p.id == id).firstOrNull;
    if (pet == null) return ApiResult.failed(statusCode: 404);
    return MockStore.ok(pet);
  }

  @override
  Future<ApiResult<dynamic>> addPet(PetModel pet) {
    final saved = pet.copyWith(id: _store.nextId());
    _store.pets.add(saved);
    return MockStore.ok<dynamic>(true);
  }

  @override
  Future<ApiResult<dynamic>> updatePet(PetModel pet) {
    final index = _store.pets.indexWhere((p) => p.id == pet.id);
    if (index >= 0) _store.pets[index] = pet;
    return MockStore.ok<dynamic>(true);
  }

  @override
  Future<ApiResult<dynamic>> deletePet(String id) {
    _store.pets.removeWhere((p) => p.id == id);
    return MockStore.ok<dynamic>(true);
  }

  @override
  Future<ApiResult<List<PetTypeModel>>> getPetTypes() =>
      MockStore.ok(MockStore.petTypes);

  @override
  Future<ApiResult<List<PetBreedModel>>> getBreeds(int petTypeId) {
    final type = PetType.values[petTypeId - 1];
    final names = petLineages[type] ?? const [];
    return MockStore.ok([
      for (var i = 0; i < names.length; i++)
        PetBreedModel(id: petTypeId * 100 + i, name: names[i]),
    ]);
  }
}
