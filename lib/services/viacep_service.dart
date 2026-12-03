import 'dart:convert';

import 'package:http/http.dart' as http;

class ViaCepException implements Exception {
  const ViaCepException(this.message);
  final String message;
  @override
  String toString() => message;
}

class ViaCepAddress {
  const ViaCepAddress({required this.logradouro, required this.bairro, required this.localidade, required this.uf});
  final String logradouro;
  final String bairro;
  final String localidade;
  final String uf;

  String get formatted => [
    logradouro,
    bairro,
    [localidade, uf].where((part) => part.isNotEmpty).join(' - '),
  ].where((part) => part.isNotEmpty).join(', ');
}

class ViaCepService {
  ViaCepService({http.Client? client}) : _client = client ?? http.Client(), _ownsClient = client == null;
  final http.Client _client;
  final bool _ownsClient;

  Future<ViaCepAddress> lookup(String cep) async {
    final digits = cep.replaceAll(RegExp(r'\D'), '');
    if (!RegExp(r'^\d{8}$').hasMatch(digits)) {
      throw const ViaCepException('Informe um CEP com 8 dígitos.');
    }
    try {
      final response = await _client.get(Uri.https('viacep.com.br', '/ws/$digits/json/'))
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) {
        throw const ViaCepException('Não foi possível consultar o CEP. Tente novamente.');
      }
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      if (body is! Map<String, dynamic>) {
        throw const ViaCepException('Resposta inválida do ViaCEP.');
      }
      if (body['erro'] == true) {
        throw const ViaCepException('CEP não encontrado.');
      }
      return ViaCepAddress(
        logradouro: body['logradouro'] as String? ?? '',
        bairro: body['bairro'] as String? ?? '',
        localidade: body['localidade'] as String? ?? '',
        uf: body['uf'] as String? ?? '',
      );
    } on ViaCepException {
      rethrow;
    } catch (_) {
      throw const ViaCepException('Falha na consulta. Verifique a conexão e tente novamente.');
    }
  }

  void close() {
    if (_ownsClient) _client.close();
  }
}
