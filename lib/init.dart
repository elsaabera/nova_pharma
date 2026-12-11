
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:async';
import 'package:nova_pos/core/services/network_service.dart';


Future<void> initializeApp() async {
  
  await Hive.initFlutter();

  await Hive.openBox('invoices');
  await Hive.openBox('products');
  await Hive.openBox('settings');
  unawaited(NetworkService().initialize());
}

