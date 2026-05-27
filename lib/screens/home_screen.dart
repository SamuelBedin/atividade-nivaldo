import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/marcacao.dart';
import 'alunos_screen.dart';
import 'marcacao_screen.dart';
import 'historico_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _api = ApiService();
  Map<String, dynamic> _resumo = {'vendas': 0, 'faturamento': 0.0, 'itens': 0};
  List<Marcacao> _ultimasVendas = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    setState(() => _loading = true);
    final resumo = await _api.resumoDoDia();
    final vendas = await _api.listarMarcacoesDoDia();
    setState(() {
      _resumo = resumo;
      _ultimasVendas = vendas.take(5).toList();
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hoje = DateFormat("EEEE, d 'de' MMMM", 'pt_BR').format(DateTime.now());

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFFE86A2E)))
            : RefreshIndicator(
                onRefresh: _carregarDados,
                color: const Color(0xFFE86A2E),
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildHeader(hoje),
                            const SizedBox(height: 24),
                            _buildResumoCards(),
                            const SizedBox(height: 24),
                            _buildAcoesRapidas(context),
                            const SizedBox(height: 24),
                            _buildSecaoTitulo('Vendas Recentes'),
                          ],
                        ),
                      ),
                    ),
                    _buildListaVendasRecentes(),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildHeader(String hoje) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cantina Premium',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1A1A1A)),
            ),
            Text(hoje, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
          ],
        ),
        CircleAvatar(
          backgroundColor: const Color(0xFFE86A2E).withOpacity(0.1),
          radius: 25,
          child: const Icon(Icons.storefront_rounded, color: Color(0xFFE86A2E)),
        ),
      ],
    );
  }

  Widget _buildResumoCards() {
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1A1A), Color(0xFF333333)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _infoResumo('FATURAMENTO', currency.format(_resumo['faturamento']), Icons.monetization_on_rounded),
              Container(width: 1, height: 40, color: Colors.white24),
              _infoResumo('VENDAS', '${_resumo['vendas']}', Icons.shopping_bag_rounded),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(color: Colors.white10),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.inventory_2_rounded, color: Colors.white70, size: 16),
              const SizedBox(width: 8),
              Text(
                '${_resumo['itens']} itens vendidos no total hoje',
                style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoResumo(String label, String valor, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: const Color(0xFFE86A2E)),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1)),
          ],
        ),
        const SizedBox(height: 4),
        Text(valor, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
      ],
    );
  }

  Widget _buildAcoesRapidas(BuildContext context) {
    return Row(
      children: [
        _botaoAcao(context, 'Vender', Icons.add_shopping_cart_rounded, const Color(0xFFE86A2E), () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const MarcacaoScreen()));
          _carregarDados();
        }),
        const SizedBox(width: 12),
        _botaoAcao(context, 'Alunos', Icons.people_alt_rounded, const Color(0xFF4A90E2), () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const AlunosScreen()));
          _carregarDados();
        }),
        const SizedBox(width: 12),
        _botaoAcao(context, 'Histórico', Icons.analytics_rounded, const Color(0xFF2ECC71), () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoricoScreen()));
          _carregarDados();
        }),
      ],
    );
  }

  Widget _botaoAcao(BuildContext context, String label, IconData icon, Color cor, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(color: cor.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4)),
            ],
            border: Border.all(color: cor.withOpacity(0.1), width: 1),
          ),
          child: Column(
            children: [
              Icon(icon, color: cor, size: 28),
              const SizedBox(height: 8),
              Text(label, style: TextStyle(color: cor, fontWeight: FontWeight.w800, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSecaoTitulo(String titulo) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(titulo, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF1A1A1A))),
        TextButton(onPressed: () {}, child: const Text('Ver todos', style: TextStyle(color: Color(0xFFE86A2E)))),
      ],
    );
  }

  Widget _buildListaVendasRecentes() {
    if (_ultimasVendas.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey[300]),
              const SizedBox(height: 16),
              Text('Nenhuma venda hoje', style: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => _cardVenda(_ultimasVendas[index]),
          childCount: _ultimasVendas.length,
        ),
      ),
    );
  }

  Widget _cardVenda(Marcacao venda) {
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Container(
            width: 45, height: 45,
            decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.person_rounded, color: Colors.grey),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(venda.nomeAluno, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                Text(venda.resumoItens, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(currency.format(venda.valorTotal), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Color(0xFF2ECC71))),
              Text(DateFormat('HH:mm').format(venda.dataHora), style: TextStyle(color: Colors.grey[400], fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}
