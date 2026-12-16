import '../datasources/firebase_student_data_source.dart';
import '../models/student_models.dart';

/// Data boundary for the read-only parent/student portal.
class StudentRepository {
  const StudentRepository(this._dataSource);

  final FirebaseStudentDataSource _dataSource;

  Future<StudentWorkspace> loadWorkspace() => _dataSource.loadWorkspace();
}
