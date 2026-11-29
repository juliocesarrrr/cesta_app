import 'item_compra.dart';

/// Situacao do item usada pelo filtro da tela.
enum FiltroStatus {
  todos('Todos'),
  faltam('Faltam'),
  comprados('No carrinho');

  const FiltroStatus(this.rotulo);

  /// Texto que aparece na etiqueta de filtro.
  final String rotulo;
}

/// Decide quais itens aparecem na tela.
///
/// E uma funcao pura: recebe a lista e os filtros, devolve a lista
/// filtrada, e nao mexe em tela nem em banco. Por isso da para testar
/// sem abrir o aplicativo (ver test/filtro_test.dart).
///
/// [categoria] nulo significa "todas as categorias".
List<ItemCompra> aplicarFiltro(
  List<ItemCompra> itens, {
  FiltroStatus status = FiltroStatus.todos,
  String? categoria,
  String busca = '',
}) {
  final termo = busca.trim().toLowerCase();

  return itens.where((item) {
    final passaStatus = switch (status) {
      FiltroStatus.todos => true,
      FiltroStatus.faltam => !item.comprado,
      FiltroStatus.comprados => item.comprado,
    };
    if (!passaStatus) return false;

    if (categoria != null && item.categoria != categoria) return false;

    if (termo.isNotEmpty && !item.nome.toLowerCase().contains(termo)) {
      return false;
    }

    return true;
  }).toList(growable: false);
}

/// Categorias que realmente aparecem nos itens desta lista, na ordem
/// de categoriasDisponiveis. Serve para nao mostrar etiqueta de
/// categoria vazia no filtro.
List<String> categoriasPresentes(List<ItemCompra> itens) {
  final usadas = itens.map((i) => i.categoria).toSet();
  return categoriasDisponiveis.where(usadas.contains).toList(growable: false);
}
