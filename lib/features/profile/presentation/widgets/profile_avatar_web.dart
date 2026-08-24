import 'dart:typed_data';
import 'package:flutter/material.dart';

Widget buildProfileAvatar({
  required String? path,
  required Uint8List? bytes,
  required double radius,
  Widget? fallback,
}) => CircleAvatar(
  radius: radius,
  backgroundImage: bytes == null ? null : MemoryImage(bytes),
  child: bytes == null ? fallback : null,
);
