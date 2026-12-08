import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'viewmodels/tarefa_viewmodel.dart';
import 'views/lista_tarefas_page.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        // Cria o ViewModel uma única vez e já dispara o GET inicial.
        ChangeNotifierProvider(create: (_) => TarefaViewModel()..carregar()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gerenciador de Tarefas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const ListaTarefasPage(),
    );
  }
}
