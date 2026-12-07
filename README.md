# 📚 Papelaria – App Flutter

App **Flutter** para gerenciar os produtos de uma papelaria. Sem servidor e sem banco de dados:
os produtos ficam salvos no próprio aparelho (em JSON, com `shared_preferences`) e
**continuam lá depois de fechar o app**.

Prova P2 – CMP2304 Tecnologia de Construção de Software I – Tema: **Papelaria**

Recurso principal: **produto** (`id`, `nome`, `categoria`, `preco`).

## Funcionalidades (CRUD completo)

| Ação no app                        | Método do repositório | Equivalente REST       |
|------------------------------------|-----------------------|------------------------|
| Abrir o app / puxar para atualizar | `listar()`            | `GET /produto`         |
| Buscar um produto                  | `buscar(id)`          | `GET /produto/:id`     |
| Botão **Novo produto**             | `criar(produto)`      | `POST /produto`        |
| Tocar em um produto e salvar       | `atualizar(produto)`  | `PUT /produto/:id`     |
| Ícone de lixeira (com confirmação) | `remover(id)`         | `DELETE /produto/:id`  |

- Validação dos campos (nome, categoria e preço ≥ 0)
- Erros ao ler ou salvar os dados são tratados e mostrados na tela
- Na primeira execução o app já vem com alguns produtos de exemplo

## Estrutura

```
lib/
├── main.dart                             # inicialização do app
├── core/app_exception.dart               # erros tratados
├── models/produto.dart                   # modelo (id, nome, categoria, preco)
├── repositories/produto_repository.dart  # CRUD (salva em JSON no aparelho)
└── screens/
    ├── produto_lista_screen.dart         # lista + exclusão
    └── produto_form_screen.dart          # cadastro e edição
```

## Como rodar

Requisito: [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado.

```bash
flutter create .        # gera as pastas de plataforma (android, web, windows...)
flutter pub get
flutter run -d chrome   # ou windows / emulador ou celular Android
```

Funciona em **Android, iOS, Windows, Linux, macOS e no navegador**.
