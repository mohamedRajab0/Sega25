import 'dart:io';
import 'package:flutter/widgets.dart';

ImageProvider? avatarProvider(String? path) {
  if (path == null || path.isEmpty) return null;
  return FileImage(File(path));
}
