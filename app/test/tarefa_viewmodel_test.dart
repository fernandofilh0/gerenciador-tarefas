import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciador_tarefas/services/tarefa_service.dart';
import 'package:gerenciador_tarefas/viewmodels/tarefa_viewmodel.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response _json(Object corpo, int status) => http.Response(
      jsonEncode(corpo),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

TarefaViewModel _criarViewModel(MockClientHandler handler) {
  return TarefaViewModel(service: TarefaService(client: MockClient(handler)));
}

final _dados = [
  {'id': 1, 'titulo': 'Estudar Flutter', 'descricao': '', 'concluida': false},
  {'id': 2, 'titulo': 'Escrever README', 'descricao': 'pronto', 'concluida': true},
];

void main() {
  test('carregar preenche a lista a partir da API (GET)', () async {
    final vm = _criarViewModel((_) async => _json(_dados, 200));

    await vm.carregar();

    expect(vm.carregando, isFalse);
    expect(vm.erro, isNull);
    expect(vm.tarefas.length, 2);
  });

  test('filtrar separa pendentes de concluídas e ordena de A a Z', () async {
    final vm = _criarViewModel((_) async => _json(_dados, 200));
    await vm.carregar();

    expect(vm.filtrar(FiltroTarefas.pendentes).single.titulo, 'Estudar Flutter');
    expect(vm.filtrar(FiltroTarefas.concluidas).single.titulo, 'Escrever README');

    vm.alternarOrdenacao();
    expect(vm.filtrar(FiltroTarefas.todas).first.titulo, 'Escrever README');
  });

  test('existeTitulo ignora maiúsculas e o próprio id', () async {
    final vm = _criarViewModel((_) async => _json(_dados, 200));
    await vm.carregar();

    expect(vm.existeTitulo('  estudar flutter '), isTrue);
    expect(vm.existeTitulo('estudar flutter', ignorarId: 1), isFalse);
    expect(vm.existeTitulo('Outra coisa'), isFalse);
  });

  test('erro da API vira mensagem amigável no ViewModel', () async {
    final vm = _criarViewModel((_) async => _json({'erro': 'falhou'}, 500));

    await vm.carregar();

    expect(vm.erro, 'falhou');
    expect(vm.tarefas, isEmpty);
  });

  test('falha de rede também vira mensagem (sem lançar exceção)', () async {
    final vm = _criarViewModel((_) async => throw http.ClientException('sem rede'));

    await vm.carregar();

    expect(vm.erro, contains('API'));
  });

  test('remover localmente e desfazer devolve o item à posição original', () async {
    final vm = _criarViewModel((_) async => _json(_dados, 200));
    await vm.carregar();
    final primeira = vm.tarefas.first;

    final indice = vm.removerLocal(primeira);
    expect(vm.tarefas.length, 1);

    vm.restaurarLocal(primeira, indice);
    expect(vm.tarefas.first.id, primeira.id);
    expect(vm.tarefas.length, 2);
  });
}
