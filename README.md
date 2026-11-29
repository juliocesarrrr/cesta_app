# Cesta — lista de compras

Aplicativo em Dart/Flutter para organizar compras: várias listas, itens por
categoria, filtro por situação, e envio da lista pronta para outra pessoa.

Tudo fica gravado num banco de dados SQLite dentro do próprio aparelho.

O que mudou em cada versão está em [CHANGELOG.md](CHANGELOG.md), e a
atualização mais recente, com telas e explicações, em
[docs/atualizacao-v2.md](docs/atualizacao-v2.md).

![Telas do aplicativo](docs/imagens/00-antes-e-depois.png)

## Requisitos do projeto atendidos

A lista do trabalho pede pelo menos um item. Este projeto entrega **dois**:

**1. Banco de dados local — SQLite.** Os dados ficam em duas tabelas
relacionadas, com chave estrangeira e exclusão em cascata. Toda a estrutura
está em `lib/dados/banco.dart`:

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

CREATE INDEX idx_itens_lista ON itens (lista_id);
```

As consultas são SQL de verdade. A da tela inicial, por exemplo, traz cada
lista já com a contagem de itens:

```sql
SELECT  l.id, l.nome, l.criada_em,
        COUNT(i.id)                  AS total_itens,
        COALESCE(SUM(i.comprado), 0) AS itens_comprados
FROM    listas l
LEFT JOIN itens i ON i.lista_id = l.id
GROUP BY l.id, l.nome, l.criada_em
ORDER BY l.criada_em DESC
```

**2. Compartilhamento.** O botão de compartilhar monta o texto da lista e
oferece três destinos: WhatsApp, e-mail e copiar. Se o navegador não suportar
o menu do sistema, o aplicativo detecta e copia sozinho, avisando na tela.

O aplicativo **não usa internet** para funcionar. Só o botão do WhatsApp abre
um endereço externo, e isso é opcional.

## Estrutura do código

```
lib/
├── main.dart                        Ponto de entrada e tema
├── tema.dart                        Cores e estilos em um lugar só
├── dados/
│   ├── banco.dart                   Abre o SQLite e cria as tabelas
│   └── plataforma/
│       ├── configurar.dart          Escolhe a versão certa por plataforma
│       ├── banco_nativo.dart        Android, iOS, Windows, Linux, macOS
│       └── banco_web.dart           Navegador (SQLite em WebAssembly)
├── modelos/
│   ├── lista_compras.dart           Uma lista, com progresso e totais
│   ├── item_compra.dart             Um item e as categorias
│   └── filtro.dart                  Regra do filtro (função pura)
├── servicos/
│   ├── repositorio_listas.dart      SQL das listas
│   ├── repositorio_itens.dart       SQL dos itens
│   └── texto_lista.dart             Monta o texto do compartilhamento
├── telas/
│   ├── tela_listas.dart             Minhas listas
│   ├── tela_itens.dart              Itens de uma lista, com filtro
│   ├── folha_nova_lista.dart        Criar ou renomear lista
│   ├── folha_novo_item.dart         Cadastro de item
│   └── folha_compartilhar.dart      Prévia e destinos do envio
└── widgets/
    ├── cartao_lista.dart            Cartão de lista na tela inicial
    ├── barra_filtros.dart           Etiquetas de filtro
    └── linha_item.dart              Uma linha da lista
