import 'package:flutter/material.dart';
import '../models/obra.dart';
import '../services/database_service.dart';

/// Provider responsável pelo gerenciamento de estado da lista de obras.
///
/// Utiliza ChangeNotifier para notificar widgets dependentes sobre
/// alterações nos dados, implementando o padrão Provider.
class ObraProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();

  List<Obra> _obras = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters para expor o estado de forma segura (somente leitura)
  List<Obra> get obras => List.unmodifiable(_obras);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Contagem por status para o dashboard
  int get totalObras => _obras.length;
  int get obrasEmAndamento =>
      _obras.where((o) => o.status == 'Em andamento').length;
  int get obrasConcluidas =>
      _obras.where((o) => o.status == 'Concluída').length;

  /// Carrega todas as obras do banco de dados e notifica os listeners.
  Future<void> loadObras() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _obras = await _db.getObras();
    } catch (e) {
      _errorMessage = 'Erro ao carregar obras: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners(); // Notifica widgets para re-renderizar
    }
  }

  /// Adiciona uma nova obra no banco e recarrega a lista.
  Future<void> addObra(Obra obra) async {
    try {
      await _db.insertObra(obra);
      await loadObras();
    } catch (e) {
      _errorMessage = 'Erro ao cadastrar obra: ${e.toString()}';
      notifyListeners();
      rethrow;
    }
  }

  /// Atualiza uma obra existente e recarrega a lista.
  Future<void> updateObra(Obra obra) async {
    try {
      await _db.updateObra(obra);
      await loadObras();
    } catch (e) {
      _errorMessage = 'Erro ao atualizar obra: ${e.toString()}';
      notifyListeners();
      rethrow;
    }
  }

  /// Remove uma obra pelo ID e recarrega a lista.
  Future<void> deleteObra(int id) async {
    try {
      await _db.deleteObra(id);
      await loadObras();
    } catch (e) {
      _errorMessage = 'Erro ao excluir obra: ${e.toString()}';
      notifyListeners();
      rethrow;
    }
  }

  /// Limpa a mensagem de erro.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
