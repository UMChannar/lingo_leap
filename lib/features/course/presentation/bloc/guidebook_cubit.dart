import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/course/domain/usecases/get_unit_guidebook.dart';
import 'package:lingo_leap/features/course/presentation/bloc/guidebook_state.dart';

class GuidebookCubit extends Cubit<GuidebookState> {
  GuidebookCubit(this._getGuidebook) : super(const GuidebookState());

  final GetUnitGuidebook _getGuidebook;

  Future<void> load(String unitId) async {
    emit(const GuidebookState(status: GuidebookStatus.loading));
    final result = await _getGuidebook(unitId);
    emit(switch (result) {
      Ok(:final value) => GuidebookState(
        status: GuidebookStatus.success,
        guidebook: value,
      ),
      Err(:final failure) => GuidebookState(
        status: GuidebookStatus.failure,
        failure: failure,
      ),
    });
  }
}
