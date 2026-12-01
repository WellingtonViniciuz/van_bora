import '../../motorista/services/connectivity_service.dart';
import 'firestore_passenger_source.dart';
import 'passenger_data_source.dart';
import 'passenger_location_service.dart';

/// Serviços do módulo do passageiro. Reaproveita o [ConnectivityService] já
/// criado para o motorista.
class PassageiroServices {
  PassageiroServices({
    required this.data,
    required this.connectivity,
    required this.location,
  });

  factory PassageiroServices.create({required ConnectivityService connectivity}) {
    return PassageiroServices(
      data: FirestorePassengerSource(),
      connectivity: connectivity,
      location: PassengerLocationService(),
    );
  }

  final PassengerDataSource data;
  final ConnectivityService connectivity;
  final PassengerLocationService location;
}
