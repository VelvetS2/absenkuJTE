import '../../../data/models/attendance_model.dart';
import '../../../data/repositories/attendance_repository.dart';

class GetAttendanceUseCase {
  final AttendanceRepository _repository;

  GetAttendanceUseCase(this._repository);

  Future<List<AttendanceModel>> forClass(String classId) {
    return _repository.getAttendancesForClass(classId);
  }

  Future<List<AttendanceModel>> forMahasiswa(String mahasiswaId) {
    return _repository.getAttendancesForMahasiswa(mahasiswaId);
  }
}
