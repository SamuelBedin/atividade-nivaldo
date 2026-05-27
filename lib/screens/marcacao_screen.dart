import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/aluno.dart';
import '../models/marcacao.dart';
import '../models/produto.dart';

class MarcacaoScreen extends StatefulWidget {
  const MarcacaoScreen({super.key});

  @override
  State<MarcacaoScreen> createState() => _MarcacaoScreenState();
}

class _MarcacaoScreenState extends State<MarcacaoScreen> {
  final _api = ApiService();
  final _buscaController = TextEditingController();
  
  Aluno? _alunoSelecionado;
  List<Aluno> _alunos = [];
  List<Produto> _produtos = [];
  Map<int, int> _carrinho = {}; // produtoId -> quantidade
  
  int _recreioSelecionado = 1;
  String _formaPagamento = 'Dinheiro';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    setState(() => _loading = true);
    final alunos = await _api.listarAlunos();
    final produtos = await _api.listarProdutos();
    setState(() {
      _alunos = alunos;
      _produtos = produtos;
      _loading = false;
    });
  }

  double get _totalVenda {
    double total = 0;
    _carrinho.forEach((id, qtd) {
      final prod = _produtos.firstWhere((p) => p.id == id);
      total += prod.preco * qtd;
    });
    return total;
  }

  Future<void> _finalizarVenda() async {
    if (_alunoSelecionado == null) {
      _mostrarSnackbar('Selecione um aluno', erro: true);
      return;
    }
    if (_carrinho.isEmpty) {
      _mostrarSnackbar('Adicione itens ao carrinho', erro: true);
      return;
    }

    try {
      final itens = _carrinho.entries.map((e) {
        final p = _produtos.firstWhere((prod) => prod.id == e.key);
        return ItemVenda(
          produtoId: p.id!,
          nomeProduto: p.nome,
          quantidade: e.value,
          precoUnitario: p.preco,
        );
      }).toList();

      final venda = Marcacao(
        alunoId: _alunoSelecionado!.id!,
        nomeAluno: _alunoSelecionado!.nome,
        turmaAluno: _alunoSelecionado!.turma,
        itens: itens,
        valorTotal: _totalVenda,
        formaPagamento: _formaPagamento,
        recreio: _recreioSelecionado,
      );

      await _api.inserirMarcacao(venda);
      _mostrarSnackbar('Venda realizada com sucesso!');
      Navigator.pop(context);
    } catch (e) {
      _mostrarSnackbar(e.toString().replaceAll('Exception: ', ''), erro: true);
    }
  }

  void _mostrarSnackbar(String msg, {bool erro = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: erro ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Nova Venda', style: TextStyle(fontWeight: FontWeight.w900)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildPasso('1', 'Identificar Aluno'),
                _buildSeletorAluno(),
                _buildPasso('2', 'Selecionar Itens'),
                Expanded(child: _buildGradeProdutos()),
                _buildPainelCheckout(currency),
              ],
            ),
    );
  }

  Widget _buildPasso(String n, String texto) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          CircleAvatar(radius: 10, backgroundColor: const Color(0xFFE86A2E), child: Text(n, style: const TextStyle(fontSize: 10, color: Colors.white))),
          const SizedBox(width: 8),
          Text(texto, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildSeletorAluno() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Aluno>(
          isExpanded: true,
          hint: const Text('Selecione o Aluno'),
          value: _alunoSelecionado,
          items: _alunos.map((a) => DropdownMenuItem(
            value: a,
            child: Row(
              children: [
                const Icon(Icons.person_outline, size: 20, color: Colors.grey),
                const SizedBox(width: 12),
                Text(a.nome, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const Spacer(),
                Text('Saldo: R\$ ${a.saldo.toStringAsFixed(2)}', style: const TextStyle(fontSize: 11, color: Color(0xFF2ECC71), fontWeight: FontWeight.w700)),
              ],
            ),
          )).toList(),
          onChanged: (val) => setState(() => _alunoSelecionado = val),
        ),
      ),
    );
  }

  Widget _buildGradeProdutos() {
    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.85
      ),
      itemCount: _produtos.length,
      itemBuilder: (context, index) {
        final p = _produtos[index];
        final qtd = _carrinho[p.id] ?? 0;
        return _cardProduto(p, qtd);
      },
    );
  }

  Widget _cardProduto(Produto p, int qtd) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: qtd > 0 ? const Color(0xFFE86A2E) : Colors.transparent, width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(p.emoji, style: const TextStyle(fontSize: 32)),
          const SizedBox(height: 8),
          Text(p.nome, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          Text('R\$ ${p.preco.toStringAsFixed(2)}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _botaoQtd(Icons.remove, () => _alterarQtd(p.id!, -1)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('$qtd', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              ),
              _botaoQtd(Icons.add, () => _alterarQtd(p.id!, 1)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _botaoQtd(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, size: 18, color: Colors.black),
      ),
    );
  }

  void _alterarQtd(int id, int diff) {
    setState(() {
      final novaQtd = (_carrinho[id] ?? 0) + diff;
      if (novaQtd <= 0) {
        _carrinho.remove(id);
      } else {
        _carrinho[id] = novaQtd;
      }
    });
  }

  Widget _buildPainelCheckout(NumberFormat currency) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total da Venda', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              Text(currency.format(_totalVenda), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: Color(0xFF2ECC71))),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _chipPagamento('Dinheiro'),
              _chipPagamento('Saldo'),
              _chipPagamento('PIX'),
              _chipPagamento('Cartão'),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: _finalizarVenda,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1A1A1A),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: const Text('FINALIZAR VENDA', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chipPagamento(String forma) {
    final sel = _formaPagamento == forma;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: InkWell(
          onTap: () => setState(() => _formaPagamento = forma),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: sel ? const Color(0xFFE86A2E).withOpacity(0.1) : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: sel ? const Color(0xFFE86A2E) : Colors.grey[300]!),
            ),
            child: Center(
              child: Text(forma, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: sel ? const Color(0xFFE86A2E) : Colors.grey)),
            ),
          ),
        ),
      ),
    );
  }
}
