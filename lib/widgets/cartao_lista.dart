import 'package:flutter/material.dart';

import '../modelos/lista_compras.dart';
import '../tema.dart';

/// Cartao de uma lista na tela inicial: nome, progresso e contagem.
class CartaoLista extends StatelessWidget {
  final ListaCompras lista;
  final VoidCallback aoTocar;

  const CartaoLista({super.key, required this.lista, required this.aoTocar});

  @override
  Widget build(BuildContext context) {
    final vazia = lista.totalItens == 0;

    return InkWell(
      onTap: aoTocar,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
        decoration: BoxDecoration(
          color: Tema.papel,
          border: Border.all(color: Tema.linha),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          lista.nome,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600, color: Tema.tinta),
                        ),
                      ),
                      if (lista.concluida)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Tema.verdeSuave,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('Concluída',
                              style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: Tema.verde)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    vazia
                        ? 'Nenhum item ainda'
                        : '${lista.itensComprados} de ${lista.totalItens} no carrinho',
                    style: Tema.rotulo,
                  ),
                  const SizedBox(height: 9),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: lista.progresso,
                      minHeight: 5,
                      backgroundColor: Tema.linha,
                      valueColor: const AlwaysStoppedAnimation(Tema.verdeClaro),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            const Icon(Icons.chevron_right, color: Tema.apagado),
          ],
        ),
      ),
    );
  }
}
