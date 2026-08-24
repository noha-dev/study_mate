import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'profile_avatar_io.dart'
    if (dart.library.html) 'profile_avatar_web.dart'
    as platform;

Widget profileAvatar({
  required String? path,
  required Uint8List? bytes,
  required double radius,
  Widget? fallback,
}) => platform.buildProfileAvatar(
  path: path,
  bytes: bytes,
  radius: radius,
  fallback: fallback,
);
