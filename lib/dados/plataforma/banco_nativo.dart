/// Configuracao do banco para Android, iOS, Windows, Linux e macOS.
///
/// Nesses sistemas o sqflite ja sabe abrir o arquivo do banco sozinho,
/// entao nao ha nada a fazer. A funcao existe para que o resto do codigo
/// possa chamar sempre a mesma coisa, sem perguntar onde esta rodando.
void configurarBanco() {}
