/// Escolhe a configuracao certa de banco conforme a plataforma, em tempo
/// de compilacao.
///
/// Quem importa este arquivo chama apenas configurarBanco(). Se o programa
/// esta sendo compilado para a web, o Dart usa banco_web.dart; em qualquer
/// outro caso, banco_nativo.dart. Nenhuma das duas versoes entra no
/// aplicativo da outra, o que evita carregar codigo de navegador num
/// aplicativo de celular.
export 'banco_nativo.dart'
    if (dart.library.js_interop) 'banco_web.dart';
