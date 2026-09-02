import 'package:appcontato/database_helper.dart';
import 'package:flutter/material.dart';

class MeusContatos extends StatefulWidget {
  const MeusContatos({super.key});

  @override
  State<MeusContatos> createState() => _MeusContatosState();
}

class _MeusContatosState extends State<MeusContatos> {
  List<Map<String, dynamic>> contatos = [];

  @override
  void initState() {
    super.initState();
    carregarContatos();
  }

  // Carregar contatos do banco de dados
  void carregarContatos() async {
    final dados = await DatabaseHelper.buscarContatos();

    if (mounted) {
      setState(() {
        contatos = dados;
      });
    }
  }

  // Gerar iniciais a partir do nome
  String gerarInicial(String nome) {
    List<String> partes = nome.trim().split(' ');

    if (partes.length >= 2) {
      return '${partes[0][0]}${partes[1][0]}'.toUpperCase();
    } else if (partes.isNotEmpty && partes[0].isNotEmpty) {
      return partes[0][0].toUpperCase();
    }

    return '?';
  }

  // Marcar ou desmarcar contato como favorito
  void marcarFavorito(int index) async {
    final contato = contatos[index];

    final novaSituacao = contato['situacao'] == 1 ? 0 : 1;

    await DatabaseHelper.atualizarFavorito(
      contato['id'],
      novaSituacao,
    );

    carregarContatos();
  }

  // Adicionar novo contato
  void adicionarContato() {
    final adicionarNome = TextEditingController();
    final adicionarTelefone = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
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
            ],
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancelar'),
            ),

            TextButton(
              onPressed: () async {
                if (adicionarNome.text.trim().isNotEmpty) {
                  await DatabaseHelper.inserirContato(
                    adicionarNome.text.trim(),
                    adicionarTelefone.text.trim(),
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus contatos'),
        centerTitle: true,
      ),

      body: contatos.isEmpty
          ? const Center(
              child: Text(
                'Nenhum Contato Encontrado...',
                style: TextStyle(
                  fontSize: 20,
                  color: Colors.grey,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),

              itemCount: contatos.length,

              itemBuilder: (context, index) {
                final contato = contatos[index];

                final bool situacao = contato['situacao'] == 1;

                return Card(
                  margin: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 10,
                  ),

                  child: ListTile(
                    horizontalTitleGap: 8,

                    // Inicial do contato
                    leading: CircleAvatar(
                      radius: 25,
                      backgroundColor: Colors.deepOrange,

                      child: Text(
                        gerarInicial(
                          contato['nome'] ?? '',
                        ),

                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    // Nome
                    title: Text(
                      contato['nome'] ?? 'Sem nome',

                      style: const TextStyle(
                        fontSize: 17,
                      ),
                    ),

                    // Telefone
                    subtitle: Text(
                      contato['telefone']?.toString().isNotEmpty == true
                          ? contato['telefone']
                          : 'Sem telefone',
                    ),

                    // Favorito
                    trailing: GestureDetector(
                      onTap: () {
                        marcarFavorito(index);
                      },

                      child: Icon(
                        Icons.star,

                        color: situacao ? Colors.amber : Colors.grey,
                      ),
                    ),
                  ),
                );
              },
            ),

      // Botão para adicionar contato
      floatingActionButton: FloatingActionButton(
        onPressed: adicionarContato,

        backgroundColor: Colors.deepOrange,

        shape: const CircleBorder(),

        child: const Icon(
          Icons.add,
        ),
      ),
    );
  }
}
