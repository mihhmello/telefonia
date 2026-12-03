import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:telefonia_app/services/viacep_service.dart';

void main() {
  test('consulta CEP e monta endereço', () async {
    final service = ViaCepService(client: MockClient((request) async {
      expect(request.url.toString(), 'https://viacep.com.br/ws/01001000/json/');
      return http.Response.bytes(
        utf8.encode('{"logradouro":"Praça da Sé","bairro":"Sé","localidade":"São Paulo","uf":"SP"}'),
        200,
      );
    }));
    expect((await service.lookup('01001-000')).formatted,
        'Praça da Sé, Sé, São Paulo - SP');
  });

  test('rejeita CEP inválido antes da requisição', () async {
    final service = ViaCepService(client: MockClient((_) async => http.Response('{}', 200)));
    await expectLater(service.lookup('123'), throwsA(isA<ViaCepException>()));
  });

  test('informa CEP inexistente e falha de rede', () async {
    final missing = ViaCepService(client: MockClient((_) async => http.Response('{"erro":true}', 200)));
    await expectLater(missing.lookup('01001000'), throwsA(isA<ViaCepException>()));
    final offline = ViaCepService(client: MockClient((_) async => throw Exception('offline')));
    await expectLater(offline.lookup('01001000'), throwsA(isA<ViaCepException>()));
  });
}
