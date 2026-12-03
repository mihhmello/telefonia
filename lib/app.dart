import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'controllers/app_controller.dart';
import 'routing/app_routes.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.controller});

  // A aplicação recebe o estado por construtor; não cria banco ou repositórios.
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    // A instância é de quem a injetou. Provider apenas a disponibiliza às telas.
    return ChangeNotifierProvider.value(
      value: controller,
      child: MaterialApp(
        title: 'Sistema Telefônico',
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('pt', 'BR'), // Idioma padrão
        ],
        theme: ThemeData(
          primarySwatch: Colors.orange,
          scaffoldBackgroundColor: Colors.grey[50],
        ),
        builder: (context, child) => Consumer<AppController>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (provider.loadError != null) {
              return Scaffold(
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(provider.loadError!),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: provider.initialize,
                        child: const Text('Tentar novamente'),
                      ),
                    ],
                  ),
                ),
              );
            }
            return child!;
          },
        ),
        initialRoute: '/',
        onGenerateRoute: AppRoutes.generate,
        onGenerateInitialRoutes: (name) => [
          AppRoutes.generate(RouteSettings(name: name)),
        ],
      ),
    );
  }
}
