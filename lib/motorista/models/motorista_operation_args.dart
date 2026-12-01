import '../../core/domain/entities/driver.dart';

class MotoristaOperationArgs {
  const MotoristaOperationArgs({
    required this.assignment,
    this.activeTripId,
  });

  final Driver assignment;
  final String? activeTripId;
}
