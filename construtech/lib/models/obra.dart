/// Modelo de dados para uma Obra de construção civil.
/// Representa uma obra cadastrada no sistema ConstruTech.
class Obra {
  final int? id;
  final String nome;
  final String responsavel;
  final String cep;
  final String endereco;
  final String bairro;
  final String cidade;
  final String uf;
  final String status; // 'Em andamento' | 'Concluída' | 'Pausada'
  final bool ativo;
  final String dataInicio;
  final double progresso; // 0.0 a 1.0

  Obra({
    this.id,
    required this.nome,
    required this.responsavel,
    required this.cep,
    required this.endereco,
    required this.bairro,
    required this.cidade,
    required this.uf,
    required this.status,
    required this.ativo,
    required this.dataInicio,
    this.progresso = 0.0,
  });

  /// Converte o objeto Obra para Map compatível com SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'responsavel': responsavel,
      'cep': cep,
      'endereco': endereco,
      'bairro': bairro,
      'cidade': cidade,
      'uf': uf,
      'status': status,
      'ativo': ativo ? 1 : 0,
      'data_inicio': dataInicio,
      'progresso': progresso,
    };
  }

  /// Constrói um objeto Obra a partir de um Map lido do SQLite.
  factory Obra.fromMap(Map<String, dynamic> map) {
    return Obra(
      id: map['id'] as int?,
      nome: map['nome'] as String? ?? '',
      responsavel: map['responsavel'] as String? ?? '',
      cep: map['cep'] as String? ?? '',
      endereco: map['endereco'] as String? ?? '',
      bairro: map['bairro'] as String? ?? '',
      cidade: map['cidade'] as String? ?? '',
      uf: map['uf'] as String? ?? '',
      status: map['status'] as String? ?? 'Em andamento',
      ativo: (map['ativo'] as int? ?? 1) == 1,
      dataInicio: map['data_inicio'] as String? ?? '',
      progresso: (map['progresso'] as num?)?.toDouble() ?? 0.0,
    );
  }

  /// Cria uma cópia do objeto com campos opcionalmente substituídos.
  Obra copyWith({
    int? id,
    String? nome,
    String? responsavel,
    String? cep,
    String? endereco,
    String? bairro,
    String? cidade,
    String? uf,
    String? status,
    bool? ativo,
    String? dataInicio,
    double? progresso,
  }) {
    return Obra(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      responsavel: responsavel ?? this.responsavel,
      cep: cep ?? this.cep,
      endereco: endereco ?? this.endereco,
      bairro: bairro ?? this.bairro,
      cidade: cidade ?? this.cidade,
      uf: uf ?? this.uf,
      status: status ?? this.status,
      ativo: ativo ?? this.ativo,
      dataInicio: dataInicio ?? this.dataInicio,
      progresso: progresso ?? this.progresso,
    );
  }

  @override
  String toString() => 'Obra{id: $id, nome: $nome, status: $status}';
}
