import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/domain/entities/driver.dart';
import '../../../core/domain/entities/route.dart';
import '../../../core/domain/entities/van.dart';
import '../../motorista/models/queue_entry.dart';
import '../../motorista/services/firestore_paths.dart';
import '../infra/models/driver_model.dart';
import '../infra/models/route_model.dart';
import '../infra/models/van_model.dart';
import '../models/admin_trip.dart';

/// Acesso aos dados do admin no Cloud Firestore.
class AdminRemoteService {
  AdminRemoteService({FirebaseFirestore? firestore}) : _firestore = firestore;

  static const rotas = 'rotas';
  static const maxViagens = 20;

  final FirebaseFirestore? _firestore;

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  String newId(String prefixo) {
    final colecao = switch (prefixo) {
      'van' => FirestorePaths.vans,
      'rota' => rotas,
      _ => FirestorePaths.motoristas,
    };
    return _db.collection(colecao).doc().id;
  }

  // ---------------------------------------------------------------- Vans

  Stream<List<Van>> watchVehicles() {
    return _db.collection(FirestorePaths.vans).snapshots().map(
          (snap) => snap.docs.map((d) => VanModel.fromMap(d.id, d.data())).toList()
            ..sort((a, b) => a.vanNome.compareTo(b.vanNome)),
        );
  }

  Future<void> saveVehicle(Van vehicle) async {
    await _db
        .collection(FirestorePaths.vans)
        .doc(vehicle.id)
        .set(VanModel.toMap(vehicle), SetOptions(merge: true));
  }

  Future<void> deleteVehicle(String id) async {
    await _db.collection(FirestorePaths.vans).doc(id).delete();
  }

  // ---------------------------------------------------------------- Rotas

  Stream<List<VanRoute>> watchRoutes() {
    return _db.collection(rotas).snapshots().map(
          (snap) => snap.docs.map((d) => RouteModel.fromMap(d.id, d.data())).toList()
            ..sort((a, b) => a.codigo.compareTo(b.codigo)),
        );
  }

  Future<void> saveRoute(VanRoute route) async {
    await _db.collection(rotas).doc(route.id).set(RouteModel.toMap(route), SetOptions(merge: true));
  }

  Future<void> deleteRoute(String id) async {
    await _db.collection(rotas).doc(id).delete();
  }

  // ---------------------------------------------------------------- Motoristas

  Stream<List<Driver>> watchDrivers() {
    return _db.collection(FirestorePaths.motoristas).snapshots().map(
          (snap) => snap.docs.map((d) => DriverModel.fromMap(d.id, d.data())).toList()
            ..sort((a, b) => a.nome.compareTo(b.nome)),
        );
  }

  Future<void> saveDriver(Driver driver) async {
    await _db
        .collection(FirestorePaths.motoristas)
        .doc(driver.id)
        .set(DriverModel.toMap(driver), SetOptions(merge: true));
  }

  Future<void> deleteDriver(String id) async {
    await _db.collection(FirestorePaths.motoristas).doc(id).delete();
  }

  // ---------------------------------------------------------------- Dashboard

  Stream<List<QueueEntry>> watchQueue() {
    return _db.collectionGroup(FirestorePaths.entradas).snapshots().map(
          (snap) => snap.docs.map((d) => QueueEntry.fromMap(d.id, d.data())).toList(),
        );
  }

  Stream<List<AdminTrip>> watchRecentTrips() {
    return _db
        .collection(FirestorePaths.viagens)
        .orderBy('iniciadaEm', descending: true)
        .limit(maxViagens)
        .snapshots()
        .map((snap) => snap.docs.map((d) => AdminTrip.fromMap(d.id, d.data())).toList());
  }
}
