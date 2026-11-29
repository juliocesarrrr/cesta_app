import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// Configuracao do banco para o navegador.
///
/// No Chrome nao existe sistema de arquivos, entao o SQLite roda compilado
/// em WebAssembly e guarda os dados no armazenamento do proprio navegador.
/// Trocar a "fabrica" avisa o sqflite para usar esse caminho.
void configurarBanco() {
  databaseFactory = databaseFactoryFfiWeb;
}
