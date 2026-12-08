/// Model: representa uma tarefa. Não conhece View, ViewModel nem API.
class Tarefa {
  final int? id; // null enquanto a tarefa ainda não foi criada na API
  final String titulo;
  final String descricao;
  final bool concluida;

  const Tarefa({
    this.id,
    required this.titulo,
    this.descricao = '',
    this.concluida = false,
  });

  /// Converte o JSON da API em [Tarefa] usando pattern matching (Dart 3),
  /// validando chaves e tipos ao mesmo tempo.
  factory Tarefa.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'id': int id,
        'titulo': String titulo,
        'descricao': String descricao,
        'concluida': bool concluida,
      } =>
        Tarefa(
          id: id,
          titulo: titulo,
          descricao: descricao,
          concluida: concluida,
        ),
      _ => throw const FormatException('Tarefa com formato inválido.'),
    };
  }

  /// O `id` não é enviado: ele vai na URL (PUT) ou é gerado pela API (POST).
  Map<String, dynamic> toJson() => {
        'titulo': titulo,
        'descricao': descricao,
        'concluida': concluida,
      };

  Tarefa copyWith({String? titulo, String? descricao, bool? concluida}) {
    return Tarefa(
      id: id,
      titulo: titulo ?? this.titulo,
      descricao: descricao ?? this.descricao,
      concluida: concluida ?? this.concluida,
    );
  }
}
