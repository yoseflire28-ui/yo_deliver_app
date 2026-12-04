import 'package:flutter/material.dart';

Widget supportImage(
  String path, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  ImageErrorWidgetBuilder? errorBuilder,
}) => SizedBox(
  width: width,
  height: height,
  child: const Icon(Icons.broken_image_outlined),
);
