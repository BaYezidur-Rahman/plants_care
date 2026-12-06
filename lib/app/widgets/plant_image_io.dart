import 'dart:io';
import 'package:flutter/material.dart';

Widget buildLocalPlantImage(String path, Widget fallback) {
  final file = File(path);
  if (!file.existsSync()) return fallback;
  return Image.file(
    file,
    fit: BoxFit.cover,
    errorBuilder: (_, __, ___) => fallback,
  );
}
