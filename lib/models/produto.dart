enum CategoriaProduto { salgado, bebida, doce, outros }

class Produto {
  final int? id;
  final String nome;
  final double preco;
  final int estoque;
  final CategoriaProduto categoria;
  final String emoji;

  Produto({
    this.id,
    required this.nome,
    required this.preco,
    this.estoque = 0,
    required this.categoria,
    required this.emoji,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'preco': preco,
      'estoque': estoque,
      'categoria': categoria.name,
      'emoji': emoji,
    };
  }

  factory Produto.fromMap(Map<String, dynamic> map) {
    return Produto(
      id: map['id'],
      nome: map['nome'],
      preco: (map['preco'] ?? 0.0).toDouble(),
      estoque: map['estoque'] ?? 0,
      categoria: CategoriaProduto.values.firstWhere((e) => e.name == map['categoria']),
      emoji: map['emoji'] ?? '📦',
    );
  }

  Produto copyWith({
    int? id,
    String? nome,
    double? preco,
    int? estoque,
    CategoriaProduto? categoria,
    String? emoji,
  }) {
    return Produto(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      preco: preco ?? this.preco,
      estoque: estoque ?? this.estoque,
      categoria: categoria ?? this.categoria,
      emoji: emoji ?? this.emoji,
    );
  }
}
