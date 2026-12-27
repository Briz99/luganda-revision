import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luganda_revision/app/app.dart';
import 'package:luganda_revision/app/providers.dart';
import 'package:luganda_revision/data/progress_store.dart';
import 'package:luganda_revision/data/reminder_service.dart';
import 'package:luganda_revision/data/settings_store.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final reminders = await LocalNotificationReminderService.create();
  runApp(
    ProviderScope(
      overrides: [
        progressStoreProvider.overrideWithValue(
          SharedPreferencesProgressStore(),
        ),
        settingsStoreProvider.overrideWithValue(
          SharedPreferencesSettingsStore(),
        ),
        reminderServiceProvider.overrideWithValue(reminders),
      ],
      child: const RevisionApp(),
    ),
  );
}
