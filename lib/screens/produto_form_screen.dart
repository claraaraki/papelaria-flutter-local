import 'package:flutter/material.dart';
import '../models/produto.dart';
import '../repositories/produto_repository.dart';

/// Usado tanto para cadastrar (POST) quanto para editar (PUT)
class ProdutoFormScreen extends StatefulWidget {
  final Produto? produto;
  const ProdutoFormScreen({super.key, this.produto});

  @override
  State<ProdutoFormScreen> createState() => _ProdutoFormScreenState();
}

class _ProdutoFormScreenState extends State<ProdutoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repo = ProdutoRepository();
  late final TextEditingController _nome;
  late final TextEditingController _categoria;
  late final TextEditingController _preco;
  bool _salvando = false;

  bool get _editando => widget.produto != null;

  @override
  void initState() {
    super.initState();
    _nome = TextEditingController(text: widget.produto?.nome ?? '');
    _categoria = TextEditingController(text: widget.produto?.categoria ?? '');
    _preco = TextEditingController(
        text: widget.produto != null ? widget.produto!.preco.toStringAsFixed(2) : '');
  }

  @override
  void dispose() {
    _nome.dispose();
    _categoria.dispose();
    _preco.dispose();
    super.dispose();
  }

  double? _lerPreco() => double.tryParse(_preco.text.trim().replaceAll(',', '.'));

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _salvando = true);
    final produto = Produto(
      id: widget.produto?.id,
      nome: _nome.text.trim(),
      categoria: _categoria.text.trim(),
      preco: _lerPreco()!,
    );
    try {
      if (_editando) {
        await _repo.atualizar(produto);
      } else {
        await _repo.criar(produto);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _salvando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar produto #${widget.produto!.id}' : 'Novo produto')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nome,
              decoration: const InputDecoration(labelText: 'Nome', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe o nome' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _categoria,
              decoration: const InputDecoration(
                  labelText: 'Categoria', hintText: 'Ex.: Escrita, Cadernos, Papéis', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe a categoria' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _preco,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                  labelText: 'Preço', prefixText: 'R\$ ', border: OutlineInputBorder()),
              validator: (_) {
                final p = _lerPreco();
                if (p == null) return 'Informe um preço válido';
                if (p < 0) return 'O preço não pode ser negativo';
                return null;
              },
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _salvando ? null : _salvar,
              icon: _salvando
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.save),
              label: Text(_editando ? 'Salvar alterações' : 'Cadastrar'),
            ),
          ],
        ),
      ),
    );
  }
}
