import 'package:flutter/material.dart';

import 'app.dart';
import 'controllers/app_controller.dart';
import 'data/app_database.dart';
import 'repositories/telefonia_repository.dart';
import 'repositories/user_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Uma única conexão SQLite é compartilhada pelos repositórios.
  final database = AppDatabase();
  final controller = AppController(
    repository: TelefoniaRepository(database),
    userRepository: UserRepository(database),
  );
  controller.initialize();

  // O main monta as dependências; MyApp cuida apenas da aplicação visual.
  runApp(MyApp(controller: controller));
}
