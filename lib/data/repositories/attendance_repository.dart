import '../datasources/firebase_datasource.dart';
import '../models/attendance_model.dart';

class AttendanceRepository {
  final FirebaseDatasource _datasource;

  AttendanceRepository(this._datasource);

  Future<AttendanceModel> submitAttendance(AttendanceModel attendance) {
    return _datasource.submitAttendance(attendance);
  }

  Future<List<AttendanceModel>> getAttendancesForClass(String classId) {
    return _datasource.getAttendancesForClass(classId);
  }

  Future<List<AttendanceModel>> getAttendancesForMahasiswa(String mahasiswaId) {
    return _datasource.getAttendancesForMahasiswa(mahasiswaId);
  }
}
