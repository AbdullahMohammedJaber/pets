import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/server/result.dart';

enum DataStatus { initial, loading, success, failure }

/// State of a screen's data: loading → success (with [data]) or failure
/// (with [message]). [data] is kept while reloading, so lists don't blink.
class DataState<T> extends Equatable {
  final DataStatus status;
  final T? data;
  final String message;

  /// The HTTP status of the last failed load (null otherwise).
  final int? statusCode;

  const DataState({
    this.status = DataStatus.initial,
    this.data,
    this.message = '',
    this.statusCode,
  });

  bool get isLoading => status == DataStatus.loading;

  bool get isFailure => status == DataStatus.failure;

  /// The load failed with 401: the user has to log in to see this.
  bool get isUnauthorized => isFailure && statusCode == 401;

  DataState<T> copyWith({
    DataStatus? status,
    T? data,
    String? message,
    int? statusCode,
  }) {
    return DataState<T>(
      status: status ?? this.status,
      data: data ?? this.data,
      message: message ?? this.message,
      statusCode: statusCode,
    );
  }

  @override
  List<Object?> get props => [status, data, message, statusCode];
}

/// Readable failure text for an [ApiResult].
String failureMessage(ApiResult<dynamic> result) {
  if (result.isNoInternet) return 'general.no_internet'.tr();
  return result.messageAsString.isNotEmpty
      ? result.messageAsString
      : 'general.error'.tr();
}

/// A cubit that loads one value of [T] with [fetch] and exposes it as a
/// [DataState].
abstract class DataCubit<T> extends Cubit<DataState<T>> {
  DataCubit() : super(DataState<T>());

  Future<ApiResult<T>> fetch();

  Future<void> load() async {
    emit(state.copyWith(status: DataStatus.loading));
    final result = await fetch();
    if (isClosed) return;
    if (result.isSuccess) {
      // The server's note is kept too, e.g. why a list came back empty
      // ("Branch is closed on this day").
      emit(
        DataState<T>(
          status: DataStatus.success,
          data: result.data,
          message: result.messageAsString,
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: DataStatus.failure,
          message: failureMessage(result),
          statusCode: result.statusCode,
        ),
      );
    }
  }

  /// [load]s only when nothing is loaded or loading yet: shared lookups
  /// (categories, pet types, cities) are fetched once and reused, and a
  /// failed fetch is tried again the next time.
  Future<void> ensureLoaded() async {
    if (state.data != null || state.isLoading) return;
    await load();
  }

  /// Replaces the loaded data locally, e.g. after adding an item.
  void setData(T data) =>
      emit(DataState<T>(status: DataStatus.success, data: data));
}

/// State of a one-shot action (save, send, cancel...).
class ActionState extends Equatable {
  final DataStatus status;
  final String message;

  const ActionState({this.status = DataStatus.initial, this.message = ''});

  bool get isLoading => status == DataStatus.loading;

  @override
  List<Object?> get props => [status, message];
}

/// Runs one-shot actions and reports them as [ActionState]s, for forms that
/// only need "busy / done / failed".
class ActionCubit extends Cubit<ActionState> {
  ActionCubit() : super(const ActionState());

  Future<void> run(Future<ApiResult<dynamic>> Function() call) async {
    if (state.isLoading) return;
    emit(const ActionState(status: DataStatus.loading));
    final result = await call();
    if (isClosed) return;
    emit(
      result.isSuccess
          ? ActionState(
            status: DataStatus.success,
            message: result.messageAsString,
          )
          : ActionState(
            status: DataStatus.failure,
            message: failureMessage(result),
          ),
    );
  }
}
