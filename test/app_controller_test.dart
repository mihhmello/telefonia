import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:telefonia_app/controllers/app_controller.dart';
import 'package:telefonia_app/models/agendamento_model.dart';
import 'package:telefonia_app/models/contrato_model.dart';
import 'package:telefonia_app/models/tecnico_model.dart';
import 'package:telefonia_app/models/user_model.dart';

import 'auth_helpers.dart';
import 'fixtures/avatar_image.dart';

void main() {
  sqfliteFfiInit();

  test(
    'controladores injetados recuperam cadastros e fotos após reabrir o SQLite',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'telefonia_controller_',
      );
      final path = p.join(directory.path, 'telefonia.db');
      final firstDatabase = testDatabase(path: path);
      final secondDatabase = testDatabase(path: path);
      AppController? first;
      AppController? second;

      try {
        first = await loggedAdmin(firstDatabase);
        var notifications = 0;
        first.addListener(() => notifications++);
        final tecnico = TecnicoModel(
          id: 't',
          nome: 'Ana',
          especialidade: 'IP',
          telefone: '42999991234',
          fotoUrl: '',
          foto: avatarImage,
        );
        final contrato = ContratoModel(
          id: 'c',
          numeroContrato: 'CT-01',
          cliente: 'Cliente',
          plano: 'Fibra',
          endereco: 'Rua A',
        );

        await first.addTecnico(tecnico);
        await first.addContrato(contrato);
        await first.addAgendamento(
          AgendamentoModel(
            id: 'a',
            tecnico: tecnico,
            contrato: contrato,
            dataHora: DateTime(2027, 1, 10, 14),
          ),
        );
        await first.saveUser(
          UserModel(
            id: 'u',
            nome: 'Consulta',
            localTrabalho: 'Filial',
            username: 'consulta',
            role: 'user',
            foto: avatarImage,
          ),
          password: 'SenhaConsulta123',
          creating: true,
        );
        expect(notifications, greaterThan(0));
        first.dispose();
        first = null;
        await firstDatabase.close();

        // Outra conexão, outros repositórios e outro controlador: nenhum dado vem da memória anterior.
        second = await loggedAdmin(secondDatabase);
        expect(second.tecnicos.single.nome, 'Ana');
        expect(second.tecnicos.single.foto, orderedEquals(avatarImage));
        expect(second.contratos.single.numeroContrato, 'CT-01');
        expect(second.agendamentos.single.tecnico.id, 't');
        expect(second.agendamentos.single.contrato.id, 'c');
        expect(second.agendamentos.single.dataHora, DateTime(2027, 1, 10, 14));
        expect(
          second.users.firstWhere((user) => user.id == 'u').foto,
          orderedEquals(avatarImage),
        );
        expect(
          await testUsers(secondDatabase)
              .authenticate('consulta', 'SenhaConsulta123'),
          isNotNull,
        );
      } finally {
        first?.dispose();
        second?.dispose();
        await firstDatabase.close();
        await secondDatabase.close();
        await directory.delete(recursive: true);
      }
    },
  );
}
