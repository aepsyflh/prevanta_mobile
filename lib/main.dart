import 'package:flutter/material.dart';
import 'package:prevanta_mobile/app/app.dart';
import 'package:prevanta_mobile/core/service/push_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PushNotificationService.instance.initialize(
    navigatorKey: PrevantaApp.navigatorKey,
  );
  runApp(const PrevantaApp());
}