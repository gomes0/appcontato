import 'dart:math';
import 'package:flutter/material.dart';

class MeusContatos extends StatefulWidget {
  MeusContatos({super.key});

  @override
  State<MeusContatos> createState() => _MeusContatosState();
}

class _MeusContatosState extends State<MeusContatos> {
  final List<Map<String, dynamic>> contatos = [];

  // Função auxiliar para gerar iniciais a partir do nome
  String gerarInicial(String nome) {
    List<String> partes = nome.trim().split(' ');
    if (partes.length >= 2) {
      return '${partes[0][0]}${partes[1][0]}'.toUpperCase();
    } else if (partes.isNotEmpty && partes[0].isNotEmpty) {
      return partes[0][0].toUpperCase();
    }
    return '?';
  }

  // Marcar contato como favorito
  void marcarFavorito(int index) {
    setState(() {
      contatos[index]['situacao'] = !contatos[index]['situacao'];
    });
  }

  void adicionarContato() {
    final adicionarNome = TextEditingController();
    final adicionarTelefone = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Novo Contato'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: adicionarNome,
                decoration: InputDecoration(
                  hintText: 'Digite o nome do contato...',
                ),
              ),
              TextField(
                controller: adicionarTelefone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  hintText: 'Digite o telefone...',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                if (adicionarNome.text.isNotEmpty) {
                  setState(() {
                    contatos.add({
                      'nome': adicionarNome.text,
                      'inicial': gerarInicial(adicionarNome.text),
                      'telefone': adicionarTelefone.text.isNotEmpty
                          ? adicionarTelefone.text
                          : '(14) 99999-9999',
                      'situacao': false,
                      'cor': Colors.amber, //Cor padrão para novos contatos
                    });
                  });
                  Navigator.pop(context);
                }
              },
              child: Text('Adicionar'),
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
        title: Text("Meus contatos"),
        centerTitle: true,
      ),
      body: contatos.isEmpty
          ? Center(
              child: Text(
                'Nenhum Contato Encontrado...',
                style: TextStyle(fontSize: 20, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: EdgeInsets.all(12),
              itemCount: contatos.length,
              itemBuilder: (context, index) {
                final contato = contatos[index];
                final bool situacao = contato['situacao'];

                return Card(
                  margin: EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                  child: ListTile(
                    horizontalTitleGap: 8,
                    leading: CircleAvatar(
                      radius: 25,
                      backgroundColor: contato['cor'] ?? Colors.blueGrey,
                      child: Text(
                        contato['inicial'] ?? '?',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                    title: Text(
                      contato['nome'],
                      style: TextStyle(fontSize: 17),
                    ),
                    subtitle: Text(contato['telefone'] ?? 'Sem telefone'),
                    trailing: GestureDetector(
                      onTap: () => marcarFavorito(index),
                      child: Icon(
                        Icons.star,
                        color: situacao ? Colors.amber : Colors.grey,
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: adicionarContato,
        backgroundColor: Colors.deepOrange,
        shape: CircleBorder(),
        child: Icon(Icons.add),
      ),
    );
  }
}
