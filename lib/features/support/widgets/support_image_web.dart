import 'package:flutter/material.dart';

Widget supportImage(
  String path, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  ImageErrorWidgetBuilder? errorBuilder,
}) => Image.network(
  path,
  width: width,
  height: height,
  fit: fit,
  errorBuilder: errorBuilder,
);
