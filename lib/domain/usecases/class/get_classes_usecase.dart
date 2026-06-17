import '../../../data/models/class_model.dart';
import '../../../data/repositories/class_repository.dart';

class GetClassesUseCase {
  final ClassRepository _repository;

  GetClassesUseCase(this._repository);

  Future<List<ClassModel>> execute(String dosenId) {
    return _repository.getClassesByDosen(dosenId);
  }
}
