import '../../../data/models/class_model.dart';
import '../../../data/repositories/class_repository.dart';

class CreateClassUseCase {
  final ClassRepository _repository;

  CreateClassUseCase(this._repository);

  Future<ClassModel> execute(ClassModel classData) {
    return _repository.createClass(classData);
  }
}
