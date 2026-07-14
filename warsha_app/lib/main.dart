import 'package:flutter/material.dart';
import 'package:warsha_app/app.dart';
import 'package:warsha_app/core/services/push_notification_service.dart';
import 'package:warsha_app/injection_container.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  await PushNotificationService.instance.initializeFirebase();
  runApp(const WarshaApp());
}
