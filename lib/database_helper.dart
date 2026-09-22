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
      version: 2,
      onCreate: (db, versao) {
        return db.execute(
          '''
          CREATE TABLE contatos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nome TEXT,
            telefone TEXT,
            situacao INTEGER,
            categoria TEXT
          )
          ''',
        );
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE contatos ADD COLUMN categoria TEXT');
        }
      },
    );
  }

  // READ - Buscar contatos com suporte a filtro (Fase G)
  static Future<List<Map<String, dynamic>>> buscarContatos({
    int? filtroSituacao,
  }) async {
    final db = await DatabaseHelper.database;

    if (filtroSituacao != null) {
      return db.query(
        'contatos',
        where: 'situacao = ?',
        whereArgs: [filtroSituacao],
        orderBy: 'nome ASC',
      );
    }

    return db.query(
      'contatos',
      orderBy: 'nome ASC',
    );
  }

  // CREATE - Inserir novo contato com categoria (Fase H)
  static Future<void> inserirContato(
    String nome,
    String telefone,
    String categoria,
  ) async {
    final db = await DatabaseHelper.database;

    await db.insert(
      'contatos',
      {
        'nome': nome,
        'telefone': telefone,
        'situacao': 0,
        'categoria': categoria,
      },
    );
  }

  // UPDATE - Favorito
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

  // DELETE - Excluir contato
  static Future<int> excluirContato(int id) async {
    final db = await DatabaseHelper.database;

    return await db.delete(
      'contatos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
