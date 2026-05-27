import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/aluno.dart';

class AlunosScreen extends StatefulWidget {
  const AlunosScreen({super.key});

  @override
  State<AlunosScreen> createState() => _AlunosScreenState();
}

class _AlunosScreenState extends State<AlunosScreen> {
  final _api = ApiService();
  List<Aluno> _alunos = [];
  bool _loading = true;
  final _buscaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _carregarAlunos();
    _buscaController.addListener(_buscar);
  }

  @override
  void dispose() {
    _buscaController.dispose();
    super.dispose();
  }

  Future<void> _carregarAlunos({String? busca}) async {
    setState(() => _loading = true);
    final alunos = await _api.listarAlunos(busca: busca);
    setState(() {
      _alunos = alunos;
      _loading = false;
    });
  }

  void _buscar() => _carregarAlunos(busca: _buscaController.text);

  void _abrirFormulario({Aluno? aluno}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _FormularioAluno(
        aluno: aluno,
        onSalvo: () {
          Navigator.pop(context);
          _carregarAlunos();
        },
      ),
    );
  }

  Future<void> _excluir(Aluno aluno) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Excluir Aluno', style: TextStyle(fontWeight: FontWeight.w800)),
        content: Text('Deseja excluir ${aluno.nome}?\nTodas as vendas dele também serão removidas.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD32F2F)),
            child: const Text('Excluir', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await _api.excluirAluno(aluno.id!);
      _carregarAlunos();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F0E8),
      appBar: AppBar(
        backgroundColor: const Color(0xFF5C6BC0),
        foregroundColor: Colors.white,
        title: const Text(
          '👥 Gerenciar Alunos',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        backgroundColor: const Color(0xFF5C6BC0),
        icon: const Icon(Icons.person_add_rounded, color: Colors.white),
        label: const Text('Novo Aluno', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _buscaController,
              decoration: InputDecoration(
                hintText: 'Buscar aluno por nome...',
                prefixIcon: const Icon(Icons.search, color: Color(0xFF9E9E9E)),
                filled: true,
                fillColor: const Color(0xFFF5F0E8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Text(
                  '${_alunos.length} aluno${_alunos.length != 1 ? 's' : ''} cadastrado${_alunos.length != 1 ? 's' : ''}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF9E9E9E),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF5C6BC0)))
                : _alunos.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('👤', style: TextStyle(fontSize: 50)),
                            SizedBox(height: 12),
                            Text(
                              'Nenhum aluno cadastrado',
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF9E9E9E),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 80),
                        itemCount: _alunos.length,
                        itemBuilder: (_, i) => _cardAluno(_alunos[i]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _cardAluno(Aluno aluno) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF5C6BC0).withOpacity(0.12),
          child: Text(
            aluno.nome.substring(0, 1),
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: Color(0xFF5C6BC0),
            ),
          ),
        ),
        title: Text(
          aluno.nome,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${aluno.segmento} • ${aluno.turma}', style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E))),
            if (aluno.observacoes != null && aluno.observacoes!.isNotEmpty)
              Text(
                '⚠️ ${aluno.observacoes}',
                style: const TextStyle(fontSize: 12, color: Color(0xFFE65100)),
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_rounded, color: Color(0xFF5C6BC0), size: 20),
              onPressed: () => _abrirFormulario(aluno: aluno),
            ),
            IconButton(
              icon: const Icon(Icons.delete_rounded, color: Color(0xFFD32F2F), size: 20),
              onPressed: () => _excluir(aluno),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormularioAluno extends StatefulWidget {
  final Aluno? aluno;
  final VoidCallback onSalvo;

  const _FormularioAluno({this.aluno, required this.onSalvo});

  @override
  State<_FormularioAluno> createState() => _FormularioAlunoState();
}

class _FormularioAlunoState extends State<_FormularioAluno> {
  final _formKey = GlobalKey<FormState>();
  final _api = ApiService();
  final _nomeController = TextEditingController();
  final _turmaController = TextEditingController();
  final _obsController = TextEditingController();
  String _segmentoSelecionado = 'Fundamental 2';
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    if (widget.aluno != null) {
      _nomeController.text = widget.aluno!.nome;
      _turmaController.text = widget.aluno!.turma;
      _segmentoSelecionado = widget.aluno!.segmento;
      _obsController.text = widget.aluno!.observacoes ?? '';
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _turmaController.dispose();
    _obsController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _salvando = true);
    final aluno = Aluno(
      id: widget.aluno?.id,
      nome: _nomeController.text.trim(),
      turma: _turmaController.text.trim(),
      segmento: _segmentoSelecionado,
      observacoes: _obsController.text.trim().isEmpty ? null : _obsController.text.trim(),
    );

    if (widget.aluno == null) {
      await _api.inserirAluno(aluno);
    } else {
      await _api.atualizarAluno(aluno);
    }

    widget.onSalvo();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0E0E0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.aluno == null ? '👤 Novo Aluno' : '✏️ Editar Aluno',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nomeController,
                textCapitalization: TextCapitalization.words,
                decoration: _inputDecoration('Nome completo', Icons.person_rounded),
                validator: (v) => (v?.trim().isEmpty ?? true) ? 'Informe o nome' : null,
              ),
              const SizedBox(height: 12),
              const Text('Segmento Escolar', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Row(
                children: [
                  _radioSegmento('Fundamental 2'),
                  const SizedBox(width: 10),
                  _radioSegmento('Ensino Médio'),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _turmaController,
                textCapitalization: TextCapitalization.characters,
                decoration: _inputDecoration('Turma (ex: 9º A, 1º EM)', Icons.class_rounded),
                validator: (v) => (v?.trim().isEmpty ?? true) ? 'Informe a turma' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _obsController,
                textCapitalization: TextCapitalization.sentences,
                decoration: _inputDecoration('Observações (alergias, restrições)', Icons.warning_amber_rounded),
                maxLines: 2,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _salvando ? null : _salvar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5C6BC0),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: _salvando
                      ? const SizedBox(
                          height: 20, width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : Text(
                          widget.aluno == null ? 'Cadastrar Aluno' : 'Salvar Alterações',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _radioSegmento(String valor) {
    bool selecionado = _segmentoSelecionado == valor;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _segmentoSelecionado = valor),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selecionado ? const Color(0xFF5C6BC0).withOpacity(0.1) : const Color(0xFFF5F0E8),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selecionado ? const Color(0xFF5C6BC0) : Colors.transparent,
              width: 2,
            ),
          ),
          child: Center(
            child: Text(
              valor,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: selecionado ? const Color(0xFF5C6BC0) : const Color(0xFF9E9E9E),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xFF9E9E9E)),
      filled: true,
      fillColor: const Color(0xFFF5F0E8),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF5C6BC0), width: 2),
      ),
    );
  }
}
