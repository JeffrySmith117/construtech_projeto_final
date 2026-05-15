import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/obra_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/obra_detail_screen.dart';
import 'screens/cadastro_obra_screen.dart';
import 'screens/cadastro_trabalhador_screen.dart';
import 'models/obra.dart';

/// Ponto de entrada do aplicativo ConstruTech.
void main() {
  // Garante a inicialização do Flutter antes de qualquer acesso nativo
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ConstruTechApp());
}

/// Widget raiz do aplicativo.
/// Configura o Provider global, tema e rotas nomeadas.
class ConstruTechApp extends StatelessWidget {
  const ConstruTechApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      // Registra os providers disponíveis globalmente no app
      providers: [
        ChangeNotifierProvider(create: (_) => ObraProvider()),
      ],
      child: MaterialApp(
        title: 'ConstruTech',
        debugShowCheckedModeBanner: false,

        // Configuração do tema visual do aplicativo
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1E3A5F),
            primary: const Color(0xFF1E3A5F),
          ),
          useMaterial3: true,
          fontFamily: 'Roboto',
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF1E3A5F),
            foregroundColor: Colors.white,
          ),
        ),

        // Rota inicial: splash screen verifica autenticação
        initialRoute: '/splash',

        // Rotas nomeadas para navegação entre telas
        routes: {
          '/splash': (context) => const SplashScreen(),
          '/login': (context) => const LoginScreen(),
          '/home': (context) => const HomeScreen(),
          '/cadastro-obra': (context) => const CadastroObraScreen(),
          '/cadastro-trabalhador': (context) =>
              const CadastroTrabalhadorScreen(),
        },

        // Geração dinâmica de rotas que requerem passagem de argumentos
        onGenerateRoute: (settings) {
          if (settings.name == '/obra-detail') {
            // Recebe o objeto Obra como argumento e passa para a tela
            final obra = settings.arguments as Obra;
            return MaterialPageRoute(
              settings: settings,
              builder: (context) => ObraDetailScreen(obra: obra),
            );
          }
          return null;
        },

        // Tela exibida em caso de rota não encontrada
        onUnknownRoute: (settings) => MaterialPageRoute(
          builder: (context) => const Scaffold(
            body: Center(child: Text('Página não encontrada')),
          ),
        ),
      ),
    );
  }
}
