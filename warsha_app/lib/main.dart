import 'package:flutter/material.dart';
import 'package:warsha_app/app.dart';
import 'package:warsha_app/injection_container.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  runApp(const WarshaApp());
}
