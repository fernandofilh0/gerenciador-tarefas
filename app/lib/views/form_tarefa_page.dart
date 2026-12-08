import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/tarefa.dart';
import '../viewmodels/tarefa_viewmodel.dart';

/// Formulário de cadastro/edição. Não chama a API: valida os campos e
/// devolve a [Tarefa] pronta com `Navigator.pop`.
class FormTarefaPage extends StatefulWidget {
  const FormTarefaPage({super.key, this.tarefa});

  /// null = nova tarefa; preenchida = edição.
  final Tarefa? tarefa;

  @override
  State<FormTarefaPage> createState() => _FormTarefaPageState();
}

class _FormTarefaPageState extends State<FormTarefaPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _tituloController;
  late final TextEditingController _descricaoController;
  late bool _concluida;

  bool get _editando => widget.tarefa != null;

  @override
  void initState() {
    super.initState();
    _tituloController = TextEditingController(text: widget.tarefa?.titulo);
    _descricaoController = TextEditingController(text: widget.tarefa?.descricao);
    _concluida = widget.tarefa?.concluida ?? false;
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  String? _validarTitulo(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'Informe o título da tarefa';
    if (texto.length < 3) return 'O título deve ter pelo menos 3 caracteres';
    if (texto.length > 100) return 'O título deve ter no máximo 100 caracteres';
    final viewModel = context.read<TarefaViewModel>();
    if (viewModel.existeTitulo(texto, ignorarId: widget.tarefa?.id)) {
      return 'Já existe uma tarefa com esse título';
    }
    return null;
  }

  String? _validarDescricao(String? valor) {
    if ((valor?.trim().length ?? 0) > 500) {
      return 'A descrição deve ter no máximo 500 caracteres';
    }
    return null;
  }

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Tarefa(
        id: widget.tarefa?.id,
        titulo: _tituloController.text.trim(),
        descricao: _descricaoController.text.trim(),
        concluida: _concluida,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar tarefa' : 'Nova tarefa')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _tituloController,
                autofocus: !_editando,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  border: OutlineInputBorder(),
                ),
                validator: _validarTitulo,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descricaoController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Descrição (opcional)',
                  border: OutlineInputBorder(),
                ),
                validator: _validarDescricao,
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                title: const Text('Concluída'),
                value: _concluida,
                onChanged: (valor) => setState(() => _concluida = valor),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _salvar,
                icon: const Icon(Icons.save),
                label: Text(_editando ? 'Salvar alterações' : 'Cadastrar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
