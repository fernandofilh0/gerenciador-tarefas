import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/tarefa.dart';
import '../viewmodels/tarefa_viewmodel.dart';
import 'detalhe_tarefa_page.dart';
import 'form_tarefa_page.dart';

/// View principal. Só exibe o estado do [TarefaViewModel] e repassa os
/// eventos do usuário para ele. O estado puramente local (aba selecionada)
/// continua em `setState`.
class ListaTarefasPage extends StatefulWidget {
  const ListaTarefasPage({super.key});

  @override
  State<ListaTarefasPage> createState() => _ListaTarefasPageState();
}

class _ListaTarefasPageState extends State<ListaTarefasPage> {
  int _abaAtual = 0;

  static const _filtros = FiltroTarefas.values;
  static const _titulos = ['Todas', 'Pendentes', 'Concluídas'];

  void _mostrarMensagem(String texto, {bool erro = false}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(texto),
        backgroundColor: erro ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  /// Abre o formulário (Navigator.push) e recebe a [Tarefa] de volta
  /// (Navigator.pop). Quem fala com a API é o ViewModel.
  Future<void> _abrirFormulario([Tarefa? tarefa]) async {
    final viewModel = context.read<TarefaViewModel>();
    final resultado = await Navigator.push<Tarefa>(
      context,
      MaterialPageRoute(builder: (_) => FormTarefaPage(tarefa: tarefa)),
    );
    if (resultado == null || !mounted) return;

    final erro = await viewModel.salvar(resultado);
    if (!mounted) return;
    _mostrarMensagem(
      erro ?? (tarefa == null ? 'Tarefa criada!' : 'Tarefa atualizada!'),
      erro: erro != null,
    );
  }

  Future<void> _alternarConclusao(TarefaViewModel viewModel, Tarefa tarefa) async {
    final erro = await viewModel.alternarConclusao(tarefa);
    if (erro != null && mounted) _mostrarMensagem(erro, erro: true);
  }

  /// Remove da lista na hora e só chama o DELETE se o usuário não desfizer.
  void _excluir(TarefaViewModel viewModel, Tarefa tarefa) {
    final indice = viewModel.removerLocal(tarefa);
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger
        .showSnackBar(
          SnackBar(
            content: Text('"${tarefa.titulo}" removida'),
            action: SnackBarAction(
              label: 'Desfazer',
              onPressed: () => viewModel.restaurarLocal(tarefa, indice),
            ),
          ),
        )
        .closed
        .then((motivo) async {
      if (motivo == SnackBarClosedReason.action) return;
      final erro = await viewModel.confirmarExclusao(tarefa);
      if (erro != null && mounted) _mostrarMensagem(erro, erro: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TarefaViewModel>();
    final tarefas = viewModel.filtrar(_filtros[_abaAtual]);

    return Scaffold(
      appBar: AppBar(
        title: Text('Tarefas · ${_titulos[_abaAtual]}'),
        actions: [
          IconButton(
            tooltip: viewModel.ordenarPorTitulo ? 'Ordem original' : 'Ordenar de A a Z',
            icon: Icon(
              viewModel.ordenarPorTitulo ? Icons.format_list_numbered : Icons.sort_by_alpha,
            ),
            onPressed: viewModel.alternarOrdenacao,
          ),
          IconButton(
            tooltip: 'Recarregar',
            icon: const Icon(Icons.refresh),
            onPressed: viewModel.carregar,
          ),
        ],
      ),
      body: _corpo(viewModel, tarefas),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Nova tarefa',
        onPressed: () => _abrirFormulario(),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _abaAtual,
        onTap: (indice) => setState(() => _abaAtual = indice),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Todas'),
          BottomNavigationBarItem(icon: Icon(Icons.pending_actions), label: 'Pendentes'),
          BottomNavigationBarItem(icon: Icon(Icons.check_circle_outline), label: 'Concluídas'),
        ],
      ),
    );
  }

  Widget _corpo(TarefaViewModel viewModel, List<Tarefa> tarefas) {
    if (viewModel.carregando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (viewModel.erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 48),
              const SizedBox(height: 12),
              Text(viewModel.erro!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: viewModel.carregar,
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }
    if (tarefas.isEmpty) {
      return const Center(child: Text('Nenhuma tarefa por aqui.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: tarefas.length,
      separatorBuilder: (_, __) => const Divider(thickness: 1, indent: 8, endIndent: 8),
      itemBuilder: (context, indice) => _itemTarefa(context, viewModel, tarefas[indice]),
    );
  }

  Widget _itemTarefa(BuildContext context, TarefaViewModel viewModel, Tarefa tarefa) {
    return Dismissible(
      key: ValueKey(tarefa.id), // chave única: o id da tarefa
      direction: DismissDirection.horizontal,
      // Arrastar para a direita = editar
      background: Container(
        color: Colors.blue,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.edit, color: Colors.white),
      ),
      // Arrastar para a esquerda = excluir
      secondaryBackground: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direcao) async {
        if (direcao == DismissDirection.startToEnd) {
          await _abrirFormulario(tarefa);
          return false; // editar não remove o item da lista
        }
        return true;
      },
      onDismissed: (_) => _excluir(viewModel, tarefa),
      child: ListTile(
        leading: Checkbox(
          value: tarefa.concluida,
          onChanged: (_) => _alternarConclusao(viewModel, tarefa),
        ),
        title: Text(
          tarefa.titulo,
          style: tarefa.concluida
              ? const TextStyle(decoration: TextDecoration.lineThrough)
              : null,
        ),
        subtitle: tarefa.descricao.isEmpty
            ? null
            : Text(tarefa.descricao, maxLines: 1, overflow: TextOverflow.ellipsis),
        // Passagem de dados pelo construtor (Aula 08)
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => DetalheTarefaPage(tarefa: tarefa)),
        ),
      ),
    );
  }
}
