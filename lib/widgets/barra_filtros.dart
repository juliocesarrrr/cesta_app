import 'package:flutter/material.dart';

import '../modelos/filtro.dart';
import '../tema.dart';

/// Barra de filtros da tela de itens.
///
/// Linha de cima: situacao do item (todos, faltam, ja no carrinho).
/// Linha de baixo: categoria, mostrada apenas quando a lista tem mais
/// de uma categoria — com uma so, o filtro nao teria o que fazer.
class BarraFiltros extends StatelessWidget {
  final FiltroStatus status;
  final String? categoria;
  final List<String> categorias;
  final ValueChanged<FiltroStatus> aoTrocarStatus;
  final ValueChanged<String?> aoTrocarCategoria;

  const BarraFiltros({
    super.key,
    required this.status,
    required this.categoria,
    required this.categorias,
    required this.aoTrocarStatus,
    required this.aoTrocarCategoria,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
          child: Row(
            children: FiltroStatus.values.map((f) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _Etiqueta(
                  texto: f.rotulo,
                  ativa: f == status,
                  aoTocar: () => aoTrocarStatus(f),
                ),
              );
            }).toList(),
          ),
        ),
        if (categorias.length > 1) ...[
          const SizedBox(height: 8),
          SizedBox(
            height: 32,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _Etiqueta(
                  texto: 'Todas',
                  ativa: categoria == null,
                  discreta: true,
                  aoTocar: () => aoTrocarCategoria(null),
                ),
                for (final c in categorias)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: _Etiqueta(
                      texto: c,
                      ativa: categoria == c,
                      discreta: true,
                      aoTocar: () => aoTrocarCategoria(c),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Etiqueta extends StatelessWidget {
  final String texto;
  final bool ativa;
  final bool discreta;
  final VoidCallback aoTocar;

  const _Etiqueta({
    required this.texto,
    required this.ativa,
    required this.aoTocar,
    this.discreta = false,
  });

  @override
  Widget build(BuildContext context) {
    // A linha de situacao usa verde cheio; a de categoria usa um tom
    // mais leve, para a tela nao ficar com dois destaques brigando.
    final fundoAtivo = discreta ? Tema.verdeSuave : Tema.verde;
    final textoAtivo = discreta ? Tema.verde : Colors.white;

    return GestureDetector(
      onTap: aoTocar,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: ativa ? fundoAtivo : Tema.papel,
          border: Border.all(color: ativa ? fundoAtivo : Tema.linha),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          texto,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: ativa ? FontWeight.w600 : FontWeight.w400,
            color: ativa ? textoAtivo : Tema.fraco,
          ),
        ),
      ),
    );
  }
}
