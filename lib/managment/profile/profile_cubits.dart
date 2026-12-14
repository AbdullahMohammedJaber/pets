import 'package:pets/core/data/response/profile/profile_model.dart';
import 'package:pets/core/domain/usecase/app_use_cases.dart';
import 'package:pets/core/server/result.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/core/user_case_state/user_case_state.dart';

/// The signed-in user's profile (Profile tab header, Edit Profile).
class ProfileCubit extends DataCubit<UserProfile> {
  final ProfileUseCase _useCase;

  ProfileCubit({ProfileUseCase? useCase})
    : _useCase = useCase ?? UserCaseState().profileUseCase;

  @override
  Future<ApiResult<UserProfile>> fetch() => _useCase.getProfile();

  /// Saves [profile], then reloads it: the backend's copy carries the
  /// uploaded photo's URL.
  Future<ApiResult<dynamic>> save(UserProfile profile) async {
    final result = await _useCase.updateProfile(profile);
    if (result.isSuccess && !isClosed) await load();
    return result;
  }
}

class AddressesCubit extends DataCubit<List<AddressModel>> {
  final ProfileUseCase _useCase;

  AddressesCubit({ProfileUseCase? useCase})
    : _useCase = useCase ?? UserCaseState().profileUseCase;

  @override
  Future<ApiResult<List<AddressModel>>> fetch() => _useCase.getAddresses();

  /// Saves [address], then reloads the list: the backend assigns its id.
  Future<ApiResult<dynamic>> add(AddressModel address) async {
    final result = await _useCase.addAddress(address);
    if (result.isSuccess && !isClosed) await load();
    return result;
  }

  Future<ApiResult<dynamic>> delete(AddressModel address) async {
    final result = await _useCase.deleteAddress(address.id);
    if (result.isSuccess && !isClosed) {
      setData([
        for (final a in state.data ?? const <AddressModel>[])
          if (a.id != address.id) a,
      ]);
    }
    return result;
  }

  Future<ApiResult<dynamic>> setDefault(AddressModel address) async {
    final result = await _useCase.setDefaultAddress(address.id);
    if (result.isSuccess && !isClosed) {
      setData([
        for (final a in state.data ?? const <AddressModel>[])
          a.copyWith(isDefault: a.id == address.id),
      ]);
    }
    return result;
  }
}

class TermsCubit extends DataCubit<String> {
  final ProfileUseCase _useCase;

  TermsCubit({ProfileUseCase? useCase})
    : _useCase = useCase ?? UserCaseState().profileUseCase;

  @override
  Future<ApiResult<String>> fetch() => _useCase.getTerms();
}
