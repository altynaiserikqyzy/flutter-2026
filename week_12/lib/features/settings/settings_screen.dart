import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth/auth_model.dart';
import '../users/users_model.dart';
import 'settings_model.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _picker = ImagePicker();
  String? _photoPath;
  @override
  void initState() {
    super.initState();
    _readPhoto();
  }

  Future<void> _readPhoto() async {
    final path = await SharedPreferencesAsync().getString('avatarPath');
    if (mounted) setState(() => _photoPath = path);
  }

  Future<void> _choose(ImageSource source) async {
    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      switch (status) {
        case PermissionStatus.granted:
          break;
        case PermissionStatus.denied:
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Camera permission is needed to take a photo.'),
              ),
            );
          }
          return;
        case PermissionStatus.permanentlyDenied:
          if (!mounted) return;
          final open = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Camera permission denied'),
              content: const Text(
                'Allow camera access in Settings to take a profile photo.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Not now'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Open settings'),
                ),
              ],
            ),
          );
          if (open == true) await openAppSettings();
          return;
        case PermissionStatus.restricted:
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Camera access is restricted on this device.'),
              ),
            );
          }
          return;
        case PermissionStatus.limited:
          break;
        case PermissionStatus.provisional:
          break;
      }
    }
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;
    final directory = await getApplicationDocumentsDirectory();
    final saved = await File(picked.path).copy('${directory.path}/avatar.jpg');
    await SharedPreferencesAsync().setString('avatarPath', saved.path);
    if (!mounted) return;
    setState(() => _photoPath = saved.path);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final cities =
        context
            .watch<UsersModel>()
            .items
            .map((u) => u.address.city)
            .toSet()
            .toList()
          ..sort();
    final city = cities.contains(settings.city) ? settings.city : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const SizedBox(height: 20),
          Center(
            child: CircleAvatar(
              radius: 48,
              backgroundImage: _photoPath == null
                  ? null
                  : FileImage(File(_photoPath!)),
              child: _photoPath == null
                  ? const Icon(Icons.person, size: 48)
                  : null,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () => _choose(ImageSource.gallery),
                child: const Text('Choose photo'),
              ),
              TextButton(
                onPressed: () => _choose(ImageSource.camera),
                child: const Text('Take photo'),
              ),
            ],
          ),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.dark,
            onChanged: settings.setDark,
          ),
          ListTile(
            title: const Text('City filter'),
            trailing: DropdownButton<String?>(
              value: city,
              hint: const Text('All cities'),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('All cities'),
                ),
                ...cities.map(
                  (c) => DropdownMenuItem<String?>(value: c, child: Text(c)),
                ),
              ],
              onChanged: settings.setCity,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () async {
              await context.read<AuthModel>().logout();
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
