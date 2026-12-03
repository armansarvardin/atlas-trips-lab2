import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import 'settings_model.dart';

class PhotoPanel extends StatefulWidget {
  const PhotoPanel({super.key});
  @override
  State<PhotoPanel> createState() => _PhotoPanelState();
}

class _PhotoPanelState extends State<PhotoPanel> {
  bool busy = false;
  void message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  Future<bool> cameraAllowed() async {
    final status = await Permission.camera.request();
    if (!mounted) return false;
    if (status.isGranted) return true;
    if (status.isPermanentlyDenied) {
      final open = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Camera access is off'),
          content: const Text(
            'Allow camera access in Settings to take a profile photo. You can also choose a photo from your gallery.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Open settings'),
            ),
          ],
        ),
      );
      if (open == true) await openAppSettings();
    } else {
      message(
        status.isRestricted
            ? 'Camera access is restricted on this device.'
            : 'Camera permission is needed to take a photo.',
      );
    }
    return false;
  }

  Future<void> pick(ImageSource source) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      if (source == ImageSource.camera && !await cameraAllowed()) return;
      if (!mounted) return;
      final image = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (image == null || !mounted) return;
      final directory = await getApplicationDocumentsDirectory();
      final target = File('${directory.path}/avatar.jpg');
      await image.saveTo('${target.path}.tmp');
      await File('${target.path}.tmp').rename(target.path);
      await FileImage(target).evict();
      if (mounted) await context.read<SettingsModel>().setAvatar(target.path);
    } catch (_) {
      if (mounted) message('Could not save the photo. Please try again.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = context.watch<SettingsModel>().avatar;
    final photo = path != null && File(path).existsSync()
        ? FileImage(File(path))
        : null;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Center(
            child: CircleAvatar(
              radius: 48,
              backgroundImage: photo,
              child: photo == null ? const Text('U') : null,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: busy ? null : () => pick(ImageSource.camera),
            icon: const Icon(Icons.photo_camera),
            label: const Text('Take photo'),
          ),
          OutlinedButton(
            onPressed: busy ? null : () => pick(ImageSource.gallery),
            child: const Text('Choose photo'),
          ),
        ],
      ),
    );
  }
}