test/
├── filtro_test.dart                 Regra do filtro
├── texto_lista_test.dart            Texto compartilhado e conversão do item
└── lista_compras_test.dart          Progresso e porcentagem
```

A separação segue uma regra: **a tela não sabe onde os dados moram**. Ela pede
"carregar", "inserir" e "apagar" aos repositórios, que são os únicos que
escrevem SQL. Se um dia a lista precisar ir para um servidor, só os arquivos
de `servicos/` e `dados/` mudam — nenhuma tela é tocada.

## Como rodar

```bash
cd cesta_app
flutter create --project-name cesta_app .
flutter pub get
```

**Passo obrigatório para rodar no navegador.** O SQLite não existe no Chrome,
então ele roda compilado em WebAssembly. Este comando baixa os dois arquivos
necessários para dentro da pasta `web`:

```bash
dart run sqflite_common_ffi_web:setup
```

Ele cria `web/sqlite3.wasm` e `web/sqflite_sw.js`. **Os dois precisam ser
enviados ao repositório** — sem eles o aplicativo abre e quebra ao tentar ler
o banco. Rode o comando uma vez e confira que os arquivos apareceram.

Depois:

```bash
flutter run -d chrome
```

No Android e no iOS esse passo não é necessário: o SQLite já faz parte do
sistema.

### Testes

```bash
flutter test
```

São dezesseis testes cobrindo a regra do filtro, o texto do compartilhamento,
a conversão do item para as colunas do banco e as contas de progresso.

## As telas

| Tela | Arquivo | O que faz |
| --- | --- | --- |
| Minhas listas | `tela_listas.dart` | Todas as listas, com progresso de cada uma |
| Nova lista | `folha_nova_lista.dart` | Cria ou renomeia uma lista |
| Itens | `tela_itens.dart` | Itens agrupados por categoria, com filtro |
| Novo item | `folha_novo_item.dart` | Nome, quantidade e categoria |
| Compartilhar | `folha_compartilhar.dart` | Prévia do texto e destinos |

## Telas

| Minhas listas | Itens com filtro | Filtro ativo |
| --- | --- | --- |
| <img src="docs/imagens/01-minhas-listas.png" width="230" alt="Tela de listas"> | <img src="docs/imagens/02-itens-da-lista.png" width="230" alt="Itens da lista"> | <img src="docs/imagens/03-filtro-faltam.png" width="230" alt="Filtro por situação"> |

| Filtro por categoria | Novo item | Compartilhar |
| --- | --- | --- |
| <img src="docs/imagens/04-filtro-categoria.png" width="230" alt="Filtro por categoria"> | <img src="docs/imagens/05-novo-item.png" width="230" alt="Cadastro de item"> | <img src="docs/imagens/06-compartilhar.png" width="230" alt="Compartilhamento"> |

## Decisões que valem explicar

**Duas tabelas em vez de uma.** Cada item pertence a uma lista pela coluna
`lista_id`. A chave estrangeira com `ON DELETE CASCADE` faz o banco apagar os
itens sozinho quando a lista é removida — não existe código Dart fazendo essa
limpeza, é o próprio SQLite que garante.

**O filtro é uma função pura.** `aplicarFiltro` recebe a lista e os critérios
e devolve a lista filtrada, sem tocar em tela nem em banco. É por isso que dá
para testar toda a regra sem abrir o aplicativo.

**A escolha do filtro não vai para o banco.** É uma decisão do momento, não um
dado do usuário. Guardar isso seria confundir estado de tela com informação.

**Importação condicional por plataforma.** O arquivo `configurar.dart` usa
`export ... if (dart.library.js_interop)` para que o código de navegador não
entre no aplicativo de celular, e vice-versa. A decisão acontece na
compilação, não em tempo de execução.

**Sem barra de digitação na tela da lista.** O cadastro acontece por um botão
flutuante que abre a folha com nome, quantidade e categoria. Um campo solto no
rodapé convidava a cadastrar item sem categoria, o que estragava o
agrupamento e o filtro.

## Versões dos pacotes

Conferidas na documentação oficial em novembro de 2026:

- `sqflite` 2.4.6 — SQLite em Android, iOS e macOS.
- `sqflite_common_ffi_web` 1.2.2 — SQLite no navegador. O próprio pacote se
  declara experimental; funciona, mas é mais lento que o nativo.
- `share_plus` 13.3.0 — usa `SharePlus.instance.share(ShareParams(...))`. O
  antigo `Share.share('texto')` dos tutoriais está obsoleto.
- `url_launcher` 6.3.2 — usa `launchUrl(Uri)`, que substituiu `launch(String)`.
