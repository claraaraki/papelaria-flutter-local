/// Erro mostrado ao usuário (falha ao ler/salvar os dados ou produto inexistente)
class AppException implements Exception {
  final String mensagem;
  AppException(this.mensagem);

  @override
  String toString() => mensagem;
}
