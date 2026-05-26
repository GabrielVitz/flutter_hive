import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  await Hive.initFlutter();

  await Hive.openBox("tarefas");
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: const TelaTarefas(),
    );
  }
}

class TelaTarefas extends StatefulWidget {
  const TelaTarefas({super.key});

  @override
  State<TelaTarefas> createState() => _TelaTarefasState();
}

class _TelaTarefasState extends State<TelaTarefas> {
  final TextEditingController _controladorTexto = TextEditingController();
  final _caixaTarefas = Hive.box('tarefas');
  List<Map<String, dynamic>> _tarefas = [];

  @override
  void initState() {
    super.initState();

    _carregarTarefas();
  }
  // ler dados / carregar os dados

  void _carregarTarefas() {
    final dados = _caixaTarefas.keys.map((chave) {
      final item = _caixaTarefas.get(chave);
      return {"chave": chave, "nome": item["nome"]};
    }).toList();

    setState(() {
      _tarefas = dados;
    });
  }

  // CRUD

  Future<void> _inserirTarefa() async {
    if (_controladorTexto.text.isNotEmpty) {
      // Só salva se não estiver vazio
      // O comando add() joga o texto na caixa e o Hive cria uma chave numérica automática
      await _caixaTarefas.add({"nome": _controladorTexto.text});
      _controladorTexto.clear(); // Limpa o campo de texto
      _carregarTarefas(); // Atualiza a tela com o novo item
    }
    //Apenas para voce visualizar no console o valor inserido
    var ultimoValor = _caixaTarefas.getAt(_caixaTarefas.length - 1);
    print(ultimoValor);
  }

  Future<void> _alterarTarefa(int chaveItem) async {
    if (_controladorTexto.text.isNotEmpty) {
      // O comando put() vai até a chave específica e substitui o texto velho pelo novo
      await _caixaTarefas.put(chaveItem, {"nome": _controladorTexto.text});
      _controladorTexto.clear();
      _carregarTarefas();
    }
  }

  Future<void> _excluirTarefa(int chaveItem) async {
    // O comando delete() remove permanentemente o item da caixa usando a chave dele
    await _caixaTarefas.delete(chaveItem);
    _carregarTarefas();
    // Mostra um aviso rápido na parte de baixo da tela
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Tarefa excluída!')));
  }

  // FUNÇÃO que vai carregar o formulario para eu inserir os dados :

  void _mostrarFormulario(BuildContext context, int? chaveItem) {
    // Se for alteração, preenche o campo com o texto atual da tarefa
    if (chaveItem != null) {
      final tarefaExistente = _tarefas.firstWhere(
        (element) => element['chave'] == chaveItem,
      );
      _controladorTexto.text = tarefaExistente['nome'];
    } else {
      _controladorTexto.clear(); // Se for nova, deixa o campo limpo
    }

    // modal de adicionar
    showModalBottomSheet(
      context: context,
      elevation: 5,
      isScrollControlled: true,
      builder: (_) => Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 15,
          left: 15,
          right: 15,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min, // Ocupa só o espaço necessário
          children: [
            TextField(
              // Campo para o usuário digitar
              controller: _controladorTexto,
              decoration: const InputDecoration(hintText: 'Nome da tarefa'),
            ),
            const SizedBox(height: 10), // Espaço em branco
            ElevatedButton(
              // Botão principal
              onPressed: () {
                // Se não tem chave, é para criar. Se tem, é para atualizar.
                if (chaveItem == null) {
                  _inserirTarefa();
                } else {
                  _alterarTarefa(chaveItem);
                }
                Navigator.of(context).pop(); // Fecha o formulário
              },
              child: Text(chaveItem == null ? 'Criar Novo' : 'Atualizar'),
            ),
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  @override // Reescreve o método da classe pai
  Widget build(BuildContext context) {
    // Método que desenha a tela
    return Scaffold(
      // Estrutura base da tela
      appBar: AppBar(
        // Barra do topo
        title: const Text('Estudo Dirigido - Hive'),
      ),

      // O corpo da tela verifica: a lista está vazia?
      body: _tarefas.isEmpty
          ? const Center(
              child: Text(
                'Nenhuma tarefa ainda.',
                style: TextStyle(fontSize: 18),
              ),
            ) // Se sim, mostra isso
          // Se não estiver vazia, cria uma lista rolável (ListView)
          : ListView.builder(
              itemCount: _tarefas.length, // Quantos itens existem
              itemBuilder: (_, index) {
                // Como desenhar cada item
                final tarefaAtual = _tarefas[index];

                return Card(
                  // Caixa com sombra para agrupar a informação
                  margin: const EdgeInsets.all(10),
                  elevation: 3,
                  child: ListTile(
                    // Linha pré-formatada com título e ícones
                    title: Text(tarefaAtual['nome']), // Mostra o nome da tarefa
                    trailing: Row(
                      // Lado direito do ListTile
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Botão de Alterar (Ícone de lápis)
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () =>
                              _mostrarFormulario(context, tarefaAtual['chave']),
                        ),
                        // Botão de Excluir (Ícone de lixeira)
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _excluirTarefa(tarefaAtual['chave']),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

      // Botão flutuante no canto inferior direito para Inserir
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarFormulario(
          context,
          null,
        ), // Passa null porque é um item novo
        child: const Icon(Icons.add),
      ),
    ); // Fecha o Scaffold
  } // Fecha o build — fecha o Bloco 4
}
