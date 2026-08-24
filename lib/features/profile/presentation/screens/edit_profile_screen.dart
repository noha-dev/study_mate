import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:study_mate/core/storage/hive_models.dart';
import 'package:study_mate/core/storage/hive_storage.dart';
import 'package:study_mate/features/profile/presentation/widgets/profile_avatar.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  late final TextEditingController emailController;
  String? imagePath;
  Uint8List? imageBytes;

  @override
  void initState() {
    super.initState();
    final profile = HiveProfileRepository().read();
    nameController = TextEditingController(text: profile.name);
    emailController = TextEditingController(text: profile.email);
    imagePath = profile.imagePath;
    imageBytes = profile.imageBytes;
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file != null) {
      final bytes = await file.readAsBytes();
      setState(() {
        imagePath = file.path;
        imageBytes = bytes;
      });
    }
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    final repository = HiveProfileRepository();
    final current = repository.read();
    await repository.save(
      UserProfileModel(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        imagePath: imagePath,
        imageBytes: imageBytes,
        darkMode: current.darkMode,
        totalStudyHours: current.totalStudyHours,
        completedTasks: current.completedTasks,
        subjectsCount: current.subjectsCount,
        pomodoroSessions: current.pomodoroSessions,
      ),
    );
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Stack(
                children: [
                  profileAvatar(
                    path: imagePath,
                    bytes: imageBytes,
                    radius: 52,
                    fallback: const Icon(Icons.person, size: 48),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: IconButton.filled(
                      onPressed: pickImage,
                      icon: const Icon(Icons.camera_alt),
                    ),
                  ),
                ],
              ),
            ),
            TextButton.icon(
              onPressed: imagePath == null
                  ? null
                  : () => setState(() => imagePath = null),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Remove image'),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Username',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) => value == null || value.trim().length < 3
                  ? 'Use at least 3 characters'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email address',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              validator: (value) {
                final email = value?.trim() ?? '';
                if (email.isEmpty) return null;
                return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
                    ? null
                    : 'Enter a valid email';
              },
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: save,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save profile'),
            ),
          ],
        ),
      ),
    );
  }
}
