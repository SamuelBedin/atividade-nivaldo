class Marcacao {
  final int? id;
  final int alunoId;
  final String nomeAluno;
  final String turmaAluno;
  final List<ItemVenda> itens;
  final double valorTotal;
  final String formaPagamento; // 'Saldo', 'Dinheiro', 'Cartão', 'PIX'
  final int recreio; // 1, 2 or 3
  final DateTime dataHora;

  Marcacao({
    this.id,
    required this.alunoId,
    required this.nomeAluno,
    required this.turmaAluno,
    required this.itens,
    required this.valorTotal,
    required this.formaPagamento,
    required this.recreio,
    DateTime? dataHora,
  }) : dataHora = dataHora ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'alunoId': alunoId,
      'nomeAluno': nomeAluno,
      'turmaAluno': turmaAluno,
      'itens': itens.map((i) => i.toMap()).toList(),
      'valorTotal': valorTotal,
      'formaPagamento': formaPagamento,
      'recreio': recreio,
      'dataHora': dataHora.toIso8601String(),
    };
  }

  factory Marcacao.fromMap(Map<String, dynamic> map) {
    return Marcacao(
      id: map['id'],
      alunoId: map['alunoId'],
      nomeAluno: map['nomeAluno'],
      turmaAluno: map['turmaAluno'],
      itens: (map['itens'] as List).map((i) => ItemVenda.fromMap(i)).toList(),
      valorTotal: (map['valorTotal'] ?? 0.0).toDouble(),
      formaPagamento: map['formaPagamento'] ?? 'Dinheiro',
      recreio: map['recreio'] ?? 1,
      dataHora: DateTime.parse(map['dataHora']),
    );
  }

  String get resumoItens => itens.map((i) => '${i.quantidade}x ${i.nomeProduto}').join(', ');
}

class ItemVenda {
  final int produtoId;
  final String nomeProduto;
  final int quantidade;
  final double precoUnitario;

  ItemVenda({
    required this.produtoId,
    required this.nomeProduto,
    required this.quantidade,
    required this.precoUnitario,
  });

  Map<String, dynamic> toMap() {
    return {
      'produtoId': produtoId,
      'nomeProduto': nomeProduto,
      'quantidade': quantidade,
      'precoUnitario': precoUnitario,
    };
  }

  factory ItemVenda.fromMap(Map<String, dynamic> map) {
    return ItemVenda(
      produtoId: map['produtoId'],
      nomeProduto: map['nomeProduto'],
      quantidade: map['quantidade'],
      precoUnitario: (map['precoUnitario'] ?? 0.0).toDouble(),
    );
  }
}
