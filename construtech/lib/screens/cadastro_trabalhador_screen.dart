import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/trabalhador.dart';
import '../services/database_service.dart';

/// Tela de cadastro e edição de trabalhadores vinculados a uma obra.
///
/// Recebe via arguments um Map com:
/// - 'obraId': int — ID da obra à qual o trabalhador será vinculado
/// - 'trabalhador': Trabalhador? — null para novo cadastro, objeto para edição
class CadastroTrabalhadorScreen extends StatefulWidget {
  const CadastroTrabalhadorScreen({super.key});

  @override
  State<CadastroTrabalhadorScreen> createState() =>
      _CadastroTrabalhadorScreenState();
}

class _CadastroTrabalhadorScreenState
    extends State<CadastroTrabalhadorScreen> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseService _db = DatabaseService();

  // Controllers dos campos do formulário
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _funcaoController = TextEditingController();
  final _salarioController = TextEditingController();

  bool _ativo = true;
  bool _isLoading = false;

  int? _obraId;
  Trabalhador? _trabalhadorParaEditar;

  // Funções comuns na construção civil para o dropdown
  final List<String> _funcoes = [
    'Pedreiro',
    'Eletricista',
    'Encanador',
    'Carpinteiro',
    'Mestre de Obras',
    'Ajudante',
    'Pintor',
    'Soldador',
    'Engenheiro Civil',
    'Técnico de Segurança',
    'Outro',
  ];
  String? _funcaoSelecionada;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments
        as Map<String, dynamic>?;

    if (args != null && _obraId == null) {
      _obraId = args['obraId'] as int?;
      final t = args['trabalhador'] as Trabalhador?;
      if (t != null) {
        _trabalhadorParaEditar = t;
        _preencherCamposEdicao(t);
      }
    }
  }

  /// Preenche os campos com os dados do trabalhador para edição.
  void _preencherCamposEdicao(Trabalhador t) {
    _nomeController.text = t.nome;
    _emailController.text = t.email;
    _salarioController.text = t.salario.toStringAsFixed(2);
    setState(() {
      _funcaoSelecionada =
          _funcoes.contains(t.funcao) ? t.funcao : 'Outro';
      _ativo = t.ativo;
    });
    if (!_funcoes.contains(t.funcao)) {
      _funcaoController.text = t.funcao;
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _funcaoController.dispose();
    _salarioController.dispose();
    super.dispose();
  }

  /// Salva ou atualiza o trabalhador no banco de dados SQLite.
  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final funcaoFinal = _funcaoSelecionada == 'Outro'
          ? _funcaoController.text.trim()
          : _funcaoSelecionada ?? '';

      final hoje =
          DateFormat('dd/MM/yyyy').format(DateTime.now());

      // Converte o salário digitado para double
      final salario = double.tryParse(
              _salarioController.text.replaceAll(',', '.')) ??
          0.0;

      final trabalhador = Trabalhador(
        id: _trabalhadorParaEditar?.id,
        obraId: _obraId!,
        nome: _nomeController.text.trim(),
        email: _emailController.text.trim(),
        funcao: funcaoFinal,
        salario: salario,
        ativo: _ativo,
        dataAdmissao:
            _trabalhadorParaEditar?.dataAdmissao ?? hoje,
      );

      if (_trabalhadorParaEditar != null) {
        // Atualiza registro existente no SQLite
        await _db.updateTrabalhador(trabalhador);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Trabalhador atualizado com sucesso!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        // Insere novo registro no SQLite
        await _db.insertTrabalhador(trabalhador);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Trabalhador cadastrado com sucesso!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }

      Navigator.pop(context);
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao salvar: ${e.toString()}'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = _trabalhadorParaEditar != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        title: Text(
          isEditing ? 'Editar Trabalhador' : 'Novo Trabalhador',
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1E3A5F),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ===== Dados Pessoais =====
                      _sectionTitle('Dados Pessoais', Icons.person_outlined),
                      const SizedBox(height: 12),

                      // Nome completo (campo obrigatório)
                      TextFormField(
                        controller: _nomeController,
                        textCapitalization: TextCapitalization.words,
                        decoration:
                            _inputDecoration('Nome completo *', Icons.badge_outlined),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Informe o nome do trabalhador';
                          }
                          if (v.trim().length < 3) {
                            return 'Nome muito curto';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // E-mail com validação de formato
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _inputDecoration(
                            'E-mail *', Icons.email_outlined),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Informe o e-mail';
                          }
                          if (!RegExp(r'^[\w.-]+@([\w-]+\.)+[\w]{2,4}$')
                              .hasMatch(v.trim())) {
                            return 'Formato de e-mail inválido';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // ===== Dados Profissionais =====
                      _sectionTitle(
                          'Dados Profissionais', Icons.work_outlined),
                      const SizedBox(height: 12),

                      // Função — DropdownButtonFormField
                      DropdownButtonFormField<String>(
                        value: _funcaoSelecionada,
                        decoration:
                            _inputDecoration('Função *', Icons.engineering_outlined),
                        items: _funcoes
                            .map((f) => DropdownMenuItem(
                                  value: f,
                                  child: Text(f),
                                ))
                            .toList(),
                        onChanged: (val) =>
                            setState(() => _funcaoSelecionada = val),
                        validator: (v) => v == null
                            ? 'Selecione a função do trabalhador'
                            : null,
                      ),

                      // Campo de função personalizada quando "Outro" selecionado
                      if (_funcaoSelecionada == 'Outro') ...[
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _funcaoController,
                          textCapitalization: TextCapitalization.words,
                          decoration: _inputDecoration(
                              'Especifique a função *', Icons.edit_outlined),
                          validator: (v) {
                            if (_funcaoSelecionada == 'Outro' &&
                                (v == null || v.trim().isEmpty)) {
                              return 'Especifique a função';
                            }
                            return null;
                          },
                        ),
                      ],
                      const SizedBox(height: 14),

                      // Salário com validação numérica
                      TextFormField(
                        controller: _salarioController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: _inputDecoration(
                            'Salário (R\$) *', Icons.attach_money),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return 'Informe o salário';
                          }
                          final val =
                              double.tryParse(v.replaceAll(',', '.'));
                          if (val == null || val < 0) {
                            return 'Salário inválido';
                          }
                          return null;
                        },
                      ),
                      const Divider(height: 28),

                      // Switch: Trabalhador ativo — componente interativo
                      SwitchListTile(
                        title: const Text(
                          'Trabalhador ativo',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          _ativo
                              ? 'Trabalhador vinculado à obra'
                              : 'Trabalhador desativado',
                          style: const TextStyle(fontSize: 12),
                        ),
                        value: _ativo,
                        onChanged: (val) =>
                            setState(() => _ativo = val),
                        activeColor: const Color(0xFF1E3A5F),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Botão salvar
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _salvar,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : Icon(isEditing ? Icons.save : Icons.person_add),
                  label: Text(
                    isEditing
                        ? 'Salvar Alterações'
                        : 'Cadastrar Trabalhador',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3A5F),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF1E3A5F)),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E3A5F),
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(String label, IconData? icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: icon != null ? Icon(icon, size: 20) : null,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      filled: true,
      fillColor: Colors.grey.shade50,
      isDense: true,
    );
  }
}
