import '../../core/domain/entities/driver.dart';
import '../../admin/infra/models/driver_model.dart';

typedef DriverAssignment = Driver;

extension DriverAssignmentExtension on DriverAssignment {
  static DriverAssignment fromMap(String id, Map<String, dynamic> map) => DriverModel.fromMap(id, map);
}
