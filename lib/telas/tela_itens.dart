import 'package:flutter/material.dart';

import '../modelos/filtro.dart';
import '../modelos/item_compra.dart';
import '../modelos/lista_compras.dart';
import '../servicos/repositorio_itens.dart';
import '../servicos/repositorio_listas.dart';
import '../servicos/texto_lista.dart';
import '../tema.dart';
import '../widgets/barra_filtros.dart';
import '../widgets/linha_item.dart';
import 'folha_compartilhar.dart';
import 'folha_nova_lista.dart';
import 'folha_novo_item.dart';

/// Itens de uma lista, com filtro por situacao e por categoria.
class TelaItens extends StatefulWidget {
  final ListaCompras lista;

  const TelaItens({super.key, required this.lista});

  @override
  State<TelaItens> createState() => _TelaItensState();
}

class _TelaItensState extends State<TelaItens> {
  final _itens = RepositorioItens();
  final _listas = RepositorioListas();

  late ListaCompras _lista = widget.lista;
  List<ItemCompra> _todos = <ItemCompra>[];
  bool _carregando = true;

  // Estado do filtro. Vive so na tela: nao vai para o banco, porque e
  // uma escolha do momento, nao um dado do usuario.
  FiltroStatus _status = FiltroStatus.todos;
  String? _categoria;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final itens = await _itens.daLista(_lista.id);
    final atualizada = await _listas.porId(_lista.id);
    if (!mounted) return;
    setState(() {
      _todos = itens;
      if (atualizada != null) _lista = atualizada;
      _carregando = false;
      // Se a categoria filtrada deixou de existir na lista, volta para todas.
      if (_categoria != null && !categoriasPresentes(itens).contains(_categoria)) {
        _categoria = null;
      }
    });
  }

  /// Itens que a tela mostra agora, depois dos filtros.
  List<ItemCompra> get _visiveis =>
      aplicarFiltro(_todos, status: _status, categoria: _categoria);

  Future<void> _alternar(ItemCompra item) async {
    await _itens.atualizar(item.copiarCom(comprado: !item.comprado));
    await _carregar();
  }

  Future<void> _remover(ItemCompra item) async {
    await _itens.apagar(item.id);
    await _carregar();

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${item.nome} apagado'),
          action: SnackBarAction(
            label: 'Desfazer',
            onPressed: () async {
              await _itens.inserir(item);
              await _carregar();
            },
          ),
        ),
      );
  }

  Future<void> _adicionar() async {
    final novo = await showModalBottomSheet<ItemCompra>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FolhaNovoItem(listaId: _lista.id),
    );
    if (novo == null) return;
    await _itens.inserir(novo);
    await _carregar();
  }

  Future<void> _renomear() async {
    final nome = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FolhaNovaLista(nomeAtual: _lista.nome),
    );
    if (nome == null) return;
    await _listas.renomear(_lista.id, nome);
    await _carregar();
  }

  Future<void> _desmarcarTodos() async {
    await _itens.desmarcarTodos(_lista.id);
    await _carregar();
  }

  Future<void> _apagarComprados() async {
    await _itens.apagarComprados(_lista.id);
    await _carregar();
  }

  /// Requisito de compartilhamento: abre a folha com a previa do texto.
  Future<void> _compartilhar() async {
    if (_todos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Adicione um item antes de compartilhar')),
      );
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FolhaCompartilhar(
        texto: TextoLista.montar(_todos, titulo: _lista.nome),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _adicionar,
        tooltip: 'Novo item',
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _cabecalho(),
            const SizedBox(height: 4),
            if (_todos.isNotEmpty)
              BarraFiltros(
                status: _status,
                categoria: _categoria,
                categorias: categoriasPresentes(_todos),
                aoTrocarStatus: (f) => setState(() => _status = f),
                aoTrocarCategoria: (c) => setState(() => _categoria = c),
              ),
            const SizedBox(height: 12),
            Expanded(
              child: _carregando
                  ? const Center(child: CircularProgressIndicator())
                  : _todos.isEmpty
                      ? const _SemItens()
                      : _visiveis.isEmpty
                          ? const _SemResultado()
                          : _corpo(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cabecalho() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 12, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back, color: Tema.tinta),
                tooltip: 'Voltar',
              ),
              const Spacer(),
              IconButton(
                onPressed: _compartilhar,
                icon: const Icon(Icons.ios_share, size: 20, color: Tema.verde),
                tooltip: 'Compartilhar',
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Tema.fraco),
                tooltip: 'Mais opções',
                onSelected: (opcao) {
                  if (opcao == 'renomear') {
                    _renomear();
                  } else if (opcao == 'desmarcar') {
                    _desmarcarTodos();
                  } else if (opcao == 'limpar') {
                    _apagarComprados();
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'renomear', child: Text('Renomear lista')),
                  PopupMenuItem(value: 'desmarcar', child: Text('Desmarcar todos')),
                  PopupMenuItem(value: 'limpar', child: Text('Apagar os comprados')),
                ],
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_lista.nome, style: Tema.titulo),
                if (_lista.totalItens > 0) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('Progresso da lista', style: Tema.rotulo),
                      const Spacer(),
                      Text(
                        '${_lista.itensComprados} de ${_lista.totalItens} (${_lista.porcentagem}%)',
                        style: Tema.rotulo,
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: _lista.progresso,
                      minHeight: 6,
                      backgroundColor: Tema.linha,
                      valueColor: const AlwaysStoppedAnimation(Tema.verdeClaro),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Monta a lista agrupada por categoria, usando apenas os itens que
  /// passaram pelo filtro.
  Widget _corpo() {
    final blocos = <Widget>[];
    final visiveis = _visiveis;

    for (final categoria in categoriasDisponiveis) {
      final doGrupo = visiveis.where((i) => i.categoria == categoria).toList();
      if (doGrupo.isEmpty) continue;

      blocos.add(Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 2),
        child: Text(categoria.toUpperCase(), style: Tema.grupo),
      ));

      for (final item in doGrupo) {
        blocos.add(Dismissible(
          key: ValueKey(item.id),
          direction: DismissDirection.endToStart,
          background: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.only(right: 20),
            alignment: Alignment.centerRight,
            decoration: BoxDecoration(
              color: Tema.vermelho,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.delete_outline, color: Colors.white),
          ),
          onDismissed: (_) => _remover(item),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                LinhaItem(item: item, aoTocar: () => _alternar(item)),
                const Divider(height: 1, color: Tema.linha),
              ],
            ),
          ),
        ));
      }
    }

    blocos.add(const SizedBox(height: 90));

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Tema.papel,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: ListView(padding: EdgeInsets.zero, children: blocos),
    );
  }
}

/// Lista sem nenhum item cadastrado.
class _SemItens extends StatelessWidget {
  const _SemItens();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 34),
        decoration: BoxDecoration(
          color: Tema.papel,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Tema.linha),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Tema.verdeSuave,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.add_shopping_cart, size: 26, color: Tema.verdeClaro),
            ),
            const SizedBox(height: 18),
            const Text('Sua lista começa aqui',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: Tema.tinta)),
            const SizedBox(height: 9),
            const Text(
              'Toque no botão + para adicionar o primeiro item. '
              'Tudo fica salvo no aparelho.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: Tema.fraco, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lista com itens, mas nenhum passa pelo filtro escolhido.
class _SemResultado extends StatelessWidget {
  const _SemResultado();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.filter_alt_off_outlined, size: 32, color: Tema.apagado),
            SizedBox(height: 14),
            Text('Nenhum item com esse filtro',
                style: TextStyle(fontSize: 14.5, color: Tema.tinta)),
            SizedBox(height: 7),
            Text('Troque a situação ou a categoria acima.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: Tema.fraco)),
          ],
        ),
      ),
    );
  }
}
