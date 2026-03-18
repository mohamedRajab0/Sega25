import 'package:flutter/widgets.dart';
import 'dart:convert';

ImageProvider? avatarProvider(String? path) {
  if (path == null || path.isEmpty) return null;

  // Handle base64 data URLs (data:image/png;base64,...)
  if (path.startsWith('data:image')) {
    final base64String = path.split(',')[1];
    final bytes = base64Decode(base64String);
    return MemoryImage(bytes);
  }

  // Handle network URLs
  if (path.startsWith('http')) {
    return NetworkImage(path);
  }

  return null;
}
