import 'package:flutter/material.dart';

import '../tema.dart';

/// Folha que sobe de baixo para criar ou renomear uma lista.
///
/// Devolve o nome digitado por Navigator.pop, ou null se o usuario
/// fechar sem confirmar.
class FolhaNovaLista extends StatefulWidget {
  /// Quando vem preenchido, a folha abre em modo de renomear.
  final String? nomeAtual;

  const FolhaNovaLista({super.key, this.nomeAtual});

  @override
  State<FolhaNovaLista> createState() => _FolhaNovaListaState();
}

class _FolhaNovaListaState extends State<FolhaNovaLista> {
  late final TextEditingController _nome =
      TextEditingController(text: widget.nomeAtual ?? '');

  bool get _renomeando => widget.nomeAtual != null;

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  void _confirmar() {
    final nome = _nome.text.trim();
    if (nome.isEmpty) return;
    Navigator.of(context).pop(nome);
  }

  @override
  Widget build(BuildContext context) {
    final teclado = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: teclado),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: const BoxDecoration(
          color: Tema.papel,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD7E0DC),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(_renomeando ? 'Renomear lista' : 'Nova lista',
                style: const TextStyle(
                    fontSize: 19, fontWeight: FontWeight.w700, color: Tema.tinta)),
            const SizedBox(height: 22),
            const Text('NOME DA LISTA', style: Tema.campo),
            const SizedBox(height: 8),
            TextField(
              controller: _nome,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              onSubmitted: (_) => _confirmar(),
              decoration: InputDecoration(
                hintText: 'Mercado da semana',
                hintStyle: const TextStyle(color: Tema.apagado, fontSize: 14.5),
                filled: true,
                fillColor: Tema.fundo,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Tema.linha),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Tema.linha),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Tema.verde, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: _confirmar,
                style: FilledButton.styleFrom(
                  backgroundColor: Tema.verde,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(_renomeando ? 'Salvar' : 'Criar lista',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
