# RPA Test

RPA simples e independente para acessar o Portal Ponto Agil, coletar informacoes, transformar os dados para o dominio da aplicacao e enviar para uma API Spring Boot.

## Objetivo

Fluxo executado pelo script:

1. Acessa `https://portal.pontoagil.com.br`
2. Coleta informacoes dinamicamente via scraping
3. Trata os dados coletados
4. Envia os registros para a API
5. Permite que os dados aparecam no sistema depois de persistidos pelo backend

## Estrutura

```text
rpa-test/
├── README.md
├── requirements.txt
├── .env.example
├── .gitignore
└── src/
    ├── main.py
    ├── config.py
    ├── scraper.py
    ├── transformer.py
    └── api_client.py
```

## Requisitos

- Python 3.10+
- API Spring Boot em execucao
- Um colaborador cadastrado na API com o ID configurado em `API_COLLABORATOR_ID`
- Endpoints usados no backend:

```http
GET /jornadas?collaboratorId={id}
POST /jornadas/check-in
POST /jornadas/{id}/check-out
```

Payload enviado no check-in quando nao existe jornada em andamento:

```json
{
  "collaboratorId": 1,
  "plannedActivities": [
    "RPA Portal Ponto Agil - informacao dominio: Ponto online e offline com reconhecimento facial..."
  ]
}
```

Payload enviado no check-out quando ja existe jornada em andamento:

```json
{
  "completedPlannedActivityIds": [1, 2],
  "unplannedActivities": [
    "RPA Portal Ponto Agil - informacao dominio: Relatorios de absenteismo..."
  ]
}
```

## Instalacao

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
```

Edite o arquivo `.env` conforme o ambiente local.

## Execucao

```bash
python3 -m src.main
```

Use `python3`, pois alguns ambientes Linux ainda mantem `python` apontando para Python 2.

Durante a execucao, o RPA escreve logs no terminal com:

- URL coletada no portal
- status HTTP e volume de HTML recebido
- quantidade de registros extraidos
- decisao tomada: check-in ou check-out
- quantidade de atividades planejadas, concluidas e nao planejadas enviadas para a API

Exemplo:

```text
2026-04-29 16:00:00 INFO [src.scraper] Coletando HTML do portal: https://portal.pontoagil.com.br
2026-04-29 16:00:01 INFO [src.scraper] Extracao concluida: 5 registros dinamicos
2026-04-29 16:00:01 INFO [src.main] Nenhuma jornada aberta encontrada. Enviando check-in com 5 atividades planejadas
```

## Variaveis de ambiente

| Variavel | Exemplo | Descricao |
| --- | --- | --- |
| `API_BASE_URL` | `http://localhost:8080` | URL base da API Spring Boot |
| `API_COLLABORATOR_ID` | `1` | ID do colaborador usado na integracao |
| `TARGET_URL` | `https://portal.pontoagil.com.br` | URL acessada pelo scraper |
| `REQUEST_TIMEOUT_SECONDS` | `20` | Timeout das requisicoes HTTP |
| `USER_AGENT` | `rpa-test/1.0` | User-Agent usado no scraping |

## Observacoes tecnicas

O projeto comeca com `requests` + `BeautifulSoup`, que e a abordagem mais simples para scraping de HTML entregue pelo servidor.

O documento do teste cita `www.portal.pontoagil.com.br`, mas esse host pode retornar erro de DNS (`NXDOMAIN`). Por isso o `.env.example` usa a URL canonica que responde publicamente: `https://portal.pontoagil.com.br`.

Se o portal depender muito de JavaScript ou exigir interacoes no navegador, o proximo passo natural e trocar `src/scraper.py` para Playwright mantendo o restante do fluxo igual.

Para os dados aparecerem no frontend, o backend precisa persistir esse payload em uma entidade relacionada ao dominio, como registro de integracao RPA, atividade coletada ou jornada.
