import '../../../data/models/attendance_model.dart';
import '../../../data/repositories/attendance_repository.dart';

class SubmitAttendanceUseCase {
  final AttendanceRepository _repository;

  SubmitAttendanceUseCase(this._repository);

  Future<AttendanceModel> execute(AttendanceModel attendance) {
    return _repository.submitAttendance(attendance);
  }
}
