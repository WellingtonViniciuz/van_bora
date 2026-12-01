import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app/van_bora_app.dart';
import 'motorista/services/motorista_services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  final services = await MotoristaServices.create();
  runApp(VanBoraApp(services: services));
}
