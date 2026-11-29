import 'package:cesta_app/modelos/filtro.dart';
import 'package:cesta_app/modelos/item_compra.dart';
import 'package:flutter_test/flutter_test.dart';

/// Testes do filtro da tela de itens.
///
/// aplicarFiltro e uma funcao pura: so depende do que recebe. Por isso
/// da para testar toda a regra do filtro sem abrir o aplicativo e sem
/// tocar no banco de dados.
///
/// Rode com: flutter test
void main() {
  final itens = <ItemCompra>[
    const ItemCompra(
        id: '1', listaId: 'L', nome: 'Tomate', quantidade: '500g',
        categoria: 'Hortifruti'),
    const ItemCompra(
        id: '2', listaId: 'L', nome: 'Banana', quantidade: '1kg',
        categoria: 'Hortifruti', comprado: true),
    const ItemCompra(
        id: '3', listaId: 'L', nome: 'Pão francês', quantidade: '10un',
        categoria: 'Padaria'),
    const ItemCompra(
        id: '4', listaId: 'L', nome: 'Detergente', quantidade: '2un',
        categoria: 'Limpeza', comprado: true),
  ];

  group('aplicarFiltro', () {
    test('sem filtro, devolve todos os itens', () {
      expect(aplicarFiltro(itens).length, 4);
    });

    test('"faltam" deixa so o que ainda nao foi comprado', () {
      final r = aplicarFiltro(itens, status: FiltroStatus.faltam);
      expect(r.length, 2);
      expect(r.every((i) => !i.comprado), isTrue);
    });

    test('"no carrinho" deixa so o que ja foi comprado', () {
      final r = aplicarFiltro(itens, status: FiltroStatus.comprados);
      expect(r.map((i) => i.nome), containsAll(['Banana', 'Detergente']));
    });

    test('filtra por categoria', () {
      final r = aplicarFiltro(itens, categoria: 'Hortifruti');
      expect(r.length, 2);
    });

    test('combina situacao e categoria', () {
      final r = aplicarFiltro(itens,
          status: FiltroStatus.faltam, categoria: 'Hortifruti');
      expect(r.length, 1);
      expect(r.first.nome, 'Tomate');
    });

    test('a busca ignora maiusculas e acha parte do nome', () {
      expect(aplicarFiltro(itens, busca: 'TOM').first.nome, 'Tomate');
      expect(aplicarFiltro(itens, busca: 'pão').first.nome, 'Pão francês');
    });

    test('filtro sem resultado devolve lista vazia, nao erro', () {
      final r = aplicarFiltro(itens,
          status: FiltroStatus.comprados, categoria: 'Padaria');
      expect(r, isEmpty);
    });
  });

  group('categoriasPresentes', () {
    test('devolve so as categorias que aparecem, na ordem padrao', () {
      expect(categoriasPresentes(itens), ['Hortifruti', 'Padaria', 'Limpeza']);
    });

    test('lista vazia nao tem categoria', () {
      expect(categoriasPresentes(const []), isEmpty);
    });
  });
}
