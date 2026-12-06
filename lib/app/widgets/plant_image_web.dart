import 'package:flutter/material.dart';

Widget buildLocalPlantImage(String path, Widget fallback) {
  if (path.startsWith('http://') ||
      path.startsWith('https://') ||
      path.startsWith('blob:')) {
    return Image.network(
      path,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => fallback,
    );
  }
  return fallback;
}
