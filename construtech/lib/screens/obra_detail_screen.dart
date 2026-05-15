import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/obra.dart';
import '../models/trabalhador.dart';
import '../providers/obra_provider.dart';
import '../services/database_service.dart';
import '../widgets/trabalhador_card.dart';

/// Tela de detalhe de uma obra, com listagem e gerenciamento de trabalhadores.
///
/// Fluxo: Home → ObraDetail → CadastroTrabalhador
/// Recebe o objeto [Obra] como argumento de navegação.
class ObraDetailScreen extends StatefulWidget {
  final Obra obra;

  const ObraDetailScreen({super.key, required this.obra});

  @override
  State<ObraDetailScreen> createState() => _ObraDetailScreenState();
}

class _ObraDetailScreenState extends State<ObraDetailScreen> {
  final DatabaseService _db = DatabaseService();

  List<Trabalhador> _trabalhadores = [];
  bool _isLoading = true;
  String? _errorMessage;

  // Armazena a obra atual (pode ser atualizada após edição)
  late Obra _obra;

  @override
  void initState() {
    super.initState();
    _obra = widget.obra;
    _carregarTrabalhadores();
  }

  /// Carrega a lista de trabalhadores da obra atual do SQLite.
  Future<void> _carregarTrabalhadores() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final lista = await _db.getTrabalhadores(_obra.id!);
      setState(() {
        _trabalhadores = lista;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Erro ao carregar trabalhadores: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  /// Navega para edição da obra e recarrega se houve mudanças.
  Future<void> _editarObra() async {
    await Navigator.pushNamed(
      context,
      '/cadastro-obra',
      arguments: _obra,
    );

    // Recarrega a obra atualizada do banco após edição
    if (!mounted) return;
    final obraAtualizada = await _db.getObraById(_obra.id!);
    if (obraAtualizada != null) {
      setState(() => _obra = obraAtualizada);
      context.read<ObraProvider>().loadObras();
    }
  }

  /// Exibe diálogo de confirmação e remove um trabalhador.
  Future<void> _confirmarRemocaoTrabalhador(Trabalhador t) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remover Trabalhador'),
        content: Text('Deseja remover ${t.nome} desta obra?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Remover',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await _db.deleteTrabalhador(t.id!);
      await _carregarTrabalhadores();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${t.nome} removido da obra.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  /// Navega para edição de um trabalhador.
  Future<void> _editarTrabalhador(Trabalhador t) async {
    await Navigator.pushNamed(
      context,
      '/cadastro-trabalhador',
      arguments: {'obraId': _obra.id!, 'trabalhador': t},
    );
    await _carregarTrabalhadores();
  }

  /// Retorna a cor correspondente ao status da obra.
  Color _statusColor(String status) {
    switch (status) {
      case 'Em andamento':
        return Colors.blue;
      case 'Concluída':
        return Colors.green;
      case 'Pausada':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(_obra.status);

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        title: Text(
          _obra.nome,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: const Color(0xFF1E3A5F),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          // Botão editar obra
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Colors.white),
            onPressed: _editarObra,
            tooltip: 'Editar obra',
          ),
        ],
      ),
      body: Column(
        children: [
          // Card de informações da obra
          Container(
            color: const Color(0xFF1E3A5F),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status badge
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: statusColor.withOpacity(0.5)),
                          ),
                          child: Text(
                            _obra.status,
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        if (!_obra.ativo)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'INATIVA',
                              style:
                                  TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Informações da obra
                    _infoRow(Icons.person_outlined, 'Responsável',
                        _obra.responsavel),
                    const SizedBox(height: 6),
                    _infoRow(Icons.location_on_outlined, 'Endereço',
                        '${_obra.endereco}, ${_obra.bairro}'),
                    const SizedBox(height: 6),
                    _infoRow(Icons.location_city_outlined, 'Cidade',
                        '${_obra.cidade} - ${_obra.uf} | CEP: ${_obra.cep}'),
                    const SizedBox(height: 6),
                    _infoRow(Icons.calendar_today_outlined, 'Início',
                        _obra.dataInicio),
                    const SizedBox(height: 12),

                    // Barra de progresso
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Progresso',
                            style: TextStyle(
                                fontWeight: FontWeight.w500, fontSize: 13)),
                        Text(
                          '${(_obra.progresso * 100).toInt()}%',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: _obra.progresso,
                      backgroundColor: Colors.grey.shade200,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(statusColor),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Seção de trabalhadores
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                const Icon(Icons.people_outline,
                    color: Color(0xFF1E3A5F), size: 20),
                const SizedBox(width: 6),
                const Text(
                  'Trabalhadores',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF1E3A5F),
                  ),
                ),
                const Spacer(),
                // Contador de trabalhadores
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E3A5F).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_trabalhadores.length}',
                    style: const TextStyle(
                      color: Color(0xFF1E3A5F),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Lista de trabalhadores
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline,
                                color: Colors.red, size: 48),
                            const SizedBox(height: 12),
                            Text(_errorMessage!,
                                textAlign: TextAlign.center),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: _carregarTrabalhadores,
                              child: const Text('Tentar novamente'),
                            ),
                          ],
                        ),
                      )
                    : _trabalhadores.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.person_add_outlined,
                                    size: 64,
                                    color: Colors.grey.shade300),
                                const SizedBox(height: 12),
                                Text(
                                  'Nenhum trabalhador cadastrado.\nToque em + para adicionar.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      color: Colors.grey.shade500),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _carregarTrabalhadores,
                            color: const Color(0xFF1E3A5F),
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 4),
                              itemCount: _trabalhadores.length,
                              itemBuilder: (context, index) {
                                final t = _trabalhadores[index];
                                return TrabalhadorCard(
                                  trabalhador: t,
                                  onEdit: () => _editarTrabalhador(t),
                                  onDelete: () =>
                                      _confirmarRemocaoTrabalhador(t),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),

      // FAB para adicionar trabalhador
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.pushNamed(
            context,
            '/cadastro-trabalhador',
            arguments: {'obraId': _obra.id!, 'trabalhador': null},
          );
          await _carregarTrabalhadores();
        },
        backgroundColor: const Color(0xFF1E3A5F),
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: const Text('Trabalhador',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  /// Constrói uma linha de informação com ícone, label e valor.
  Widget _infoRow(IconData icon, String label, String valor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: Colors.grey),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        Expanded(
          child: Text(
            valor,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
