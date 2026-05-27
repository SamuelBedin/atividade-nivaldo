import '../models/aluno.dart';
import '../models/marcacao.dart';
import '../models/produto.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // Banco temporário em memória
  final List<Aluno> _alunos = [
    Aluno(id: 1, nome: 'Ana Carolina Silva', turma: '1º A', segmento: 'Fundamental 2', saldo: 50.0),
    Aluno(id: 2, nome: 'Bruno Souza Lima', turma: '2º B', segmento: 'Ensino Médio', saldo: 15.0),
    Aluno(id: 3, nome: 'Carla Mendes', turma: '9º C', segmento: 'Fundamental 2', saldo: 120.0),
    Aluno(id: 4, nome: 'Diego Pereira', turma: '3º D', segmento: 'Ensino Médio', saldo: 0.0),
    Aluno(id: 5, nome: 'Elena Costa', turma: '8º A', segmento: 'Fundamental 2', saldo: 35.50),
  ];

  final List<Produto> _produtos = [
    Produto(id: 1, nome: 'Coxinha de Frango', preco: 6.50, estoque: 50, categoria: CategoriaProduto.salgado, emoji: '🥟'),
    Produto(id: 2, nome: 'Enroladinho de Presunto', preco: 6.00, estoque: 30, categoria: CategoriaProduto.salgado, emoji: '🥐'),
    Produto(id: 3, nome: 'Coca-Cola 350ml', preco: 5.50, estoque: 100, categoria: CategoriaProduto.bebida, emoji: '🥤'),
    Produto(id: 4, nome: 'Suco Natural 400ml', preco: 7.00, estoque: 20, categoria: CategoriaProduto.bebida, emoji: '🧃'),
    Produto(id: 5, nome: 'Brigadeiro Gourmet', preco: 4.50, estoque: 40, categoria: CategoriaProduto.doce, emoji: '🍫'),
    Produto(id: 6, nome: 'Pão de Queijo', preco: 4.00, estoque: 60, categoria: CategoriaProduto.salgado, emoji: '🧀'),
  ];

  final List<Marcacao> _marcacoes = [];

  // Alunos
  Future<List<Aluno>> listarAlunos({String? busca, String? turma, String? segmento}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    Iterable<Aluno> filtrados = _alunos;
    if (busca != null && busca.isNotEmpty) {
      filtrados = filtrados.where((a) => a.nome.toLowerCase().contains(busca.toLowerCase()));
    }
    if (turma != null && turma.isNotEmpty) {
      filtrados = filtrados.where((a) => a.turma == turma);
    }
    if (segmento != null && segmento.isNotEmpty) {
      filtrados = filtrados.where((a) => a.segmento == segmento);
    }
    return filtrados.toList()..sort((a, b) => a.nome.compareTo(b.nome));
  }

  Future<int> inserirAluno(Aluno aluno) async {
    final newId = _alunos.isEmpty ? 1 : _alunos.map((a) => a.id!).reduce((a, b) => a > b ? a : b) + 1;
    _alunos.add(aluno.copyWith(id: newId));
    return newId;
  }

  Future<int> atualizarAluno(Aluno aluno) async {
    final index = _alunos.indexWhere((a) => a.id == aluno.id);
    if (index != -1) {
      _alunos[index] = aluno;
      return 1;
    }
    return 0;
  }

  Future<int> excluirAluno(int id) async {
    _alunos.removeWhere((a) => a.id == id);
    _marcacoes.removeWhere((m) => m.alunoId == id);
    return 1;
  }

  // Produtos
  Future<List<Produto>> listarProdutos({CategoriaProduto? categoria}) async {
    if (categoria != null) {
      return _produtos.where((p) => p.categoria == categoria).toList();
    }
    return _produtos;
  }

  // Marcações (Vendas)
  Future<int> inserirMarcacao(Marcacao marcacao) async {
    await Future.delayed(const Duration(milliseconds: 400));
    
    // Atualiza saldo do aluno se pago com saldo
    if (marcacao.formaPagamento == 'Saldo') {
      final alunoIndex = _alunos.indexWhere((a) => a.id == marcacao.alunoId);
      if (alunoIndex != -1) {
        if (_alunos[alunoIndex].saldo < marcacao.valorTotal) {
          throw Exception('Saldo insuficiente');
        }
        _alunos[alunoIndex] = _alunos[alunoIndex].copyWith(
          saldo: _alunos[alunoIndex].saldo - marcacao.valorTotal
        );
      }
    }

    // Atualiza estoque dos produtos
    for (var item in marcacao.itens) {
      final prodIndex = _produtos.indexWhere((p) => p.id == item.produtoId);
      if (prodIndex != -1) {
        _produtos[prodIndex] = _produtos[prodIndex].copyWith(
          estoque: _produtos[prodIndex].estoque - item.quantidade
        );
      }
    }

    final newId = _marcacoes.isEmpty ? 1 : _marcacoes.map((m) => m.id!).reduce((a, b) => a > b ? a : b) + 1;
    final nova = Marcacao(
      id: newId,
      alunoId: marcacao.alunoId,
      nomeAluno: marcacao.nomeAluno,
      turmaAluno: marcacao.turmaAluno,
      itens: marcacao.itens,
      valorTotal: marcacao.valorTotal,
      formaPagamento: marcacao.formaPagamento,
      recreio: marcacao.recreio,
      dataHora: marcacao.dataHora,
    );
    _marcacoes.add(nova);
    return newId;
  }

  Future<List<Marcacao>> listarMarcacoesDoDia({DateTime? data}) async {
    final dia = data ?? DateTime.now();
    return _marcacoes.where((m) => 
      m.dataHora.year == dia.year && 
      m.dataHora.month == dia.month && 
      m.dataHora.day == dia.day
    ).toList()..sort((a, b) => b.dataHora.compareTo(a.dataHora));
  }

  Future<Map<String, dynamic>> resumoDoDia({DateTime? data}) async {
    final marcacoes = await listarMarcacoesDoDia(data: data);
    double faturamento = 0;
    int totalItens = 0;
    
    for (var m in marcacoes) {
      faturamento += m.valorTotal;
      for (var item in m.itens) {
        totalItens += item.quantidade;
      }
    }

    return {
      'vendas': marcacoes.length,
      'faturamento': faturamento,
      'itens': totalItens,
    };
  }
}
