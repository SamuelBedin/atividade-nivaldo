import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/marcacao.dart';

class HistoricoScreen extends StatefulWidget {
  const HistoricoScreen({super.key});

  @override
  State<HistoricoScreen> createState() => _HistoricoScreenState();
}

class _HistoricoScreenState extends State<HistoricoScreen> {
  final _api = ApiService();
  List<Marcacao> _vendas = [];
  bool _loading = true;
  DateTime _dataSelecionada = DateTime.now();

  @override
  void initState() {
    super.initState();
    _carregarVendas();
  }

  Future<void> _carregarVendas() async {
    setState(() => _loading = true);
    final vendas = await _api.listarMarcacoesDoDia(data: _dataSelecionada);
    setState(() {
      _vendas = vendas;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Histórico de Vendas', style: TextStyle(fontWeight: FontWeight.w900)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_rounded),
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _dataSelecionada,
                firstDate: DateTime(2023),
                lastDate: DateTime.now(),
              );
              if (picked != null) {
                setState(() => _dataSelecionada = picked);
                _carregarVendas();
              }
            },
          )
        ],
      ),
      body: Column(
        children: [
          _buildFiltroData(),
          Expanded(
            child: _loading 
              ? const Center(child: CircularProgressIndicator())
              : _vendas.isEmpty 
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: _vendas.length,
                    itemBuilder: (context, index) => _cardVenda(_vendas[index], currency),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltroData() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.history_rounded, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Text(
            DateFormat("EEEE, d 'de' MMMM", 'pt_BR').format(_dataSelecionada),
            style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_rounded, size: 80, color: Colors.grey[200]),
          const SizedBox(height: 16),
          Text('Nenhuma venda registrada', style: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _cardVenda(Marcacao venda, NumberFormat currency) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        shape: const RoundedRectangleBorder(side: BorderSide.none),
        leading: CircleAvatar(
          backgroundColor: _getCorPagamento(venda.formaPagamento).withOpacity(0.1),
          child: Icon(_getIconPagamento(venda.formaPagamento), size: 20, color: _getCorPagamento(venda.formaPagamento)),
        ),
        title: Text(venda.nomeAluno, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
        subtitle: Text(DateFormat('HH:mm').format(venda.dataHora), style: TextStyle(color: Colors.grey[400], fontSize: 12)),
        trailing: Text(currency.format(venda.valorTotal), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Color(0xFF1A1A1A))),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(),
                const SizedBox(height: 8),
                const Text('ITENS DA VENDA', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.grey, letterSpacing: 1)),
                const SizedBox(height: 8),
                ...venda.itens.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${item.quantidade}x ${item.nomeProduto}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      Text(currency.format(item.precoUnitario * item.quantidade), style: const TextStyle(fontSize: 13, color: Colors.grey)),
                    ],
                  ),
                )),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _tagInfo('RECREIO ${venda.recreio}'),
                    _tagInfo(venda.formaPagamento.toUpperCase(), cor: _getCorPagamento(venda.formaPagamento)),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _tagInfo(String texto, {Color cor = Colors.grey}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: cor.withOpacity(0.05), borderRadius: BorderRadius.circular(8), border: Border.all(color: cor.withOpacity(0.2))),
      child: Text(texto, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: cor)),
    );
  }

  Color _getCorPagamento(String forma) {
    switch (forma) {
      case 'Saldo': return Colors.green;
      case 'Dinheiro': return Colors.amber[700]!;
      case 'PIX': return Colors.teal;
      case 'Cartão': return Colors.blue;
      default: return Colors.grey;
    }
  }

  IconData _getIconPagamento(String forma) {
    switch (forma) {
      case 'Saldo': return Icons.account_balance_wallet_rounded;
      case 'Dinheiro': return Icons.payments_rounded;
      case 'PIX': return Icons.qr_code_rounded;
      case 'Cartão': return Icons.credit_card_rounded;
      default: return Icons.help_outline_rounded;
    }
  }
}
