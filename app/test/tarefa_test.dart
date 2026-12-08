import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciador_tarefas/models/tarefa.dart';

void main() {
  group('Tarefa', () {
    test('fromJson converte um JSON válido', () {
      final tarefa = Tarefa.fromJson({
        'id': 1,
        'titulo': 'Estudar',
        'descricao': 'Dart',
        'concluida': true,
      });

      expect(tarefa.id, 1);
      expect(tarefa.titulo, 'Estudar');
      expect(tarefa.descricao, 'Dart');
      expect(tarefa.concluida, isTrue);
    });

    test('fromJson lança FormatException quando faltam campos ou os tipos estão errados', () {
      expect(() => Tarefa.fromJson({'id': 'x'}), throwsFormatException);
      expect(() => Tarefa.fromJson({}), throwsFormatException);
    });

    test('toJson não envia o id', () {
      const tarefa = Tarefa(id: 7, titulo: 'Teste', descricao: 'abc');
      expect(tarefa.toJson(), {
        'titulo': 'Teste',
        'descricao': 'abc',
        'concluida': false,
      });
    });

    test('copyWith altera só o que foi informado', () {
      const original = Tarefa(id: 2, titulo: 'A', descricao: 'B');
      final copia = original.copyWith(concluida: true);

      expect(copia.id, 2);
      expect(copia.titulo, 'A');
      expect(copia.concluida, isTrue);
    });
  });
}
