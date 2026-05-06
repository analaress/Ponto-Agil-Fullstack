# API Test - Sistema de Registro de Ponto

Backend em Spring Boot para registrar jornadas de trabalho, atividades planejadas, atividades realizadas e relatório consolidado.

## Stack

- Java 21
- Spring Boot
- PostgreSQL
- Flyway
- Maven

## Pré-requisitos

- Java 21
- Docker e Docker Compose

## Banco de dados

A aplicação usa PostgreSQL via Docker Compose.

Crie um arquivo `.env` a partir do exemplo:

```bash
cp .env.example .env
```

Depois ajuste os valores do `.env` localmente. Esse arquivo não deve ser enviado para o GitHub.

Variáveis usadas:

```text
POSTGRES_DB
POSTGRES_USER
POSTGRES_PASSWORD
POSTGRES_PORT
DATABASE_URL
DATABASE_USERNAME
DATABASE_PASSWORD
```

O PostgreSQL do Docker fica exposto em `localhost:5433` para evitar conflito com algum PostgreSQL local já usando a porta `5432`.

As alterações de banco são controladas pelo Flyway em:

```text
src/main/resources/db/migration
```

## Como rodar

Suba o PostgreSQL:

```bash
cd api-test
cp .env.example .env
docker compose up -d
```

Rode a API:

```bash
./mvnw spring-boot:run
```

A API ficará disponível em:

```text
http://localhost:8080
```

## Rodando com o frontend e RPA

Ordem recomendada para executar o case completo:

```bash
# 1. Banco e backend
cd api-test
cp .env.example .env
docker compose up -d
./mvnw spring-boot:run
```

Em outro terminal:

```bash
# 2. Frontend Flutter
cd interface-test
flutter pub get
flutter run -d chrome --web-port 8081 --dart-define=API_BASE_URL=http://localhost:8080
```

Quando quiser inserir dados via automação:

```bash
# 3. RPA Python
cd rpa-test
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
python3 -m src.main
```

O backend libera CORS para origens locais `http://localhost:*` e `http://127.0.0.1:*`, permitindo que o Flutter Web rode em outra porta durante o desenvolvimento.

## Testes

```bash
./mvnw test
```

Os testes usam H2 em memória. A aplicação em execução usa PostgreSQL.

A suíte cobre o carregamento da aplicação e regras de jornada, incluindo:

- criação de jornada com atividades planejadas;
- bloqueio de nova jornada quando já existe uma em andamento;
- encerramento com planejadas concluídas e não planejadas;
- bloqueio de encerramento de jornada já encerrada;
- relatório sem jornadas;
- totais e aderência do relatório consolidado.

## Regras atendidas

- Um colaborador pode iniciar jornada com atividades planejadas.
- Não é permitido iniciar nova jornada se já existir uma em andamento.
- Só é possível encerrar jornada em andamento.
- No encerramento, é possível marcar atividades planejadas como concluídas.
- No encerramento, é possível registrar atividades não planejadas.
- Jornada encerrada não deve ser alterada.
- O relatório apresenta total de horas, atividades planejadas, realizadas, não planejadas e aderência.
- O sistema trata relatório sem atividades planejadas.
- Colaboradores possuem `role` para apoiar os fluxos do frontend: `COLABORADOR` e `GESTAO`.
- Eventos de auditoria são registrados automaticamente quando uma jornada é iniciada ou encerrada.

## Endpoints principais

Criar colaborador:

```bash
curl -X POST http://localhost:8080/colaboradores \
  -H "Content-Type: application/json" \
  -d '{"name":"Ana Silva","email":"ana@example.com","role":"COLABORADOR"}'
```

Roles aceitas: `COLABORADOR` e `GESTAO`.

Listar colaboradores:

```bash
curl http://localhost:8080/colaboradores
```

Iniciar jornada:

```bash
curl -X POST http://localhost:8080/jornadas/check-in \
  -H "Content-Type: application/json" \
  -d '{"collaboratorId":1,"plannedActivities":["Conferir ponto","Gerar relatorio"]}'
```

Encerrar jornada:

```bash
curl -X POST http://localhost:8080/jornadas/1/check-out \
  -H "Content-Type: application/json" \
  -d '{"completedPlannedActivityIds":[1],"unplannedActivities":["Atendimento emergencial"]}'
```

Listar jornadas:

```bash
curl http://localhost:8080/jornadas
```

Relatório consolidado:

```bash
curl http://localhost:8080/relatorios/consolidado
```

## Consultas úteis no DBeaver

```sql
select * from collaborators;
select * from work_sessions;
select * from activities;
select * from audit_events;
select * from flyway_schema_history;
```

Consulta consolidada:

```sql
select
  ws.id as jornada_id,
  c.name as colaborador,
  c.role,
  ws.status,
  ws.started_at,
  ws.ended_at,
  a.id as atividade_id,
  a.description,
  a.type,
  a.completed
from work_sessions ws
join collaborators c on c.id = ws.collaborator_id
left join activities a on a.work_session_id = ws.id
order by ws.id, a.id;
```

## Organização do código

- `domain`: entidades e enums do domínio.
- `repository`: acesso ao banco com Spring Data JPA.
- `service`: regras de negócio.
- `controller`: endpoints HTTP.
- `dto`: objetos de entrada e saída da API.
- `event`: eventos publicados pelas regras de negócio.
- `listener`: observadores que reagem aos eventos.
- `exception`: tratamento padronizado de erros.
