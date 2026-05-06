# Ponto Agil

Projeto integrado para registro de ponto, composto por:

- `api-test`: backend Spring Boot com PostgreSQL, Flyway e testes.
- `interface-test`: frontend Flutter Web consumindo a API.
- `rpa-test`: automacao Python que coleta dados do Portal Ponto Agil e envia para a API.

## Variaveis de ambiente

Arquivos `.env` reais nao devem ser enviados para o Git. Use sempre os exemplos:

```bash
cp api-test/.env.example api-test/.env
cp rpa-test/.env.example rpa-test/.env
```

Depois ajuste os valores localmente.

## Como rodar

Backend e banco:

```bash
cd api-test
cp .env.example .env
docker compose up -d
./mvnw spring-boot:run
```

Frontend:

```bash
cd interface-test
flutter pub get
flutter run -d chrome --web-port 8081 --dart-define=API_BASE_URL=http://localhost:8080
```

RPA:

```bash
cd rpa-test
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
python3 -m src.main
```

## Testes

Backend:

```bash
cd api-test
./mvnw test
```

## Observacoes para publicar

- Mantenha apenas `.env.example` no repositorio.
- Antes de criar o commit unico na raiz, remova os repositorios Git internos (`api-test/.git`, `interface-test/.git`, `rpa-test/.git`) para que as pastas sejam versionadas como codigo normal, nao como submodulos.
- A pasta `.git` da raiz precisa ser um repositorio Git valido. Se ela estiver vazia ou corrompida, recrie com `git init` antes de adicionar os arquivos.
