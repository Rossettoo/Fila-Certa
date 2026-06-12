import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/services/api_service.dart';
import 'core/services/local_storage_service.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'features/inscricoes/providers/inscricoes_provider.dart';
import 'features/inscricoes/screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final notificationService = NotificationService();
  await notificationService.initialize();
  runApp(FilaCertaApp(notificationService: notificationService));
}

class FilaCertaApp extends StatelessWidget {
  const FilaCertaApp({required this.notificationService, super.key});

  final NotificationService notificationService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiService>(create: (_) => ApiService()),
        Provider<LocalStorageService>(create: (_) => LocalStorageService()),
        Provider<NotificationService>.value(value: notificationService),
        ChangeNotifierProxyProvider3<
          ApiService,
          LocalStorageService,
          NotificationService,
          InscricoesProvider
        >(
          create: (context) => InscricoesProvider(
            apiService: context.read<ApiService>(),
            storageService: context.read<LocalStorageService>(),
            notificationService: context.read<NotificationService>(),
          ),
          update:
              (_, apiService, storageService, notificationService, previous) =>
                  previous ??
                  InscricoesProvider(
                    apiService: apiService,
                    storageService: storageService,
                    notificationService: notificationService,
                  ),
        ),
      ],
      child: MaterialApp(
        title: 'FilaCerta',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const HomeScreen(),
      ),
    );
  }
}
