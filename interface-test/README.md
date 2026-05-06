# Interface Test - Flutter

Frontend Flutter separado para consumir o backend Spring Boot em `../api-test`.

## Fluxo esperado

1. Subir o backend em `http://localhost:8080`.
2. Instalar o Flutter SDK.
3. Rodar o frontend:

```bash
cd interface-test
flutter pub get
flutter run -d chrome --web-port 8081 --dart-define=API_BASE_URL=http://localhost:8080
```

Se quiser regenerar os arquivos nativos/plataformas do Flutter:

```bash
flutter create --platforms=web .
```

O app usa por padrao `http://localhost:8080` e tambem aceita `API_BASE_URL` via `--dart-define`.

## Observacao para Flutter Web

Como o Chrome chama a API a partir de outra porta, o backend possui uma configuracao de CORS para `http://localhost:*` e `http://127.0.0.1:*`.

Com o comando acima, o frontend fica em:

```text
http://localhost:8081
```

## Telas

- Jornada: seleciona colaborador, inicia jornada com atividades planejadas e encerra marcando concluídas e adicionando não planejadas.
- Histórico: lista jornadas e atividades.
- Colaboradores: lista e cadastra colaboradores com perfil `COLABORADOR` ou `GESTAO`.
- Relatório: mostra o consolidado de horas, atividades e aderência.

## Estrutura

O `lib/` esta separado por funcionalidades e camadas:

```text
lib/
├── app/                         # App, tema e navegacao
├── core/                        # Configuracao e cliente HTTP
├── shared/                      # Widgets e utilitarios reutilizaveis
└── features/
    ├── collaborators/
    │   ├── data/models/
    │   ├── data/repositories/
    │   └── ui/screens/
    ├── journeys/
    │   ├── data/models/
    │   ├── data/repositories/
    │   └── ui/
    │       ├── screens/
    │       └── widgets/
    └── reports/
        ├── data/models/
        ├── data/repositories/
        └── ui/screens/
```

Essa organizacao deixa cada fluxo com seus modelos, acesso a dados e telas no mesmo modulo.
