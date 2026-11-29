import '../dados/banco.dart';
import '../modelos/item_compra.dart';

/// Acesso aos itens de uma lista no banco.
class RepositorioItens {
  /// Itens de uma lista, agrupados depois pela tela.
  ///
  /// A ordenacao coloca os pendentes antes dos comprados; dentro de cada
  /// grupo, mantem a ordem de cadastro.
  Future<List<ItemCompra>> daLista(String listaId) async {
    final db = await Banco.conexao();
    final linhas = await db.query(
      'itens',
      where: 'lista_id = ?',
      whereArgs: [listaId],
      orderBy: 'comprado ASC, id ASC',
    );
    return linhas.map(ItemCompra.daLinha).toList();
  }

  Future<void> inserir(ItemCompra item) async {
    final db = await Banco.conexao();
    await db.insert('itens', item.paraLinha());
  }

  Future<void> atualizar(ItemCompra item) async {
    final db = await Banco.conexao();
    await db.update(
      'itens',
      item.paraLinha(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<void> apagar(String id) async {
    final db = await Banco.conexao();
    await db.delete('itens', where: 'id = ?', whereArgs: [id]);
  }

  /// Desmarca todos os itens da lista, para comecar a compra da semana
  /// seguinte sem recadastrar nada.
  Future<void> desmarcarTodos(String listaId) async {
    final db = await Banco.conexao();
    await db.update(
      'itens',
      {'comprado': 0},
      where: 'lista_id = ?',
      whereArgs: [listaId],
    );
  }

  /// Apaga apenas os itens ja comprados da lista.
  Future<void> apagarComprados(String listaId) async {
    final db = await Banco.conexao();
    await db.delete(
      'itens',
      where: 'lista_id = ? AND comprado = 1',
      whereArgs: [listaId],
    );
  }
}
