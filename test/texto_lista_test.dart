import 'package:cesta_app/modelos/item_compra.dart';
import 'package:cesta_app/servicos/texto_lista.dart';
import 'package:flutter_test/flutter_test.dart';

/// Testes do texto que o aplicativo compartilha.
///
/// Rode com: flutter test
void main() {
  group('TextoLista.montar', () {
    test('avisa quando a lista esta vazia', () {
      final texto = TextoLista.montar(const [], titulo: 'Mercado');
      expect(texto, contains('A lista esta vazia'));
      expect(texto, contains('Mercado'));
    });

    test('agrupa por categoria e marca o que ja foi comprado', () {
      final itens = <ItemCompra>[
        const ItemCompra(
            id: '1', listaId: 'L', nome: 'Tomate', quantidade: '1kg',
            categoria: 'Hortifruti'),
        const ItemCompra(
            id: '2', listaId: 'L', nome: 'Pao', quantidade: '10un',
            categoria: 'Padaria', comprado: true),
      ];

      final texto = TextoLista.montar(itens, titulo: 'Mercado da semana');

      expect(texto, startsWith('Cesta - Mercado da semana'));
      expect(texto, contains('Hortifruti'));
      expect(texto, contains('[ ] Tomate - 1kg'));
      expect(texto, contains('[x] Pao - 10un'));
      expect(texto, contains('1 de 2 itens ja no carrinho.'));
    });

    test('omite o traco quando nao ha quantidade', () {
      final itens = <ItemCompra>[
        const ItemCompra(id: '1', listaId: 'L', nome: 'Alface', categoria: 'Hortifruti'),
      ];
      expect(TextoLista.montar(itens, titulo: 'Feira'), contains('[ ] Alface\n'));
    });
  });

  group('ItemCompra', () {
    test('sobrevive a ida e volta das colunas do banco', () {
      final original = ItemCompra.novo(
          listaId: 'L1', nome: 'Cafe', quantidade: '500g', categoria: 'Outros');
      final voltou = ItemCompra.daLinha(original.paraLinha());

      expect(voltou.id, original.id);
      expect(voltou.listaId, 'L1');
      expect(voltou.nome, 'Cafe');
      expect(voltou.comprado, isFalse);
    });

    test('o booleano vira 1 ou 0, porque o SQLite nao tem booleano', () {
      const item = ItemCompra(id: '1', listaId: 'L', nome: 'X', comprado: true);
      expect(item.paraLinha()['comprado'], 1);
      expect(item.copiarCom(comprado: false).paraLinha()['comprado'], 0);
    });

    test('copiarCom troca so o campo pedido', () {
      final item = ItemCompra.novo(listaId: 'L', nome: 'Cafe');
      final marcado = item.copiarCom(comprado: true);

      expect(marcado.comprado, isTrue);
      expect(marcado.nome, 'Cafe');
      expect(marcado.id, item.id);
    });
  });
}
