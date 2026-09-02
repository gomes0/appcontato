import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static Database? _db;

  static Future<Database> get database async {
    _db ??= await abrirBanco();
    return _db!;
  }

  static Future<Database> abrirBanco() async {
    final caminho = join(
      await getDatabasesPath(),
      'contatos.db',
    );

    return openDatabase(
      caminho,
      version: 1,
      onCreate: (db, versao) {
        return db.execute(
          '''
          CREATE TABLE contatos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nome TEXT,
            telefone TEXT,
            situacao INTEGER
          )
          ''',
        );
      },
    );
  }

  // READ
  static Future<List<Map<String, dynamic>>> buscarContatos() async {
    final db = await DatabaseHelper.database;

    return db.query(
      'contatos',
      orderBy: 'nome ASC',
    );
  }

  // CREATE
  static Future<void> inserirContato(
    String nome,
    String telefone,
  ) async {
    final db = await DatabaseHelper.database;

    await db.insert(
      'contatos',
      {
        'nome': nome,
        'telefone': telefone,
        'situacao': 0,
      },
    );
  }

  // UPDATE - favorito
  static Future<void> atualizarFavorito(
    int id,
    int situacao,
  ) async {
    final db = await DatabaseHelper.database;

    await db.update(
      'contatos',
      {
        'situacao': situacao,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
