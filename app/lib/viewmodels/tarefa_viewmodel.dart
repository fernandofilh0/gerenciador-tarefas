import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/tarefa.dart';
import '../services/tarefa_service.dart';

enum FiltroTarefas { todas, pendentes, concluidas }

/// ViewModel: guarda o estado da tela, aplica a lógica e expõe "comandos"
/// para a View. Estende [ChangeNotifier]; a View o observa via Provider.
///
/// Os comandos que podem falhar devolvem `String?`: `null` = sucesso,
/// texto = mensagem de erro para a View exibir (ex.: em um SnackBar).
class TarefaViewModel extends ChangeNotifier {
  TarefaViewModel({TarefaService? service})
      : _service = service ?? TarefaService();

  final TarefaService _service;

  final List<Tarefa> _tarefas = [];
  bool _carregando = false;
  String? _erro;
  bool _ordenarPorTitulo = false;

  List<Tarefa> get tarefas => List.unmodifiable(_tarefas);
  bool get carregando => _carregando;
  String? get erro => _erro;
  bool get ordenarPorTitulo => _ordenarPorTitulo;

  /// Lista pronta para exibição: aplica o filtro (aba) e a ordenação.
  List<Tarefa> filtrar(FiltroTarefas filtro) {
    final base = switch (filtro) {
      FiltroTarefas.todas => _tarefas,
      FiltroTarefas.pendentes => _tarefas.where((t) => !t.concluida),
      FiltroTarefas.concluidas => _tarefas.where((t) => t.concluida),
    };
    final lista = base.toList();
    if (_ordenarPorTitulo) {
      lista.sort(
        (a, b) => a.titulo.toLowerCase().compareTo(b.titulo.toLowerCase()),
      );
    }
    return lista;
  }

  void alternarOrdenacao() {
    _ordenarPorTitulo = !_ordenarPorTitulo;
    notifyListeners();
  }

  /// Regra de negócio: não aceitar título repetido (ignora maiúsculas).
  bool existeTitulo(String titulo, {int? ignorarId}) {
    final alvo = titulo.trim().toLowerCase();
    return _tarefas.any(
      (t) => t.id != ignorarId && t.titulo.trim().toLowerCase() == alvo,
    );
  }

  /// GET: busca as tarefas na API.
  Future<void> carregar() async {
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      final lista = await _service.listar();
      _tarefas
        ..clear()
        ..addAll(lista);
    } catch (e) {
      _erro = _mensagemDe(e);
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  /// POST (sem id) ou PUT (com id).
  Future<String?> salvar(Tarefa tarefa) async {
    try {
      final salva = tarefa.id == null
          ? await _service.criar(tarefa)
          : await _service.atualizar(tarefa);
      final indice = _tarefas.indexWhere((t) => t.id == salva.id);
      if (indice >= 0) {
        _tarefas[indice] = salva;
      } else {
        _tarefas.add(salva);
      }
      notifyListeners();
      return null;
    } catch (e) {
      return _mensagemDe(e);
    }
  }

  Future<String?> alternarConclusao(Tarefa tarefa) {
    return salvar(tarefa.copyWith(concluida: !tarefa.concluida));
  }

  // ---- Exclusão com "Desfazer" -------------------------------------------
  // 1) removerLocal: tira o item da lista na hora (exigência do Dismissible);
  // 2) restaurarLocal: se o usuário tocar em "Desfazer", devolve ao mesmo lugar;
  // 3) confirmarExclusao: só então chama DELETE na API.

  int removerLocal(Tarefa tarefa) {
    final indice = _tarefas.indexWhere((t) => t.id == tarefa.id);
    if (indice >= 0) {
      _tarefas.removeAt(indice);
      notifyListeners();
    }
    return indice;
  }

  void restaurarLocal(Tarefa tarefa, int indice) {
    final posicao = (indice < 0 || indice > _tarefas.length)
        ? _tarefas.length
        : indice;
    _tarefas.insert(posicao, tarefa);
    notifyListeners();
  }

  Future<String?> confirmarExclusao(Tarefa tarefa) async {
    try {
      await _service.excluir(tarefa.id!);
      return null;
    } catch (e) {
      final mensagem = _mensagemDe(e);
      await carregar(); // a API é a fonte da verdade: ressincroniza a lista
      return mensagem;
    }
  }

  String _mensagemDe(Object e) {
    if (e is ApiException) return e.mensagem;
    if (e is TimeoutException) return 'A API demorou demais para responder.';
    if (e is FormatException) return 'A API retornou uma resposta inesperada.';
    return 'Não foi possível comunicar com a API. Verifique se ela está em execução.';
  }
}
