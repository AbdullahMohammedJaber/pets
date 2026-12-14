import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/data/response/pet/pet_model.dart';
import 'package:pets/core/domain/usecase/app_use_cases.dart';
import 'package:pets/core/server/result.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/core/user_case_state/user_case_state.dart';

class PetsState extends Equatable {
  final DataStatus status;
  final List<PetModel> pets;

  /// The pet shown on Home's card.
  final String? selectedId;
  final String message;

  /// The HTTP status of the last failed load (null otherwise).
  final int? statusCode;

  const PetsState({
    this.status = DataStatus.initial,
    this.pets = const [],
    this.selectedId,
    this.message = '',
    this.statusCode,
  });

  PetModel? get selected =>
      pets.where((p) => p.id == selectedId).firstOrNull ?? pets.firstOrNull;

  PetsState copyWith({
    DataStatus? status,
    List<PetModel>? pets,
    String? selectedId,
    String? message,
    int? statusCode,
  }) => PetsState(
    status: status ?? this.status,
    pets: pets ?? this.pets,
    selectedId: selectedId ?? this.selectedId,
    message: message ?? this.message,
    statusCode: statusCode,
  );

  @override
  List<Object?> get props => [status, pets, selectedId, message, statusCode];
}

/// The user's pets, shared by Home, My Pets, booking and the pet forms.
class PetsCubit extends Cubit<PetsState> {
  final PetsUseCase _useCase;

  PetsCubit({PetsUseCase? useCase})
    : _useCase = useCase ?? UserCaseState().petsUseCase,
      super(const PetsState());

  Future<void> load() async {
    emit(state.copyWith(status: DataStatus.loading));
    final result = await _useCase.getPets();
    if (isClosed) return;
    emit(
      result.isSuccess
          ? state.copyWith(status: DataStatus.success, pets: result.data)
          : state.copyWith(
            status: DataStatus.failure,
            message: failureMessage(result),
            statusCode: result.statusCode,
          ),
    );
  }

  void select(PetModel pet) => emit(state.copyWith(selectedId: pet.id));

  /// Adds [pet] (empty id) or updates it, then reloads the list: the
  /// backend's copy carries the uploaded photo's URL. A new pet becomes the
  /// one shown on Home.
  Future<ApiResult<dynamic>> save(PetModel pet) async {
    final isNew = pet.id.isEmpty;
    final oldIds = {for (final p in state.pets) p.id};
    final result =
        isNew ? await _useCase.addPet(pet) : await _useCase.updatePet(pet);
    if (!result.isSuccess || isClosed) return result;

    await load();
    if (isNew && !isClosed) {
      final added = state.pets.where((p) => !oldIds.contains(p.id)).lastOrNull;
      if (added != null) select(added);
    }
    return result;
  }

  Future<ApiResult<dynamic>> delete(PetModel pet) async {
    final result = await _useCase.deletePet(pet.id);
    if (result.isSuccess && !isClosed) {
      emit(
        PetsState(
          status: DataStatus.success,
          pets: [
            for (final p in state.pets)
              if (p.id != pet.id) p,
          ],
          selectedId: state.selectedId == pet.id ? null : state.selectedId,
        ),
      );
    }
    return result;
  }

  /// Fetches [id]'s details and updates it in the list.
  Future<void> refresh(String id) async {
    final result = await _useCase.getPet(id);
    final pet = result.data;
    if (!result.isSuccess || pet == null || isClosed) return;
    emit(
      state.copyWith(pets: [for (final p in state.pets) p.id == id ? pet : p]),
    );
  }

  /// Forgets the pets, e.g. on logout.
  void clear() => emit(const PetsState());
}

/// The pet types offered by the pet form.
class PetTypesCubit extends DataCubit<List<PetTypeModel>> {
  final PetsUseCase _useCase;

  PetTypesCubit({PetsUseCase? useCase})
    : _useCase = useCase ?? UserCaseState().petsUseCase;

  @override
  Future<ApiResult<List<PetTypeModel>>> fetch() => _useCase.getPetTypes();
}

/// The breeds of the pet type picked in the pet form.
class PetBreedsCubit extends DataCubit<List<PetBreedModel>> {
  final PetsUseCase _useCase;
  int? _typeId;

  PetBreedsCubit({PetsUseCase? useCase})
    : _useCase = useCase ?? UserCaseState().petsUseCase;

  /// Loads the breeds of [typeId], dropping the previous type's list.
  Future<void> loadFor(int typeId) {
    _typeId = typeId;
    emit(DataState<List<PetBreedModel>>());
    return load();
  }

  @override
  Future<ApiResult<List<PetBreedModel>>> fetch() async {
    final typeId = _typeId;
    if (typeId == null) return ApiResult.success(const []);
    return _useCase.getBreeds(typeId);
  }
}
