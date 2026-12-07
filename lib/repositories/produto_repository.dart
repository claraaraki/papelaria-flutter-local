import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_exception.dart';
import '../models/produto.dart';

/// CRUD de produto. Os produtos ficam salvos no aparelho, em JSON,
/// usando shared_preferences (continuam lá depois de fechar o app).
class ProdutoRepository {
  static const _chaveProdutos = 'produtos';
  static const _chaveProximoId = 'produtos_proximo_id';

  /// Produtos cadastrados na primeira vez que o app abre
  static final _iniciais = [
    Produto(id: 1, nome: 'Caderno universitário 10 matérias', categoria: 'Cadernos', preco: 24.90),
    Produto(id: 2, nome: 'Caneta esferográfica azul', categoria: 'Escrita', preco: 2.50),
    Produto(id: 3, nome: 'Lápis grafite HB', categoria: 'Escrita', preco: 1.80),
    Produto(id: 4, nome: 'Borracha branca', categoria: 'Escrita', preco: 1.50),
    Produto(id: 5, nome: 'Papel sulfite A4 (500 folhas)', categoria: 'Papéis', preco: 32.00),
    Produto(id: 6, nome: 'Tesoura sem ponta', categoria: 'Acessórios', preco: 7.90),
  ];

  Future<T> _executar<T>(Future<T> Function(SharedPreferences prefs) acao) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await acao(prefs);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException('Erro ao acessar os dados salvos: $e');
    }
  }

  Future<List<Produto>> _ler(SharedPreferences prefs) async {
    final texto = prefs.getString(_chaveProdutos);
    if (texto == null) {
      // primeira execução: grava os produtos de exemplo
      await _gravar(prefs, _iniciais);
      await prefs.setInt(_chaveProximoId, _iniciais.length + 1);
      return List.of(_iniciais);
    }
    final lista = jsonDecode(texto) as List;
    return lista.map((e) => Produto.fromJson(Map<String, Object?>.from(e as Map))).toList();
  }

  Future<void> _gravar(SharedPreferences prefs, List<Produto> lista) async {
    final ok = await prefs.setString(
        _chaveProdutos, jsonEncode(lista.map((p) => p.toJson()).toList()));
    if (!ok) throw AppException('Não foi possível salvar os dados');
  }

  // Listar todos (equivalente a GET /produto)
  Future<List<Produto>> listar() => _executar((prefs) => _ler(prefs));

  // Buscar por id (equivalente a GET /produto/:id)
  Future<Produto> buscar(int id) => _executar((prefs) async {
        final lista = await _ler(prefs);
        return lista.firstWhere((p) => p.id == id,
            orElse: () => throw AppException('Produto não encontrado'));
      });

  // Cadastrar (equivalente a POST /produto) - retorna o id gerado
  Future<int> criar(Produto p) => _executar((prefs) async {
        final lista = await _ler(prefs);
        final id = prefs.getInt(_chaveProximoId) ?? lista.length + 1;
        lista.add(Produto(id: id, nome: p.nome, categoria: p.categoria, preco: p.preco));
        await _gravar(prefs, lista);
        await prefs.setInt(_chaveProximoId, id + 1);
        return id;
      });

  // Atualizar (equivalente a PUT /produto/:id)
  Future<void> atualizar(Produto p) => _executar((prefs) async {
        final lista = await _ler(prefs);
        final i = lista.indexWhere((x) => x.id == p.id);
        if (i == -1) throw AppException('Produto não encontrado');
        lista[i] = p;
        await _gravar(prefs, lista);
      });

  // Remover (equivalente a DELETE /produto/:id)
  Future<void> remover(int id) => _executar((prefs) async {
        final lista = await _ler(prefs);
        final antes = lista.length;
        lista.removeWhere((p) => p.id == id);
        if (lista.length == antes) throw AppException('Produto não encontrado');
        await _gravar(prefs, lista);
      });
}
