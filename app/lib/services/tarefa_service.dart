import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/tarefa.dart';

/// Erro retornado pela API (status diferente do esperado), com a mensagem
/// amigável enviada pelo servidor no campo `erro`.
class ApiException implements Exception {
  final String mensagem;
  const ApiException(this.mensagem);

  @override
  String toString() => mensagem;
}

/// Service: camada mais baixa. Só encapsula os endpoints REST e converte
/// JSON <-> [Tarefa]. Não guarda estado.
class TarefaService {
  TarefaService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _headers = {'Content-Type': 'application/json; charset=UTF-8'};
  static const _timeout = Duration(seconds: 10);

  Uri get _colecao => Uri.parse('${ApiConfig.baseUrl}/tarefas');
  Uri _item(int id) => Uri.parse('${ApiConfig.baseUrl}/tarefas/$id');

  /// GET /tarefas -> 200
  Future<List<Tarefa>> listar() async {
    final response = await _client.get(_colecao).timeout(_timeout);
    if (response.statusCode == 200) {
      final lista = jsonDecode(response.body) as List<dynamic>;
      return lista
          .map((item) => Tarefa.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    throw ApiException(_mensagemDeErro(response, 'Falha ao carregar as tarefas.'));
  }

  /// POST /tarefas -> 201
  Future<Tarefa> criar(Tarefa tarefa) async {
    final response = await _client
        .post(_colecao, headers: _headers, body: jsonEncode(tarefa.toJson()))
        .timeout(_timeout);
    if (response.statusCode == 201) {
      return Tarefa.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }
    throw ApiException(_mensagemDeErro(response, 'Falha ao criar a tarefa.'));
  }

  /// PUT /tarefas/{id} -> 200
  Future<Tarefa> atualizar(Tarefa tarefa) async {
    final response = await _client
        .put(_item(tarefa.id!), headers: _headers, body: jsonEncode(tarefa.toJson()))
        .timeout(_timeout);
    if (response.statusCode == 200) {
      return Tarefa.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }
    throw ApiException(_mensagemDeErro(response, 'Falha ao atualizar a tarefa.'));
  }

  /// DELETE /tarefas/{id} -> 204 (200 também é aceito)
  Future<void> excluir(int id) async {
    final response = await _client.delete(_item(id)).timeout(_timeout);
    if (response.statusCode == 204 || response.statusCode == 200) return;
    throw ApiException(_mensagemDeErro(response, 'Falha ao excluir a tarefa.'));
  }

  /// Extrai a mensagem `{"erro": "..."}` enviada pela API, se existir.
  String _mensagemDeErro(http.Response response, String padrao) {
    try {
      final corpo = jsonDecode(response.body);
      if (corpo is Map<String, dynamic> && corpo['erro'] is String) {
        return corpo['erro'] as String;
      }
    } catch (_) {
      // corpo vazio ou não-JSON: usa a mensagem padrão
    }
    return padrao;
  }
}
