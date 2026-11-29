import '../dados/banco.dart';
import '../modelos/lista_compras.dart';

/// Acesso as listas de compras no banco.
///
/// Todo o SQL do aplicativo referente a listas mora aqui. As telas pedem
/// "carregar", "criar", "apagar" e nao sabem que existe SQLite por tras.
class RepositorioListas {
  /// Devolve todas as listas, da mais nova para a mais antiga, ja com a
  /// contagem de itens de cada uma.
  ///
  /// O LEFT JOIN traz as listas mesmo quando ainda nao tem item nenhum;
  /// com JOIN comum elas sumiriam do resultado.
  Future<List<ListaCompras>> carregar() async {
    final db = await Banco.conexao();

    final linhas = await db.rawQuery('''
      SELECT  l.id,
              l.nome,
              l.criada_em,
              COUNT(i.id)                                  AS total_itens,
              COALESCE(SUM(i.comprado), 0)                 AS itens_comprados
      FROM    listas l
      LEFT JOIN itens i ON i.lista_id = l.id
      GROUP BY l.id, l.nome, l.criada_em
      ORDER BY l.criada_em DESC
    ''');

    return linhas.map(ListaCompras.daLinha).toList();
  }

  /// Busca uma lista pelo identificador, com os totais atualizados.
  Future<ListaCompras?> porId(String id) async {
    final db = await Banco.conexao();

    final linhas = await db.rawQuery('''
      SELECT  l.id,
              l.nome,
              l.criada_em,
              COUNT(i.id)                  AS total_itens,
              COALESCE(SUM(i.comprado), 0) AS itens_comprados
      FROM    listas l
      LEFT JOIN itens i ON i.lista_id = l.id
      WHERE   l.id = ?
      GROUP BY l.id, l.nome, l.criada_em
    ''', [id]);

    if (linhas.isEmpty) return null;
    return ListaCompras.daLinha(linhas.first);
  }

  Future<void> criar(ListaCompras lista) async {
    final db = await Banco.conexao();
    await db.insert('listas', lista.paraLinha());
  }

  Future<void> renomear(String id, String nome) async {
    final db = await Banco.conexao();
    await db.update('listas', {'nome': nome}, where: 'id = ?', whereArgs: [id]);
  }

  /// Apaga a lista. Os itens dela saem junto por causa do ON DELETE
  /// CASCADE declarado na tabela, sem precisar de um segundo comando.
  Future<void> apagar(String id) async {
    final db = await Banco.conexao();
    await db.delete('listas', where: 'id = ?', whereArgs: [id]);
  }
}
