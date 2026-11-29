import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'plataforma/configurar.dart';

/// Abre e prepara o banco de dados SQLite do aplicativo.
///
/// Esta classe e o unico lugar do projeto que conhece a estrutura das
/// tabelas. Os repositorios pedem a conexao aqui e trabalham com SQL;
/// as telas nao sabem sequer que existe um banco.
class Banco {
  static const _arquivo = 'cesta.db';
  static const _versao = 1;

  static Database? _conexao;

  /// Devolve a conexao, abrindo o banco na primeira chamada.
  /// As chamadas seguintes reaproveitam a mesma conexao.
  static Future<Database> conexao() async {
    if (_conexao != null) return _conexao!;

    configurarBanco();

    final caminho = p.join(await getDatabasesPath(), _arquivo);
    _conexao = await openDatabase(
      caminho,
      version: _versao,
      onConfigure: _configurar,
      onCreate: _criar,
    );
    return _conexao!;
  }

  /// Liga a verificacao de chaves estrangeiras. Sem isso o SQLite aceita
  /// a declaracao mas nao apaga os itens quando a lista some.
  static Future<void> _configurar(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  /// Roda uma unica vez, quando o banco e criado pela primeira vez.
  static Future<void> _criar(Database db, int versao) async {
    await db.execute('''
      CREATE TABLE listas (
        id        TEXT PRIMARY KEY,
        nome      TEXT NOT NULL,
        criada_em TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE itens (
        id         TEXT PRIMARY KEY,
        lista_id   TEXT NOT NULL,
        nome       TEXT NOT NULL,
        quantidade TEXT NOT NULL DEFAULT '',
        categoria  TEXT NOT NULL DEFAULT 'Outros',
        comprado   INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (lista_id) REFERENCES listas (id) ON DELETE CASCADE
      )
    ''');

    // Deixa a busca dos itens de uma lista mais rapida.
    await db.execute('CREATE INDEX idx_itens_lista ON itens (lista_id)');
  }

  /// Apaga tudo. Usado pelos testes e pela opcao de limpar o aplicativo.
  static Future<void> limparTudo() async {
    final db = await conexao();
    await db.delete('itens');
    await db.delete('listas');
  }
}
