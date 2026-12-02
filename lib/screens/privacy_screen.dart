import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/l10n.dart';
import '../core/theme.dart';

const _privacyUrl =
    'https://sites.google.com/view/gta-6-compan/%D8%A7%D9%84%D8%B5%D9%81%D8%AD%D8%A9-%D8%A7%D9%84%D8%B1%D8%A6%D9%8A%D8%B3%D9%8A%D8%A9';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  Future<void> _openLink(BuildContext context) async {
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(_privacyUrl),
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      debugPrint('Privacy link error: $e');
    }

    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the link')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Privacy Policy'))),
      body: SafeArea(
        child: SingleChildScrollView(
          // 100 lta7t bach l-banner ma yghttich l-button
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.tr('privacy_body'),
                style: TextStyle(
                  fontSize: 14.5,
                  height: 1.6,
                  color: p.textSoft,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => _openLink(context),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.pink,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.open_in_new_rounded),
                label: Text(context.tr('Privacy Policy')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}