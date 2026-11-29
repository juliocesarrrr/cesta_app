/// Uma lista de compras: "Mercado da semana", "Farmacia", "Churrasco".
///
/// Corresponde a tabela "listas". Os totais nao sao colunas: vem de uma
/// consulta que conta os itens de cada lista, por isso tem valor padrao
/// zero quando a lista e carregada sozinha.
class ListaCompras {
  final String id;
  final String nome;
  final DateTime criadaEm;
  final int totalItens;
  final int itensComprados;

  const ListaCompras({
    required this.id,
    required this.nome,
    required this.criadaEm,
    this.totalItens = 0,
    this.itensComprados = 0,
  });

  factory ListaCompras.nova({required String nome}) => ListaCompras(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        nome: nome,
        criadaEm: DateTime.now(),
      );

  /// Quanto da lista ja foi comprado, de 0 a 1. Serve para a barra de progresso.
  double get progresso => totalItens == 0 ? 0 : itensComprados / totalItens;

  /// Porcentagem arredondada, usada no texto do cabecalho.
  int get porcentagem => totalItens == 0 ? 0 : (itensComprados * 100 / totalItens).round();

  bool get concluida => totalItens > 0 && itensComprados == totalItens;

  Map<String, Object?> paraLinha() => {
        'id': id,
        'nome': nome,
        'criada_em': criadaEm.toIso8601String(),
      };

  factory ListaCompras.daLinha(Map<String, Object?> l) => ListaCompras(
        id: l['id'] as String,
        nome: l['nome'] as String,
        criadaEm: DateTime.parse(l['criada_em'] as String),
        totalItens: (l['total_itens'] as int?) ?? 0,
        itensComprados: (l['itens_comprados'] as int?) ?? 0,
      );
}
