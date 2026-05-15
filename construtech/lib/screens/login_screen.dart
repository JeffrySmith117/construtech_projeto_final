import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tela de login com validação de formulário.
///
/// Funcionalidades:
/// - Validação de formato de e-mail
/// - Validação de tamanho mínimo de senha
/// - Checkbox "Lembrar-me" (SharedPreferences)
/// - Toggle de visibilidade da senha
/// - Feedback de carregamento e erro
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Chave global para controlar o formulário
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _lembrarMe = false;

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  /// Processa o login: valida o formulário, autentica e salva sessão.
  Future<void> _fazerLogin() async {
    // Valida todos os campos do formulário antes de prosseguir
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    // Simula latência de rede para o MVP
    await Future.delayed(const Duration(milliseconds: 800));

    final email = _emailController.text.trim();
    final senha = _senhaController.text;

    // Credenciais fixas para demonstração do MVP
    // Em produção: chamada à API de autenticação (ex: Firebase Auth)
    if (email == 'admin@construtech.com' && senha == '123456') {
      final prefs = await SharedPreferences.getInstance();
      // Persiste sessão apenas se "Lembrar-me" estiver marcado
      await prefs.setBool('isLoggedIn', _lembrarMe);
      await prefs.setString('userEmail', email);

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      setState(() => _isLoading = false);
      if (!mounted) return;

      // Exibe feedback de erro visível ao usuário
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('E-mail ou senha incorretos. Tente novamente.'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header com ícone e título
                const Icon(
                  Icons.construction,
                  size: 72,
                  color: Color(0xFF1E3A5F),
                ),
                const SizedBox(height: 12),
                const Text(
                  'ConstruTech',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A5F),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Faça login para continuar',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 40),

                // Card do formulário
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Acesso ao sistema',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E3A5F),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Campo de E-mail com validação de formato
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: 'E-mail',
                              hintText: 'seu@email.com',
                              prefixIcon:
                                  const Icon(Icons.email_outlined),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10)),
                              filled: true,
                              fillColor: Colors.grey.shade50,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Informe seu e-mail';
                              }
                              // Valida formato de e-mail com regex
                              if (!RegExp(
                                      r'^[\w.-]+@([\w-]+\.)+[\w]{2,4}$')
                                  .hasMatch(value.trim())) {
                                return 'Formato de e-mail inválido';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // Campo de senha com toggle de visibilidade
                          TextFormField(
                            controller: _senhaController,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _fazerLogin(),
                            decoration: InputDecoration(
                              labelText: 'Senha',
                              prefixIcon: const Icon(Icons.lock_outline),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10)),
                              filled: true,
                              fillColor: Colors.grey.shade50,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),
                                onPressed: () => setState(() =>
                                    _obscurePassword = !_obscurePassword),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Informe sua senha';
                              }
                              // Valida comprimento mínimo da senha
                              if (value.length < 6) {
                                return 'Senha deve ter no mínimo 6 caracteres';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 8),

                          // Checkbox "Lembrar-me" — componente interativo adicional
                          Row(
                            children: [
                              Checkbox(
                                value: _lembrarMe,
                                activeColor: const Color(0xFF1E3A5F),
                                onChanged: (val) =>
                                    setState(() => _lembrarMe = val ?? false),
                              ),
                              const Text('Lembrar-me neste dispositivo'),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Botão de login com loading state
                          SizedBox(
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _fazerLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1E3A5F),
                                foregroundColor: Colors.white,
                                disabledBackgroundColor:
                                    const Color(0xFF1E3A5F).withOpacity(0.6),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : const Text('Entrar',
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Caixa de credenciais de demonstração
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info_outline,
                              size: 16, color: Colors.blue),
                          SizedBox(width: 6),
                          Text(
                            'Credenciais de demonstração',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6),
                      Text('E-mail: admin@construtech.com',
                          style: TextStyle(fontSize: 13)),
                      Text('Senha: 123456',
                          style: TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
