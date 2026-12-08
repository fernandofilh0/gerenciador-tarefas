import 'package:flutter/material.dart';

import '../models/tarefa.dart';

/// Tela de detalhes: recebe a [Tarefa] pelo construtor.
class DetalheTarefaPage extends StatelessWidget {
  const DetalheTarefaPage({super.key, required this.tarefa});

  final Tarefa tarefa;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes da tarefa')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tarefa.titulo, style: tema.headlineSmall),
            const SizedBox(height: 12),
            Chip(
              avatar: Icon(tarefa.concluida ? Icons.check_circle : Icons.pending_actions),
              label: Text(tarefa.concluida ? 'Concluída' : 'Pendente'),
            ),
            const SizedBox(height: 16),
            Text('Descrição', style: tema.titleMedium),
            const SizedBox(height: 4),
            Text(tarefa.descricao.isEmpty ? 'Sem descrição.' : tarefa.descricao),
            const SizedBox(height: 16),
            Text('Código: ${tarefa.id ?? '-'}', style: tema.bodySmall),
          ],
        ),
      ),
    );
  }
}
