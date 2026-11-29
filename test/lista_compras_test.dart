import 'package:cesta_app/modelos/lista_compras.dart';
import 'package:flutter_test/flutter_test.dart';

/// Testes das contas da lista: progresso, porcentagem e conclusao.
void main() {
  ListaCompras comTotais(int total, int comprados) => ListaCompras(
        id: 'L',
        nome: 'Mercado',
        criadaEm: DateTime(2026, 1, 1),
        totalItens: total,
        itensComprados: comprados,
      );

  test('lista vazia nao divide por zero', () {
    final l = comTotais(0, 0);
    expect(l.progresso, 0);
    expect(l.porcentagem, 0);
    expect(l.concluida, isFalse);
  });

  test('calcula o progresso e a porcentagem', () {
    final l = comTotais(8, 3);
    expect(l.progresso, closeTo(0.375, 0.001));
    expect(l.porcentagem, 38);
  });

  test('so e concluida quando tem item e todos foram comprados', () {
    expect(comTotais(8, 8).concluida, isTrue);
    expect(comTotais(8, 7).concluida, isFalse);
    expect(comTotais(0, 0).concluida, isFalse);
  });
}
