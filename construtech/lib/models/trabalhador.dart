/// Modelo de dados para um Trabalhador vinculado a uma Obra.
class Trabalhador {
  final int? id;
  final int obraId;
  final String nome;
  final String email;
  final String funcao;
  final double salario;
  final bool ativo;
  final String dataAdmissao;

  Trabalhador({
    this.id,
    required this.obraId,
    required this.nome,
    required this.email,
    required this.funcao,
    required this.salario,
    required this.ativo,
    required this.dataAdmissao,
  });

  /// Converte o objeto Trabalhador para Map compatível com SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'obra_id': obraId,
      'nome': nome,
      'email': email,
      'funcao': funcao,
      'salario': salario,
      'ativo': ativo ? 1 : 0,
      'data_admissao': dataAdmissao,
    };
  }

  /// Constrói um objeto Trabalhador a partir de um Map lido do SQLite.
  factory Trabalhador.fromMap(Map<String, dynamic> map) {
    return Trabalhador(
      id: map['id'] as int?,
      obraId: map['obra_id'] as int? ?? 0,
      nome: map['nome'] as String? ?? '',
      email: map['email'] as String? ?? '',
      funcao: map['funcao'] as String? ?? '',
      salario: (map['salario'] as num?)?.toDouble() ?? 0.0,
      ativo: (map['ativo'] as int? ?? 1) == 1,
      dataAdmissao: map['data_admissao'] as String? ?? '',
    );
  }

  /// Cria uma cópia com campos opcionalmente substituídos.
  Trabalhador copyWith({
    int? id,
    int? obraId,
    String? nome,
    String? email,
    String? funcao,
    double? salario,
    bool? ativo,
    String? dataAdmissao,
  }) {
    return Trabalhador(
      id: id ?? this.id,
      obraId: obraId ?? this.obraId,
      nome: nome ?? this.nome,
      email: email ?? this.email,
      funcao: funcao ?? this.funcao,
      salario: salario ?? this.salario,
      ativo: ativo ?? this.ativo,
      dataAdmissao: dataAdmissao ?? this.dataAdmissao,
    );
  }

  @override
  String toString() => 'Trabalhador{id: $id, nome: $nome, funcao: $funcao}';
}
