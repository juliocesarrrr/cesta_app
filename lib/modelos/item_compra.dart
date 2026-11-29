/// Um item de uma lista de compras.
///
/// Cada campo corresponde a uma coluna da tabela "itens" do banco.
/// O objeto e imutavel: marcar como comprado nao altera o item, cria
/// uma copia com o campo trocado.
class ItemCompra {
  final String id;
  final String listaId;
  final String nome;
  final String quantidade;
  final String categoria;
  final bool comprado;

  const ItemCompra({
    required this.id,
    required this.listaId,
    required this.nome,
    this.quantidade = '',
    this.categoria = 'Outros',
    this.comprado = false,
  });

  /// Cria um item novo, gerando o identificador a partir do relogio.
  factory ItemCompra.novo({
    required String listaId,
    required String nome,
    String quantidade = '',
    String categoria = 'Outros',
  }) {
    return ItemCompra(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      listaId: listaId,
      nome: nome,
      quantidade: quantidade,
      categoria: categoria,
    );
  }

  ItemCompra copiarCom({
    String? nome,
    String? quantidade,
    String? categoria,
    bool? comprado,
  }) {
    return ItemCompra(
      id: id,
      listaId: listaId,
      nome: nome ?? this.nome,
      quantidade: quantidade ?? this.quantidade,
      categoria: categoria ?? this.categoria,
      comprado: comprado ?? this.comprado,
    );
  }

  /// Converte para o formato que o sqflite grava: um mapa coluna/valor.
  /// O SQLite nao tem tipo booleano, entao "comprado" vira 1 ou 0.
  Map<String, Object?> paraLinha() => {
        'id': id,
        'lista_id': listaId,
        'nome': nome,
        'quantidade': quantidade,
        'categoria': categoria,
        'comprado': comprado ? 1 : 0,
      };

  /// Reconstroi o objeto a partir de uma linha devolvida pelo SELECT.
  factory ItemCompra.daLinha(Map<String, Object?> l) => ItemCompra(
        id: l['id'] as String,
        listaId: l['lista_id'] as String,
        nome: l['nome'] as String,
        quantidade: (l['quantidade'] as String?) ?? '',
        categoria: (l['categoria'] as String?) ?? 'Outros',
        comprado: (l['comprado'] as int? ?? 0) == 1,
      );
}

/// Categorias oferecidas no cadastro, na ordem em que os grupos
/// aparecem na tela.
const categoriasDisponiveis = <String>[
  'Hortifruti',
  'Padaria',
  'Limpeza',
  'Bebidas',
  'Outros',
];
