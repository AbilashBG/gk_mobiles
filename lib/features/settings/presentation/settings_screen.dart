import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/localization/app_strings.dart';
import '../../ledger/application/shop_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({required this.strings, super.key});

  final AppStrings strings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(strings.language),
                subtitle: Text(
                  language == 'ta' ? strings.tamil : strings.english,
                ),
              ),
              RadioGroup<String>(
                groupValue: language,
                onChanged: (value) {
                  if (value != null) {
                    ref.read(languageProvider.notifier).setLanguage(value);
                  }
                },
                child: Column(
                  children: [
                    RadioListTile<String>(
                      value: 'en',
                      title: Text(strings.english),
                      secondary: const Icon(Icons.translate),
                    ),
                    RadioListTile<String>(
                      value: 'ta',
                      title: Text(strings.tamil),
                      secondary: const Icon(Icons.translate),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: Image.asset(
                  'assets/images/gk_mobile_shop_logo.png',
                  height: 190,
                  fit: BoxFit.contain,
                  semanticLabel: strings.appName,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.storage_outlined),
                title: Text(strings.appName),
                subtitle: const Text('Offline storage · SQLite · INR (₹)'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
