import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';

import '../auth/auth_model.dart';

import 'user.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final a = user.address;
    final website = user.website;
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        children: [
          _row(Icons.badge_outlined, 'Username', '@${user.username}'),
          _row(
            Icons.email_outlined,
            'Email',
            user.email,
            onTap: () =>
                _open(context, Uri(scheme: 'mailto', path: user.email)),
          ),
          _row(
            Icons.phone_outlined,
            'Phone',
            user.phone,
            onTap: () =>
                _open(context, Uri(scheme: 'tel', path: user.phoneDigits)),
          ),
          if (website != null)
            _row(
              Icons.language,
              'Website',
              website,
              onTap: () => _open(
                context,
                Uri.parse(
                  website.startsWith('http') ? website : 'https://$website',
                ),
              ),
            ),
          if (kDebugMode)
            ListTile(
              leading: const Icon(Icons.copy),
              title: const Text('Copy token to clipboard'),
              onTap: () async {
                final token = await context.read<AuthModel>().copyableToken();
                if (token == null) return;
                await Clipboard.setData(ClipboardData(text: token));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Token is never displayed or logged.'),
                    ),
                  );
                }
              },
            ),
          _row(
            Icons.home_outlined,
            'Address',
            '${a.street}, ${a.suite}\n${a.city}, ${a.zipcode}',
          ),
          _row(Icons.place_outlined, 'Geo', '${a.geo.lat}, ${a.geo.lng}'),
          _row(
            Icons.business_outlined,
            'Company',
            '${user.company.name}\n"${user.company.catchPhrase}"\n${user.company.bs}',
          ),
        ],
      ),
    );
  }

  Future<void> _open(BuildContext context, Uri uri) async {
    final opened = await launchUrl(uri);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No app can open this link.')),
      );
    }
  }

  Widget _row(
    IconData icon,
    String label,
    String value, {
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(value),
      subtitle: Text(label),
      onTap: onTap,
    );
  }
}
