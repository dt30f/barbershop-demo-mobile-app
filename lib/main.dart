import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'src/app/mobile_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('sr_RS');
  runApp(const MobileApp());
}
