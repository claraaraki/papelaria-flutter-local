import 'package:flutter/material.dart';
import '../models/produto.dart';
import '../repositories/produto_repository.dart';
import 'produto_form_screen.dart';

class ProdutoListaScreen extends StatefulWidget {
  const ProdutoListaScreen({super.key});

  @override
  State<ProdutoListaScreen> createState() => _ProdutoListaScreenState();
}

class _ProdutoListaScreenState extends State<ProdutoListaScreen> {
  final _repo = ProdutoRepository();
  late Future<List<Produto>> _produtos;

  @override
  void initState() {
    super.initState();
    _produtos = _repo.listar();
  }

  void _carregar() {
    setState(() {
      _produtos = _repo.listar();
    });
  }

  void _aviso(String msg, {bool erro = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: erro ? Colors.red : null),
    );
  }

  Future<void> _abrirFormulario([Produto? produto]) async {
    final salvou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ProdutoFormScreen(produto: produto)),
    );
    if (salvou == true) {
      _aviso(produto == null ? 'Produto cadastrado' : 'Produto atualizado');
      _carregar();
    }
  }

  Future<void> _confirmarExclusao(Produto p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir produto'),
        content: Text('Deseja excluir "${p.nome}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Excluir')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _repo.remover(p.id!);
      _aviso('Produto removido');
      _carregar();
    } catch (e) {
      _aviso(e.toString(), erro: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Papelaria - Produtos'),
        actions: [IconButton(onPressed: _carregar, icon: const Icon(Icons.refresh))],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Novo produto'),
      ),
      body: FutureBuilder<List<Produto>>(
        future: _produtos,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 12),
                  Text(snap.error.toString(), textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  OutlinedButton(onPressed: _carregar, child: const Text('Tentar novamente')),
                ]),
              ),
            );
          }
          final lista = snap.data ?? [];
          if (lista.isEmpty) return const Center(child: Text('Nenhum produto cadastrado'));
          return RefreshIndicator(
            onRefresh: () async => _carregar(),
            child: ListView.separated(
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: lista.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final p = lista[i];
                return ListTile(
                  leading: CircleAvatar(child: Text('${p.id}')),
                  title: Text(p.nome),
                  subtitle: Text(p.categoria),
                  onTap: () => _abrirFormulario(p),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text('R\$ ${p.preco.toStringAsFixed(2).replaceAll('.', ',')}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _confirmarExclusao(p),
                    ),
                  ]),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
