import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciador_tarefas/models/tarefa.dart';
import 'package:gerenciador_tarefas/views/detalhe_tarefa_page.dart';

void main() {
  testWidgets('DetalheTarefaPage exibe os dados recebidos pelo construtor', (tester) async {
    const tarefa = Tarefa(
      id: 5,
      titulo: 'Escrever relatório',
      descricao: 'Fechar a seção de conclusão',
      concluida: true,
    );

    await tester.pumpWidget(const MaterialApp(home: DetalheTarefaPage(tarefa: tarefa)));

    expect(find.text('Escrever relatório'), findsOneWidget);
    expect(find.text('Fechar a seção de conclusão'), findsOneWidget);
    expect(find.text('Concluída'), findsOneWidget);
  });
}
