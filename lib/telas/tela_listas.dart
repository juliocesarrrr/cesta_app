import 'package:flutter/material.dart';

import '../modelos/lista_compras.dart';
import '../servicos/repositorio_listas.dart';
import '../tema.dart';
import '../widgets/cartao_lista.dart';
import 'folha_nova_lista.dart';
import 'tela_itens.dart';

/// Tela inicial: as listas de compras guardadas no banco.
class TelaListas extends StatefulWidget {
  const TelaListas({super.key});

  @override
  State<TelaListas> createState() => _TelaListasState();
}

class _TelaListasState extends State<TelaListas> {
  final _repositorio = RepositorioListas();

  List<ListaCompras> _listas = <ListaCompras>[];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  /// Recarrega do banco. E chamado ao abrir a tela e toda vez que o
  /// usuario volta da tela de itens, para os totais virem atualizados.
  Future<void> _carregar() async {
    final listas = await _repositorio.carregar();
    if (!mounted) return;
    setState(() {
      _listas = listas;
      _carregando = false;
    });
  }

  Future<void> _criar() async {
    final nome = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const FolhaNovaLista(),
    );
    if (nome == null) return;

    await _repositorio.criar(ListaCompras.nova(nome: nome));
    await _carregar();
  }

  Future<void> _apagar(ListaCompras lista) async {
    await _repositorio.apagar(lista.id);
    await _carregar();

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${lista.nome} apagada')));
  }

  Future<void> _abrir(ListaCompras lista) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => TelaItens(lista: lista)),
    );
    await _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _criar,
        tooltip: 'Nova lista',
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('CESTA', style: Tema.marca),
                  const SizedBox(height: 10),
                  const Text('Minhas listas', style: Tema.titulo),
                  const SizedBox(height: 6),
                  Text(
                    _listas.isEmpty
                        ? 'Nenhuma lista ainda'
                        : '${_listas.length} ${_listas.length == 1 ? "lista" : "listas"}',
                    style: Tema.rotulo,
                  ),
                ],
              ),
            ),
            Expanded(
              child: _carregando
                  ? const Center(child: CircularProgressIndicator())
                  : _listas.isEmpty
                      ? const _SemListas()
                      : _corpo(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _corpo() {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 90),
      itemCount: _listas.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final lista = _listas[i];
        return Dismissible(
          key: ValueKey(lista.id),
          direction: DismissDirection.endToStart,
          confirmDismiss: (_) => _confirmarExclusao(lista),
          background: Container(
            padding: const EdgeInsets.only(right: 20),
            alignment: Alignment.centerRight,
            decoration: BoxDecoration(
              color: Tema.vermelho,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.delete_outline, color: Colors.white),
          ),
          onDismissed: (_) => _apagar(lista),
          child: CartaoLista(lista: lista, aoTocar: () => _abrir(lista)),
        );
      },
    );
  }

  /// Apagar lista e diferente de apagar item: leva os itens junto, entao
  /// pergunta antes em vez de oferecer desfazer depois.
  Future<bool> _confirmarExclusao(ListaCompras lista) async {
    final resposta = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Apagar lista?'),
        content: Text(
          lista.totalItens == 0
              ? 'A lista "${lista.nome}" será removida.'
              : 'A lista "${lista.nome}" e os seus ${lista.totalItens} itens serão removidos.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Tema.vermelho),
            child: const Text('Apagar'),
          ),
        ],
      ),
    );
    return resposta ?? false;
  }
}

class _SemListas extends StatelessWidget {
  const _SemListas();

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
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _IconeCaixa(),
            SizedBox(height: 18),
            Text('Crie sua primeira lista',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: Tema.tinta)),
            SizedBox(height: 9),
            Text(
              'Você pode ter uma lista para o mercado, outra para a farmácia, '
              'e trocar entre elas quando quiser.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: Tema.fraco, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconeCaixa extends StatelessWidget {
  const _IconeCaixa();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: Tema.verdeSuave,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Icon(Icons.shopping_basket_outlined, size: 26, color: Tema.verdeClaro),
    );
  }
}
