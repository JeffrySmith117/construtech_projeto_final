import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/obra_provider.dart';
import '../models/obra.dart';
import '../widgets/obra_card.dart';

/// Tela principal do aplicativo exibindo a lista de obras cadastradas.
///
/// Utiliza o padrão Provider (Consumer) para reagir automaticamente às
/// mudanças de estado gerenciadas pelo ObraProvider.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _filtroStatus = 'Todos';

  // Opções de filtro por status
  final List<String> _statusOptions = [
    'Todos',
    'Em andamento',
    'Concluída',
    'Pausada',
  ];

  @override
  void initState() {
    super.initState();
    // Carrega as obras após o primeiro frame para evitar setState durante build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ObraProvider>().loadObras();
    });
  }

  /// Realiza logout limpando a sessão e redirecionando para o login.
  Future<void> _logout() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sair do sistema'),
        content: const Text('Deseja encerrar sua sessão?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E3A5F)),
            child: const Text('Sair',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', false);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  /// Exibe diálogo de confirmação de exclusão de obra.
  Future<void> _confirmarExclusao(Obra obra) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir Obra'),
        content: Text(
            'Deseja excluir "${obra.nome}" e todos os seus trabalhadores?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style:
                ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Excluir',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmar == true && mounted) {
      await context.read<ObraProvider>().deleteObra(obra.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Obra excluída com sucesso.'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        title: const Text(
          'ConstruTech',
          style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 20),
        ),
        backgroundColor: const Color(0xFF1E3A5F),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _logout,
            tooltip: 'Sair',
          ),
        ],
      ),
      body: Column(
        children: [
          // Dashboard de resumo — usa Consumer para reagir ao Provider
          Consumer<ObraProvider>(
            builder: (context, provider, _) => Container(
              color: const Color(0xFF1E3A5F),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  // Cards de resumo
                  Row(
                    children: [
                      _buildResumoCard(
                        'Total',
                        provider.totalObras.toString(),
                        Icons.business,
                        Colors.white,
                      ),
                      const SizedBox(width: 8),
                      _buildResumoCard(
                        'Andamento',
                        provider.obrasEmAndamento.toString(),
                        Icons.construction,
                        Colors.blue.shade200,
                      ),
                      const SizedBox(width: 8),
                      _buildResumoCard(
                        'Concluídas',
                        provider.obrasConcluidas.toString(),
                        Icons.check_circle,
                        Colors.green.shade200,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Chips de filtro por status
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _statusOptions.map((status) {
                        final selected = _filtroStatus == status;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(status,
                                style: TextStyle(
                                  color: selected
                                      ? const Color(0xFF1E3A5F)
                                      : Colors.white,
                                  fontSize: 12,
                                )),
                            selected: selected,
                            onSelected: (_) =>
                                setState(() => _filtroStatus = status),
                            selectedColor: Colors.white,
                            backgroundColor: Colors.transparent,
                            side:
                                const BorderSide(color: Colors.white38),
                            showCheckmark: false,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Lista de obras — reage ao estado do Provider
          Expanded(
            child: Consumer<ObraProvider>(
              builder: (context, provider, _) {
                // Exibe indicador de carregamento durante a busca no SQLite
                if (provider.isLoading) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                            color: Color(0xFF1E3A5F)),
                        SizedBox(height: 12),
                        Text('Carregando obras...'),
                      ],
                    ),
                  );
                }

                // Exibe mensagem de erro com opção de tentar novamente
                if (provider.errorMessage != null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline,
                              size: 64, color: Colors.red),
                          const SizedBox(height: 16),
                          Text(
                            provider.errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => provider.loadObras(),
                            icon: const Icon(Icons.refresh),
                            label: const Text('Tentar novamente'),
                            style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    const Color(0xFF1E3A5F),
                                foregroundColor: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // Filtra obras pelo status selecionado
                final obrasFiltradas = _filtroStatus == 'Todos'
                    ? provider.obras
                    : provider.obras
                        .where((o) => o.status == _filtroStatus)
                        .toList();

                // Estado vazio
                if (obrasFiltradas.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.construction,
                            size: 80,
                            color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        Text(
                          provider.obras.isEmpty
                              ? 'Nenhuma obra cadastrada.\nToque em + para adicionar.'
                              : 'Nenhuma obra com status "$_filtroStatus".',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Colors.grey.shade500, fontSize: 15),
                        ),
                      ],
                    ),
                  );
                }

                // ListView de obras com pull-to-refresh
                return RefreshIndicator(
                  color: const Color(0xFF1E3A5F),
                  onRefresh: () => provider.loadObras(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: obrasFiltradas.length,
                    itemBuilder: (context, index) {
                      final obra = obrasFiltradas[index];
                      return ObraCard(
                        obra: obra,
                        // Passa a obra como argumento para a tela de detalhe
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            '/obra-detail',
                            arguments: obra,
                          ).then((_) => provider.loadObras());
                        },
                        onDelete: () => _confirmarExclusao(obra),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),

      // FAB para cadastrar nova obra
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, '/cadastro-obra').then((_) {
            context.read<ObraProvider>().loadObras();
          });
        },
        backgroundColor: const Color(0xFF1E3A5F),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Nova Obra',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  /// Constrói um card de resumo para o dashboard.
  Widget _buildResumoCard(
      String label, String valor, IconData icon, Color cor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white24),
        ),
        child: Row(
          children: [
            Icon(icon, color: cor, size: 20),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(valor,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18)),
                Text(label,
                    style: const TextStyle(
                        color: Colors.white60, fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
