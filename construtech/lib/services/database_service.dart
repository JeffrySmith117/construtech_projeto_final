import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/obra.dart';
import '../models/trabalhador.dart';

/// Serviço de banco de dados local utilizando SQLite.
/// Implementa o padrão Singleton para garantir uma única instância.
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() => _instance;
  DatabaseService._internal();

  /// Retorna a instância do banco, inicializando-o se necessário.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Inicializa o banco de dados SQLite na primeira execução.
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'construtech.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  /// Cria as tabelas na primeira execução do app.
  Future<void> _onCreate(Database db, int version) async {
    // Tabela de obras de construção civil
    await db.execute('''
      CREATE TABLE obras (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        responsavel TEXT NOT NULL,
        cep TEXT NOT NULL,
        endereco TEXT NOT NULL,
        bairro TEXT NOT NULL,
        cidade TEXT NOT NULL,
        uf TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'Em andamento',
        ativo INTEGER NOT NULL DEFAULT 1,
        data_inicio TEXT NOT NULL,
        progresso REAL NOT NULL DEFAULT 0.0
      )
    ''');

    // Tabela de trabalhadores vinculados às obras
    await db.execute('''
      CREATE TABLE trabalhadores (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        obra_id INTEGER NOT NULL,
        nome TEXT NOT NULL,
        email TEXT NOT NULL,
        funcao TEXT NOT NULL,
        salario REAL NOT NULL DEFAULT 0.0,
        ativo INTEGER NOT NULL DEFAULT 1,
        data_admissao TEXT NOT NULL,
        FOREIGN KEY (obra_id) REFERENCES obras (id) ON DELETE CASCADE
      )
    ''');
  }

  // ==================== CRUD — Obras ====================

  /// Insere uma nova obra no banco e retorna o ID gerado.
  Future<int> insertObra(Obra obra) async {
    final db = await database;
    return await db.insert(
      'obras',
      obra.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  /// Retorna todas as obras cadastradas, ordenadas por ID decrescente.
  Future<List<Obra>> getObras() async {
    final db = await database;
    final maps = await db.query('obras', orderBy: 'id DESC');
    return maps.map((map) => Obra.fromMap(map)).toList();
  }

  /// Retorna uma obra específica pelo ID, ou null se não encontrada.
  Future<Obra?> getObraById(int id) async {
    final db = await database;
    final maps = await db.query('obras', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Obra.fromMap(maps.first);
  }

  /// Atualiza os dados de uma obra existente. Retorna linhas afetadas.
  Future<int> updateObra(Obra obra) async {
    final db = await database;
    return await db.update(
      'obras',
      obra.toMap(),
      where: 'id = ?',
      whereArgs: [obra.id],
    );
  }

  /// Remove uma obra pelo ID. Retorna linhas afetadas.
  Future<int> deleteObra(int id) async {
    final db = await database;
    // Remove também os trabalhadores vinculados (cascade)
    await db.delete('trabalhadores', where: 'obra_id = ?', whereArgs: [id]);
    return await db.delete('obras', where: 'id = ?', whereArgs: [id]);
  }

  // ==================== CRUD — Trabalhadores ====================

  /// Insere um novo trabalhador vinculado a uma obra.
  Future<int> insertTrabalhador(Trabalhador trabalhador) async {
    final db = await database;
    return await db.insert(
      'trabalhadores',
      trabalhador.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  /// Retorna todos os trabalhadores de uma obra, ordenados por nome.
  Future<List<Trabalhador>> getTrabalhadores(int obraId) async {
    final db = await database;
    final maps = await db.query(
      'trabalhadores',
      where: 'obra_id = ?',
      whereArgs: [obraId],
      orderBy: 'nome ASC',
    );
    return maps.map((map) => Trabalhador.fromMap(map)).toList();
  }

  /// Atualiza os dados de um trabalhador existente.
  Future<int> updateTrabalhador(Trabalhador trabalhador) async {
    final db = await database;
    return await db.update(
      'trabalhadores',
      trabalhador.toMap(),
      where: 'id = ?',
      whereArgs: [trabalhador.id],
    );
  }

  /// Remove um trabalhador pelo ID.
  Future<int> deleteTrabalhador(int id) async {
    final db = await database;
    return await db.delete('trabalhadores', where: 'id = ?', whereArgs: [id]);
  }

  /// Retorna o total de trabalhadores ativos em uma obra.
  Future<int> countTrabalhadores(int obraId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as total FROM trabalhadores WHERE obra_id = ?',
      [obraId],
    );
    return result.first['total'] as int? ?? 0;
  }
}
