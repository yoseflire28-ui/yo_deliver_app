import 'package:flutter/material.dart';

import 'support_image_stub.dart'
    if (dart.library.io) 'support_image_io.dart'
    if (dart.library.html) 'support_image_web.dart'
    as platform;

Widget supportImage(
  String path, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  ImageErrorWidgetBuilder? errorBuilder,
}) => platform.supportImage(
  path,
  width: width,
  height: height,
  fit: fit,
  errorBuilder: errorBuilder,
);
