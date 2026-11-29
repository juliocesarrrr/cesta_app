# Histórico de alterações

Este arquivo registra o que mudou entre as versões do aplicativo e, mais
importante, **por que** cada mudança foi feita.

O formato segue o padrão [Keep a Changelog](https://keepachangelog.com/pt-BR/).

---

## [2.0.0] — 2026-11-28

Versão que troca a forma de guardar os dados e organiza o aplicativo em
torno de várias listas. É uma mudança de arquitetura, não só de aparência —
por isso a numeração sobe de 1 para 2.

### Adicionado

**Banco de dados SQLite com duas tabelas relacionadas.**
Entraram as tabelas `listas` e `itens`, ligadas por uma chave estrangeira com
`ON DELETE CASCADE`. Apagar uma lista remove os itens dela sem nenhuma linha
de Dart para isso: a regra está declarada no banco e é o SQLite que a cumpre.
Um índice em `itens(lista_id)` acelera a busca dos itens de cada lista.

**Várias listas de compras.**
O aplicativo deixou de ter uma lista única. Agora é possível manter "Mercado
da semana", "Farmácia" e "Churrasco de sábado" ao mesmo tempo, cada uma com
o seu próprio progresso. Uma tela nova (`tela_listas.dart`) mostra todas, com
a contagem de itens vinda de uma consulta com `LEFT JOIN` e `GROUP BY`.

**Filtro de itens por situação e por categoria.**
Duas linhas de etiquetas na tela da lista: a primeira filtra por situação
(todos, faltam, já no carrinho) e a segunda por categoria. A linha de
categorias só aparece quando a lista tem mais de uma, para não ocupar espaço
sem utilidade. A regra está em `aplicarFiltro`, uma função pura — recebe a
lista e os critérios, devolve a lista filtrada, e não toca em tela nem em
banco. É por isso que ela tem testes próprios.

**Ações de manutenção da lista.**
No menu da tela de itens entraram "Renomear lista", "Desmarcar todos" e
"Apagar os comprados". A primeira resolve o erro de digitação no nome; as
outras duas servem para reaproveitar a mesma lista na semana seguinte sem
recadastrar tudo.

**Confirmação ao apagar uma lista.**
Apagar item continua oferecendo "Desfazer" depois do fato, porque é barato
de reverter. Apagar lista leva os itens junto, então agora pergunta antes.

**Testes automatizados ampliados.**
De 5 para 16 testes, cobrindo a regra do filtro, as contas de progresso, o
texto do compartilhamento e a conversão do item para as colunas do banco.

### Alterado

**O compartilhamento passou a identificar a lista.**
O texto enviado agora começa com o nome da lista ("Cesta - Mercado da
semana"), já que existe mais de uma e o destinatário precisa saber qual é.

**O cadastro de item agora exige escolher a lista de destino.**
Consequência direta de existirem várias: o item é criado já com o
`lista_id` preenchido.

### Removido

**A barra de digitação do rodapé.**
Era um campo solto que criava o item só com o nome, sem categoria. Com o
agrupamento e o filtro por categoria, um item sem categoria caía sempre em
"Outros" e atrapalhava as duas funções. O cadastro passou a ter um caminho
único — o botão flutuante — que sempre pede nome, quantidade e categoria.

**A dependência `shared_preferences`.**
Substituída pelo SQLite. Guardava a lista inteira como uma linha de texto
JSON, o que funcionava para uma lista só, mas não permite consultar,
relacionar nem contar sem carregar tudo na memória primeiro.

### Observações técnicas

**SQLite no navegador.** O Chrome não tem sistema de arquivos nem SQLite,
então o banco roda compilado em WebAssembly, pelo pacote
`sqflite_common_ffi_web`. Isso exige um passo extra antes de rodar na web:

```bash
dart run sqflite_common_ffi_web:setup
```

O comando cria `web/sqlite3.wasm` e `web/sqflite_sw.js`, e os dois precisam
estar no repositório. O próprio pacote se declara experimental — funciona,
mas é mais lento que o SQLite nativo do celular.

**Escolha de plataforma em tempo de compilação.** O arquivo
`lib/dados/plataforma/configurar.dart` usa importação condicional
(`export ... if (dart.library.js_interop)`) para que o código de navegador
não entre no aplicativo de celular, e vice-versa. A decisão acontece na
compilação, não durante a execução.

---

## [1.0.0] — 2026-09-27

Primeira versão entregue.

### Adicionado

- Lista de compras única, com itens agrupados por categoria.
- Marcar item como comprado, com barra de progresso no topo.
- Apagar item arrastando para o lado, com opção de desfazer.
- Compartilhamento do texto da lista por WhatsApp, e-mail ou cópia.
- Salvamento local com `shared_preferences`.
- Testes do texto compartilhado e da conversão do item.
