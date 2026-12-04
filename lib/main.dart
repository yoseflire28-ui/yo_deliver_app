import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ErrorWidget.builder = (_) => const UnexpectedErrorView();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const YoDeliverApp());
}
