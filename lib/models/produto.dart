class Produto {
  final int? id;
  final String nome;
  final String categoria;
  final double preco;

  Produto({this.id, required this.nome, required this.categoria, required this.preco});

  factory Produto.fromJson(Map<String, Object?> json) {
    return Produto(
      id: json['id'] as int?,
      nome: (json['nome'] ?? '') as String,
      categoria: (json['categoria'] ?? '') as String,
      preco: double.tryParse(json['preco'].toString()) ?? 0,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'nome': nome,
        'categoria': categoria,
        'preco': preco,
      };
}
