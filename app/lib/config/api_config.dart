
import 'package:flutter/foundation.dart';

/// Configuração do endereço da API REST.
class ApiConfig {
  const ApiConfig._();

  static const String _urlDefinida =
      String.fromEnvironment('API_URL');

  static const String _urlProducao =
      'https://gerenciador-tarefas-api-emax.onrender.com';

  static String get baseUrl {
    if (_urlDefinida.isNotEmpty) {
      return _urlDefinida;
    }

    return _urlProducao;
  }
}
