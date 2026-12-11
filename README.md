# Arena Matemática — API REST

API REST em Spring Boot para um quiz de matemática: o jogador se cadastra, faz login, responde desafios de várias categorias e dificuldades, ganha pontos e aparece no ranking. O administrador gerencia categorias, desafios e usuários.

Projeto Integrador — **Equipe:** Emily Vitória, José Matheus e Álvaro Samuel — **Professor:** Marcos Alvarenga

## Tecnologias
Java 17+ • Spring Boot 4.1 • Maven • Spring Data JPA (Hibernate) • MySQL • Spring Security + JWT • Bean Validation • Swagger UI (springdoc-openapi)

## Como executar
1. Instale o **JDK 17+** e o **MySQL** (deixe o serviço ligado, porta 3306).
2. Configure a senha do seu MySQL (o usuário padrão é `root`, a senha padrão é `root`). Escolha **uma** opção:
   - crie o arquivo `config/application.yaml` (essa pasta é ignorada pelo Git, então a senha não vai para o GitHub):
     ```yaml
     spring:
       datasource:
         username: root
         password: SUA_SENHA
     ```
   - ou defina as variáveis de ambiente `DB_USER` e `DB_PASSWORD`.
3. Rode (o comando precisa estar **completo**, com `spring-boot:run`):
   ```bash
   ./mvnw spring-boot:run        # Windows (PowerShell): .\mvnw.cmd spring-boot:run
   ```
   No Windows também dá para usar `.\rodar.bat` ou `.\rodar.ps1`.

O banco `arena_matematica`, as tabelas, as categorias, os desafios e os usuários de teste são criados sozinhos.

- Tela web: http://localhost:8081
- Swagger UI: http://localhost:8081/swagger-ui.html

> Se você já rodou uma versão anterior do projeto, o mais simples é apagar o banco antigo antes: `DROP DATABASE arena_matematica;` (ele é recriado ao iniciar).

## Usuários de teste (criados automaticamente)
| Papel | E-mail | Senha |
|---|---|---|
| ADMIN | admin@jogo.com | admin123 |
| JOGADOR | jogador@jogo.com | jogador123 |

## Endpoints
| Verbo | Rota | Acesso | Descrição |
|---|---|---|---|
| POST | /api/auth/registrar | Público | Cadastra um jogador |
| POST | /api/auth/login | Público | Login, devolve o token JWT |
| GET | /api/usuarios/me | Logado | Perfil com estatísticas (tentativas, acertos, %) |
| PUT | /api/usuarios/me | Logado | Altera o próprio nome |
| GET | /api/usuarios | ADMIN | Lista todos os usuários |
| PATCH | /api/usuarios/{id}/papel | ADMIN | Muda o papel (JOGADOR/ADMIN) |
| GET | /api/categorias | Público | Lista categorias |
| GET | /api/categorias/{id} | Público | Busca uma categoria |
| POST | /api/categorias | ADMIN | Cria categoria |
| PUT | /api/categorias/{id} | ADMIN | Altera categoria |
| DELETE | /api/categorias/{id} | ADMIN | Exclui categoria (sem desafios) |
| GET | /api/desafios?categoriaId=&dificuldade= | Público | Lista desafios, com filtros opcionais |
| GET | /api/desafios/{id} | Público | Busca um desafio |
| POST | /api/desafios | ADMIN | Cria desafio |
| PUT | /api/desafios/{id} | ADMIN | Altera desafio |
| DELETE | /api/desafios/{id} | ADMIN | Exclui desafio (não respondido) |
| POST | /api/tentativas | Logado | Responde um desafio e soma pontos |
| GET | /api/tentativas/minhas | Logado | Histórico do usuário logado |
| GET | /api/tentativas | ADMIN | Todas as tentativas, com nome e e-mail de quem respondeu |
| GET | /api/ranking | Logado | Top 10 jogadores |

**Códigos de status usados:** 200 OK • 201 Created • 204 No Content • 400 dados inválidos • 401 não autenticado • 403 sem permissão (papel) • 404 não encontrado • 409 conflito de regra de negócio.

