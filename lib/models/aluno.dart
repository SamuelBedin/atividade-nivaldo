class Aluno {
  final int? id;
  final String nome;
  final String turma;
  final String segmento; // 'Ensino Médio' or 'Fundamental 2'
  final String? observacoes;
  final double saldo; // Saldo para compras pré-pagas
  final String? fotoUrl;
  final DateTime criadoEm;

  Aluno({
    this.id,
    required this.nome,
    required this.turma,
    required this.segmento,
    this.observacoes,
    this.saldo = 0.0,
    this.fotoUrl,
    DateTime? criadoEm,
  }) : criadoEm = criadoEm ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'turma': turma,
      'segmento': segmento,
      'observacoes': observacoes,
      'saldo': saldo,
      'fotoUrl': fotoUrl,
      'criadoEm': criadoEm.toIso8601String(),
    };
  }

  factory Aluno.fromMap(Map<String, dynamic> map) {
    return Aluno(
      id: map['id'] is int ? map['id'] : int.tryParse(map['id']?.toString() ?? ''),
      nome: map['nome'],
      turma: map['turma'],
      segmento: map['segmento'] ?? 'Fundamental 2',
      observacoes: map['observacoes'],
      saldo: (map['saldo'] ?? 0.0).toDouble(),
      fotoUrl: map['fotoUrl'],
      criadoEm: DateTime.parse(map['criadoEm']),
    );
  }

  Aluno copyWith({
    int? id,
    String? nome,
    String? turma,
    String? segmento,
    String? observacoes,
    double? saldo,
    String? fotoUrl,
  }) {
    return Aluno(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      turma: turma ?? this.turma,
      segmento: segmento ?? this.segmento,
      observacoes: observacoes ?? this.observacoes,
      saldo: saldo ?? this.saldo,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      criadoEm: criadoEm,
    );
  }
}
