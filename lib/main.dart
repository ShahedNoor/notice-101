import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/storage/shared_preferences_provider.dart';
import 'features/notices/data/notices_data_providers.dart';
import 'features/notices/domain/notices_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  EasyLocalization.logger.enableBuildModes = [];
  await initializeDateFormatting();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      // Riverpod 3 retries failed providers by default. Turn that off so the
      // error state shows and the user decides when to retry.
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        // The composition root: bind the domain contract to the data layer.
        noticesRepositoryProvider.overrideWith(
          (ref) => ref.watch(noticesRepositoryImplProvider),
        ),
      ],
      child: EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('bn')],
        fallbackLocale: const Locale('en'),
        path: 'assets/translations',
        child: const NoticeApp(),
      ),
    ),
  );
}
