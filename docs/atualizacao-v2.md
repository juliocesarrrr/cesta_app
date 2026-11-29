# Atualização v2.0.0 — o que mudou e por quê

Documento de acompanhamento da versão 2 do **Cesta**. A lista seca de
alterações está em [CHANGELOG.md](../CHANGELOG.md); aqui cada mudança
aparece com a tela correspondente e o motivo por trás dela.

---

## O resumo em uma frase

A versão 1 guardava **uma lista** num arquivo de texto. A versão 2 guarda
**várias listas** num banco de dados relacional, com filtro para encontrar
o que interessa dentro de cada uma.

![Comparação entre a versão 1 e a versão 2](imagens/00-antes-e-depois.png)

Repare em duas diferenças na imagem acima. À esquerda, a versão antiga abria
direto nos itens — não existia o conceito de "outra lista". E no rodapé havia
uma barra de digitação, que foi removida nesta versão pelo motivo explicado
mais abaixo.

---

## 1. Várias listas

Esta foi a decisão de produto, e todas as outras vieram dela.

Antes existia uma lista única. Resolvia o mercado, mas não a farmácia nem o
churrasco de sábado — na prática, ou se misturava tudo, ou se apagava a lista
anterior para começar outra.

Agora o aplicativo abre numa tela de listas, cada uma com o próprio progresso.
A etiqueta "Concluída" aparece sozinha quando todos os itens foram comprados.

<img src="imagens/01-minhas-listas.png" width="320" alt="Tela de listas">

Apagar uma lista pede confirmação, diferente de apagar item — que continua
oferecendo "Desfazer" depois do fato. O critério é o custo de reverter: um
item perdido se redigita em segundos, uma lista inteira não.

---

## 2. Banco de dados SQLite

Esta é a mudança mais importante, e ela **só fez sentido por causa da
anterior**.

Com uma lista plana, guardar tudo como texto funcionava. Com duas coisas
ligadas entre si — lista e item — deixou de servir: para mostrar "3 de 7 no
carrinho" em cada cartão da tela acima seria preciso carregar todos os itens
de todas as listas na memória e contar em Dart.

Com SQL, o banco conta sozinho:

```sql
SELECT  l.id, l.nome, l.criada_em,
        COUNT(i.id)                  AS total_itens,
        COALESCE(SUM(i.comprado), 0) AS itens_comprados
FROM    listas l
LEFT JOIN itens i ON i.lista_id = l.id
GROUP BY l.id, l.nome, l.criada_em
ORDER BY l.criada_em DESC
```

A estrutura são duas tabelas ligadas por chave estrangeira:

```sql
CREATE TABLE listas (
  id        TEXT PRIMARY KEY,
  nome      TEXT NOT NULL,
  criada_em TEXT NOT NULL
);

CREATE TABLE itens (
  id         TEXT PRIMARY KEY,
  lista_id   TEXT NOT NULL,
  nome       TEXT NOT NULL,
  quantidade TEXT NOT NULL DEFAULT '',
  categoria  TEXT NOT NULL DEFAULT 'Outros',
  comprado   INTEGER NOT NULL DEFAULT 0,
  FOREIGN KEY (lista_id) REFERENCES listas (id) ON DELETE CASCADE
);
```

O detalhe que prova que é um banco relacional de verdade está na última
linha: **`ON DELETE CASCADE`**. Quando uma lista é apagada, os itens dela
somem junto — e não existe nenhuma linha de Dart fazendo isso. A regra está
declarada no banco, e quem a cumpre é o SQLite.

---

## 3. Filtro por situação e por categoria

Com listas maiores, ver tudo de uma vez atrapalha. No corredor do mercado o
que importa é o que **ainda falta pegar**.

A primeira linha de etiquetas filtra por situação; a segunda, por categoria.
A linha de categorias só aparece quando a lista tem mais de uma — com uma só,
o filtro não teria o que fazer.

| Sem filtro | Só o que falta | Só hortifruti |
| --- | --- | --- |
| <img src="imagens/02-itens-da-lista.png" width="240" alt="Lista sem filtro"> | <img src="imagens/03-filtro-faltam.png" width="240" alt="Filtro mostrando só o que falta"> | <img src="imagens/04-filtro-categoria.png" width="240" alt="Filtro por categoria"> |

Duas decisões por trás disso:

**A escolha do filtro não é salva no banco.** É uma decisão do momento, não um
dado do usuário. Guardar isso seria confundir estado de interface com
informação.

**A regra do filtro é uma função pura.** `aplicarFiltro` recebe a lista e os
critérios, devolve a lista filtrada, e não toca em tela nem em banco. É por
isso que ela tem sete testes que rodam sem abrir o aplicativo:

```bash
flutter test
```

---

## 4. Barra de digitação removida

Na versão 1 havia um campo no rodapé que criava o item só com o nome, sem
categoria. Todo item cadastrado por ali caía em "Outros".

Isso passou a ser um problema quando chegaram o agrupamento e o filtro por
categoria: um item sem categoria atrapalhava as duas funções. O cadastro
passou a ter um caminho único — o botão flutuante — que sempre pergunta nome,
quantidade e categoria.

<img src="imagens/05-novo-item.png" width="320" alt="Folha de cadastro de item">

É uma remoção com motivo, não uma simplificação por gosto: a barra brigava
com o filtro.

---

## 5. O compartilhamento agora identifica a lista

Como existe mais de uma lista, o texto enviado começa com o nome dela.

<img src="imagens/06-compartilhar.png" width="320" alt="Folha de compartilhamento">

Os três destinos continuam: WhatsApp, e-mail e copiar. Se o navegador não
oferecer o menu de compartilhamento do sistema, o aplicativo detecta a falha,
copia o texto sozinho e avisa na tela.

---

## Observação técnica: SQLite dentro do navegador

O Chrome não tem sistema de arquivos nem SQLite. Para o banco funcionar na
web, o SQLite roda compilado em **WebAssembly**, pelo pacote
`sqflite_common_ffi_web`.

Isso exige um passo a mais antes de rodar:

```bash
dart run sqflite_common_ffi_web:setup
```

O comando cria `web/sqlite3.wasm` e `web/sqflite_sw.js`, e os dois precisam
estar no repositório — sem eles o aplicativo abre e falha ao ler o banco.

A escolha entre a versão de navegador e a nativa acontece **em tempo de
compilação**, por importação condicional em
`lib/dados/plataforma/configurar.dart`:

```dart
export 'banco_nativo.dart'
    if (dart.library.js_interop) 'banco_web.dart';
```

Assim o código de navegador não entra no aplicativo de celular, e vice-versa.

---

## Como testar as mudanças

```bash
flutter pub get
dart run sqflite_common_ffi_web:setup
flutter run -d chrome
```

Roteiro que exercita tudo o que mudou:

1. Crie duas listas pelo botão **+**.
2. Adicione itens de categorias diferentes numa delas.
3. Marque alguns como comprados e use o filtro **Faltam**.
4. Recarregue a página com **F5** — os dados continuam lá.
5. Volte, arraste uma lista para o lado e confirme a exclusão.
6. Abra de novo: os itens daquela lista sumiram junto, por conta do
   `ON DELETE CASCADE`.

O passo 6 é o que demonstra que se trata de um banco relacional, e não de um
arquivo de texto.
