import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';

Widget buildProfileAvatar({
  required String? path,
  required Uint8List? bytes,
  required double radius,
  Widget? fallback,
}) {
  ImageProvider<Object>? image;
  if (path != null && File(path).existsSync()) image = FileImage(File(path));
  image ??= bytes == null ? null : MemoryImage(bytes);
  return CircleAvatar(
    radius: radius,
    backgroundImage: image,
    child: image == null ? fallback : null,
  );
}
