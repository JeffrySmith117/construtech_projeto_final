import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/obra.dart';
import '../providers/obra_provider.dart';
import '../services/api_service.dart';

/// Tela de cadastro e edição de obras.
///
/// Funcionalidades:
/// - Busca de endereço automática via API ViaCEP (REST)
/// - Seleção de status com RadioButton
/// - Toggle ativo/inativo com Switch
/// - Slider de progresso da obra
/// - Validação completa de todos os campos
class CadastroObraScreen extends StatefulWidget {
  const CadastroObraScreen({super.key});

  @override
  State<CadastroObraScreen> createState() => _CadastroObraScreenState();
}

class _CadastroObraScreenState extends State<CadastroObraScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers dos campos do formulário
  final _nomeController = TextEditingController();
  final _responsavelController = TextEditingController();
  final _cepController = TextEditingController();
  final _enderecoController = TextEditingController();
  final _bairroController = TextEditingController();
  final _cidadeController = TextEditingController();
  final _ufController = TextEditingController();

  // Estado dos campos interativos
  String _status = 'Em andamento';
  bool _ativo = true;
  double _progresso = 0.0;
  bool _isLoading = false;
  bool _isBuscandoCep = false;

  // Obra passada para edição (null = novo cadastro)
  Obra? _obraParaEditar;

  final List<String> _statusOptions = [
    'Em andamento',
    'Concluída',
    'Pausada',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Verifica se foi passada uma obra para edição via arguments
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Obra && _obraParaEditar == null) {
      _obraParaEditar = args;
      _preencherCamposEdicao(args);
    }
  }

  /// Preenche os campos com os dados da obra para edição.
  void _preencherCamposEdicao(Obra obra) {
    _nomeController.text = obra.nome;
    _responsavelController.text = obra.responsavel;
    _cepController.text = obra.cep;
    _enderecoController.text = obra.endereco;
    _bairroController.text = obra.bairro;
    _cidadeController.text = obra.cidade;
    _ufController.text = obra.uf;
    setState(() {
      _status = obra.status;
      _ativo = obra.ativo;
      _progresso = obra.progresso;
    });
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _responsavelController.dispose();
    _cepController.dispose();
    _enderecoController.dispose();
    _bairroController.dispose();
    _cidadeController.dispose();
    _ufController.dispose();
    super.dispose();
  }

  /// Consulta o endereço na API ViaCEP e preenche os campos automaticamente.
  Future<void> _buscarCep() async {
    final cep = _cepController.text;
    if (cep.replaceAll(RegExp(r'\D'), '').length != 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Informe um CEP com 8 dígitos para buscar.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isBuscandoCep = true);

    try {
      // Chamada assíncrona à API REST ViaCEP
      final cepData = await ApiService.fetchCep(cep);

      // Preenche os campos de endereço com os dados retornados pela API
      setState(() {
        _enderecoController.text = cepData.logradouro;
        _bairroController.text = cepData.bairro;
        _cidadeController.text = cepData.localidade;
        _ufController.text = cepData.uf;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Endereço encontrado: ${cepData.localidade} - ${cepData.uf}'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      // Exibe erro descritivo ao usuário em caso de falha na API
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      setState(() => _isBuscandoCep = false);
    }
  }

  /// Salva ou atualiza a obra no banco de dados local (SQLite).
  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final hoje =
          DateFormat('dd/MM/yyyy').format(DateTime.now());

      // Monta o objeto Obra com os dados do formulário
      final obra = Obra(
        id: _obraParaEditar?.id,
        nome: _nomeController.text.trim(),
        responsavel: _responsavelController.text.trim(),
        cep: _cepController.text.trim(),
        endereco: _enderecoController.text.trim(),
        bairro: _bairroController.text.trim(),
        cidade: _cidadeController.text.trim(),
        uf: _ufController.text.trim().toUpperCase(),
        status: _status,
        ativo: _ativo,
        dataInicio: _obraParaEditar?.dataInicio ?? hoje,
        progresso: _progresso,
      );

      final provider = context.read<ObraProvider>();

      if (_obraParaEditar != null) {
        // Atualiza obra existente no SQLite
        await provider.updateObra(obra);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Obra atualizada com sucesso!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        // Insere nova obra no SQLite
        await provider.addObra(obra);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Obra cadastrada com sucesso!'),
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
    final isEditing = _obraParaEditar != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        title: Text(
          isEditing ? 'Editar Obra' : 'Nova Obra',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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
              // ===== Seção: Dados da Obra =====
              _buildSectionTitle('Dados da Obra', Icons.business),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Nome da obra
                      TextFormField(
                        controller: _nomeController,
                        textCapitalization: TextCapitalization.words,
                        decoration: _inputDecoration(
                            'Nome da Obra *', Icons.business_outlined),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Informe o nome da obra'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      // Responsável
                      TextFormField(
                        controller: _responsavelController,
                        textCapitalization: TextCapitalization.words,
                        decoration: _inputDecoration(
                            'Responsável *', Icons.person_outlined),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Informe o responsável'
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ===== Seção: Endereço via API REST =====
              _buildSectionTitle('Endereço', Icons.location_on_outlined),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Destaque do consumo de API
                      Container(
                        padding: const EdgeInsets.all(10),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.api, color: Colors.blue.shade700, size: 16),
                            const SizedBox(width: 6),
                            const Expanded(
                              child: Text(
                                'Digite o CEP e clique em buscar para preencher o endereço automaticamente via API ViaCEP.',
                                style: TextStyle(fontSize: 12, color: Colors.blue),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Campo CEP + botão buscar
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _cepController,
                              keyboardType: TextInputType.number,
                              maxLength: 9,
                              decoration: _inputDecoration(
                                  'CEP *', Icons.pin_drop_outlined),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Informe o CEP';
                                }
                                if (v.replaceAll(RegExp(r'\D'), '').length != 8) {
                                  return 'CEP inválido';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: ElevatedButton(
                              onPressed:
                                  _isBuscandoCep ? null : _buscarCep,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1E3A5F),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 18),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                              child: _isBuscandoCep
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2),
                                    )
                                  : const Icon(Icons.search, size: 20),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Endereço (preenchido pela API)
                      TextFormField(
                        controller: _enderecoController,
                        decoration:
                            _inputDecoration('Endereço *', Icons.map_outlined),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Informe o endereço'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      // Bairro e Cidade na mesma linha
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _bairroController,
                              decoration: _inputDecoration('Bairro *', null),
                              validator: (v) =>
                                  (v == null || v.trim().isEmpty)
                                      ? 'Informe o bairro'
                                      : null,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _cidadeController,
                              decoration: _inputDecoration('Cidade *', null),
                              validator: (v) =>
                                  (v == null || v.trim().isEmpty)
                                      ? 'Informe a cidade'
                                      : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // UF
                      TextFormField(
                        controller: _ufController,
                        maxLength: 2,
                        textCapitalization: TextCapitalization.characters,
                        decoration: _inputDecoration('UF *', Icons.flag_outlined),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Informe o estado';
                          }
                          if (v.trim().length != 2) {
                            return 'Use a sigla do estado (ex: PI)';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ===== Seção: Configurações =====
              _buildSectionTitle('Configurações', Icons.settings_outlined),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status com RadioButton
                      const Text(
                        'Status da Obra',
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E3A5F)),
                      ),
                      const SizedBox(height: 8),
                      ..._statusOptions.map((status) => RadioListTile<String>(
                            title: Text(status),
                            value: status,
                            groupValue: _status,
                            activeColor: const Color(0xFF1E3A5F),
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            onChanged: (val) =>
                                setState(() => _status = val!),
                          )),
                      const Divider(),

                      // Progresso com Slider
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Progresso da obra',
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1E3A5F)),
                          ),
                          Text(
                            '${(_progresso * 100).toInt()}%',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E3A5F)),
                          ),
                        ],
                      ),
                      Slider(
                        value: _progresso,
                        onChanged: (val) =>
                            setState(() => _progresso = val),
                        activeColor: const Color(0xFF1E3A5F),
                        inactiveColor: Colors.grey.shade300,
                        divisions: 10,
                        label: '${(_progresso * 100).toInt()}%',
                      ),
                      const Divider(),

                      // Switch: Obra ativa/inativa
                      SwitchListTile(
                        title: const Text(
                          'Obra ativa',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          _ativo
                              ? 'A obra está ativa no sistema'
                              : 'A obra está desativada',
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
                      : Icon(isEditing ? Icons.save : Icons.add_circle),
                  label: Text(
                    isEditing ? 'Salvar Alterações' : 'Cadastrar Obra',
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

  /// Retorna o título de uma seção do formulário.
  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF1E3A5F)),
          const SizedBox(width: 6),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Color(0xFF1E3A5F),
            ),
          ),
        ],
      ),
    );
  }

  /// Cria a decoração padrão para campos de texto.
  InputDecoration _inputDecoration(String label, IconData? icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: icon != null ? Icon(icon, size: 20) : null,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      filled: true,
      fillColor: Colors.grey.shade50,
      isDense: true,
      counterText: '',
    );
  }
}
