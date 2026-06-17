import '../datasources/firebase_datasource.dart';
import '../models/class_model.dart';

class ClassRepository {
  final FirebaseDatasource _datasource;

  ClassRepository(this._datasource);

  Future<ClassModel> createClass(ClassModel classData) {
    return _datasource.createClass(classData);
  }

  Future<List<ClassModel>> getClassesByDosen(String dosenId) {
    return _datasource.getClassesByDosen(dosenId);
  }

  Future<ClassModel?> getClassByCode(String code) {
    return _datasource.getClassByCode(code);
  }
  
  Future<ClassModel> getClassById(String classId) {
    return _datasource.getClassById(classId);
  }
}
