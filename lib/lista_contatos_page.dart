import 'package:appcontato/database_helper.dart';
import 'package:appcontato/sobre_page.dart'; // Certifique-se do caminho correto
import 'package:flutter/material.dart';

class MeusContatos extends StatefulWidget {
  const MeusContatos({super.key});

  @override
  State<MeusContatos> createState() => _MeusContatosState();
}

class _MeusContatosState extends State<MeusContatos> {
  List<Map<String, dynamic>> contatos = [];
  int? filtroAtual; // null: Todos, 1: Favoritos, 0: Não Favoritos

  // Lista padrão de categorias para o Dropdown
  final List<String> categorias = ['Pessoal', 'Trabalho', 'Família', 'Outros'];

  @override
  void initState() {
    super.initState();
    carregarContatos();
  }

  void carregarContatos() async {
    final dados = await DatabaseHelper.buscarContatos(filtroSituacao: filtroAtual);

    if (mounted) {
      setState(() {
        contatos = List<Map<String, dynamic>>.from(dados);
      });
    }
  }

  String gerarInicial(String nome) {
    List<String> partes = nome.trim().split(' ');

    if (partes.length >= 2) {
      return '${partes[0][0]}${partes[1][0]}'.toUpperCase();
    } else if (partes.isNotEmpty && partes[0].isNotEmpty) {
      return partes[0][0].toUpperCase();
    }

    return '?';
  }

  void marcarFavorito(int index) async {
    final contato = contatos[index];
    final novaSituacao = contato['situacao'] == 1 ? 0 : 1;

    await DatabaseHelper.atualizarFavorito(
      contato['id'],
      novaSituacao,
    );

    carregarContatos();
  }

  void adicionarContato() {
    final adicionarNome = TextEditingController();
    final adicionarTelefone = TextEditingController();
    String categoriaSelecionada = categorias.first;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Novo Contato'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: adicionarNome,
                    decoration: const InputDecoration(
                      labelText: 'Nome',
                      hintText: 'Digite o nome do contato...',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: adicionarTelefone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Telefone',
                      hintText: 'Digite o telefone...',
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: categoriaSelecionada,
                    decoration: const InputDecoration(labelText: 'Categoria'),
                    items: categorias.map((String cat) {
                      return DropdownMenuItem<String>(
                        value: cat,
                        child: Text(cat),
                      );
                    }).toList(),
                    onChanged: (String? novoValor) {
                      if (novoValor != null) {
                        setDialogState(() {
                          categoriaSelecionada = novoValor;
                        });
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                TextButton(
                  onPressed: () async {
                    if (adicionarNome.text.trim().isNotEmpty) {
                      await DatabaseHelper.inserirContato(
                        adicionarNome.text.trim(),
                        adicionarTelefone.text.trim(),
                        categoriaSelecionada,
                      );

                      carregarContatos();

                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    }
                  },
                  child: const Text('Adicionar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus contatos'),
        centerTitle: true,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.deepOrange),
              child: Text(
                "Meus Contatos",
                style: TextStyle(color: Colors.white, fontSize: 22),
              ),
            ),
            // Fase G - Filtro: Todos os Contatos
            ListTile(
              leading: const Icon(Icons.contacts),
              title: const Text("Todos os Contatos"),
              selected: filtroAtual == null,
              onTap: () {
                setState(() => filtroAtual = null);
                carregarContatos();
                Navigator.pop(context);
              },
            ),
            // Fase G - Filtro: Favoritos
            ListTile(
              leading: const Icon(Icons.star, color: Colors.amber),
              title: const Text("Favoritos"),
              selected: filtroAtual == 1,
              onTap: () {
                setState(() => filtroAtual = 1);
                carregarContatos();
                Navigator.pop(context);
              },
            ),
            // Fase G - Filtro: Não Favoritos
            ListTile(
              leading: const Icon(Icons.star_border),
              title: const Text("Não Favoritos"),
              selected: filtroAtual == 0,
              onTap: () {
                setState(() => filtroAtual = 0);
                carregarContatos();
                Navigator.pop(context);
              },
            ),
            const Divider(),
            // Fase F - Página de Sobre
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text("Sobre o Aplicativo"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SobrePage()),
                );
              },
            ),
          ],
        ),
      ),
      body: contatos.isEmpty
          ? const Center(
              child: Text(
                'Nenhum Contato Encontrado...',
                style: TextStyle(fontSize: 20, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: contatos.length,
              itemBuilder: (context, index) {
                final contato = contatos[index];
                final bool situacao = contato['situacao'] == 1;
                final String tel = contato['telefone']?.toString().isNotEmpty == true
                    ? contato['telefone']
                    : 'Sem telefone';
                final String cat = contato['categoria'] ?? 'Sem Categoria';

                return Dismissible(
                  key: ValueKey(contato['id']),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: const Icon(Icons.delete, color: Colors.white, size: 30),
                  ),
                  confirmDismiss: (direction) async {
                    return await showDialog<bool>(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: const Text('Confirmar exclusão'),
                              content: Text('Deseja realmente excluir ${contato['nome']}?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(false),
                                  child: const Text('Cancelar'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(true),
                                  child: const Text('Excluir', style: TextStyle(color: Colors.red)),
                                ),
                              ],
                            );
                          },
                        ) ??
                        false;
                  },
                  onDismissed: (direction) async {
                    final idContato = contato['id'];
                    final nomeContato = contato['nome'];

                    setState(() {
                      contatos.removeAt(index);
                    });

                    await DatabaseHelper.excluirContato(idContato);

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('$nomeContato removido!'),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    }
                  },
                  child: Card(
                    margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                    child: ListTile(
                      horizontalTitleGap: 8,
                      leading: CircleAvatar(
                        radius: 25,
                        backgroundColor: Colors.deepOrange,
                        child: Text(
                          gerarInicial(contato['nome'] ?? ''),
                          style: const TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),
                      title: Text(
                        contato['nome'] ?? 'Sem nome',
                        style: const TextStyle(fontSize: 17),
                      ),
                      // Fase H - Exibição da categoria ao lado do telefone
                      subtitle: Text('$tel | $cat'),
                      trailing: GestureDetector(
                        onTap: () => marcarFavorito(index),
                        child: Icon(
                          Icons.star,
                          color: situacao ? Colors.amber : Colors.grey,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: adicionarContato,
        backgroundColor: Colors.deepOrange,
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
      ),
    );
  }
}