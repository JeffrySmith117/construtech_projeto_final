import 'dart:convert';
import 'package:http/http.dart' as http;

/// Modelo de resposta da API ViaCEP.
class CepData {
  final String cep;
  final String logradouro;
  final String bairro;
  final String localidade;
  final String uf;

  CepData({
    required this.cep,
    required this.logradouro,
    required this.bairro,
    required this.localidade,
    required this.uf,
  });

  /// Constrói CepData a partir do JSON retornado pela API.
  factory CepData.fromJson(Map<String, dynamic> json) {
    return CepData(
      cep: json['cep'] as String? ?? '',
      logradouro: json['logradouro'] as String? ?? '',
      bairro: json['bairro'] as String? ?? '',
      localidade: json['localidade'] as String? ?? '',
      uf: json['uf'] as String? ?? '',
    );
  }
}

/// Serviço de consumo de APIs REST externas.
/// Utiliza a API ViaCEP (https://viacep.com.br) para consulta de endereços.
class ApiService {
  static const String _viacepBase = 'https://viacep.com.br/ws';

  /// Consulta endereço pelo CEP utilizando a API ViaCEP.
  ///
  /// Lança [Exception] com mensagem descritiva em caso de falha.
  /// Retorna [CepData] com os dados do endereço em caso de sucesso.
  static Future<CepData> fetchCep(String cep) async {
    // Remove formatação do CEP (traços, espaços)
    final cepLimpo = cep.replaceAll(RegExp(r'\D'), '');

    if (cepLimpo.length != 8) {
      throw Exception('CEP deve conter 8 dígitos numéricos.');
    }

    final uri = Uri.parse('$_viacepBase/$cepLimpo/json/');

    try {
      // Realiza a requisição HTTP assíncrona com timeout de 10 segundos
      final response = await http.get(uri).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception(
              'Tempo de conexão esgotado. Verifique sua internet.');
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;

        // ViaCEP retorna {"erro": true} para CEPs não encontrados
        if (data['erro'] == true) {
          throw Exception('CEP não encontrado na base de dados.');
        }

        return CepData.fromJson(data);
      } else {
        throw Exception(
            'Falha na requisição. Código: ${response.statusCode}');
      }
    } on Exception {
      rethrow; // Repassa exceções já formatadas
    } catch (e) {
      throw Exception('Erro de conexão: verifique sua internet.');
    }
  }
}