## Como usar o Swagger
1. Abra `POST /api/auth/login`, execute e copie o `token` da resposta.
2. Clique em **Authorize** e cole só o token.
3. Listar desafios e categorias (`GET`) **não precisa de token**: é só clicar em Try it out e Execute. Teste as demais rotas. Com o token de JOGADOR, qualquer rota de ADMIN devolve **403**; sem token, **401**.

## Regras de negócio
- Todo cadastro novo é JOGADOR (o cliente não escolhe o papel); e-mail é único.
- Só o **primeiro acerto** de cada desafio rende pontos. Pontos por dificuldade nos desafios iniciais: FÁCIL 10, MÉDIO 20, DIFÍCIL 30 (o ADMIN define os pontos ao criar).
- Todo desafio pertence a uma categoria.
- Só ADMIN cria/altera/exclui categorias e desafios, lista usuários, muda papéis e vê todas as tentativas.
- Desafio já respondido não pode ser excluído (409) nem ter alternativas/resposta correta alteradas (409).
- Categoria com desafios não pode ser excluída (409). Nome de categoria é único (409).
- O ADMIN não pode alterar o próprio papel (409). Quem teve o papel alterado precisa fazer login de novo.
- O ranking lista só jogadores.

## Conferindo os dados no banco
Tudo o que você cria no Swagger é gravado no MySQL (banco `arena_matematica`):

| Ação na API | Tabela |
|---|---|
| Registrar usuário | `usuarios` |
| Criar categoria | `categorias` |
| Criar desafio | `desafios` + `desafio_alternativas` |
| Responder desafio | `tentativas` (e atualiza `usuarios.pontos`) |

- O console da aplicação mostra o banco usado ao iniciar (`=== Banco de dados: ... ===`) e cada `insert`/`update` executado.
- No cliente do MySQL, **atualize a lista de tabelas (F5)** e confira o banco `arena_matematica`. O arquivo [`docs/consultas.sql`](docs/consultas.sql) tem consultas prontas, inclusive uma que mostra a tentativa junto com o **nome e o e-mail** do jogador (a tabela `tentativas` guarda só os ids; o `JOIN` traz os dados).
- Sem abrir o MySQL: logado como ADMIN, use `GET /api/usuarios` e `GET /api/tentativas`, ou a aba **Dados do banco** da tela web.

## Modelo de dados
```mermaid
erDiagram
    CATEGORIA ||--o{ DESAFIO : possui
    USUARIO ||--o{ TENTATIVA : faz
    DESAFIO ||--o{ TENTATIVA : recebe
    CATEGORIA { Long id string nome string descricao }
    USUARIO { Long id string nome string email string senha Papel papel int pontos }
    DESAFIO { Long id string enunciado list alternativas int respostaCorreta int pontos Dificuldade dificuldade }
    TENTATIVA { Long id int respostaEscolhida boolean acertou int pontos datetime dataHora }
```

## Casos de uso
```mermaid
flowchart LR
    V([Visitante]) --> A1(Cadastrar-se)
    V --> A2(Fazer login)
    J([Jogador]) --> A3(Listar e filtrar desafios)
    J --> A4(Responder desafio)
    J --> A5(Ver ranking)
    J --> A6(Ver histórico)
    J --> A9(Ver e editar perfil)
    A([Administrador]) --> A7(Gerenciar categorias)
    A --> A8(Gerenciar desafios)
    A --> A10(Listar usuários e alterar papéis)
    A --> A11(Ver todas as tentativas)
    A -. também faz .-> A3
    A -. também faz .-> A4
    A -. também faz .-> A9
```

## Requisitos não funcionais
Senhas com hash BCrypt • autenticação stateless com JWT (expira em 8 h) • validação de entrada com mensagens claras • erros em JSON padronizado • a API nunca devolve senha nem a resposta correta dos desafios.

## Estrutura (cada pasta tem uma função)
```
controller/   recebe a requisição e devolve a resposta
service/      regras de negócio
repository/   acesso ao banco
model/        entidades (tabelas)
dto/          dados que entram e saem da API (Dtos.java)
config/       segurança (JWT e regras de acesso) e carga inicial
exception/    erros em JSON
docs/         consultas SQL para conferir o banco
```
