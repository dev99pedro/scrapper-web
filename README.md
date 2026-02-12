# C2S Web Scraping Manager

Sistema simples para gerenciamento de tarefas de scraping, com tres APIs
internas (autenticacao, notificacoes e processamento). O app principal consome
essas APIs via HTTP usando Faraday.

## Stack
- Ruby on Rails
- PostgreSQL
- JWT
- Nokogiri
- Faraday

## Arquitetura
- `c2s/` (app principal)
- `auth_service/` (microservico de autenticacao JWT)
- `notifications_service/` (microservico de notificacoes)
- `scraper_service/` (microservico de scraping)

## Setup rapido (sem Docker)
Em cada servico, rode `bundle install` e `bin/rails db:create db:migrate`.

Sugestao de portas:
- Principal: 3000
- Auth: 3001
- Notifications: 3002
- Scraper: 3003

Exemplo de execucao (em terminais separados):
- `bin/rails server -p 3000`
- `cd auth_service; bin/rails server -p 3001`
- `cd notifications_service; bin/rails server -p 3002`
- `cd scraper_service; bin/rails server -p 3003`

## Variaveis de ambiente (app principal)
Opcionalmente:
- `AUTH_BASE_URL` (default: `http://localhost:3001/api/v1`)
- `NOTIFICATIONS_BASE_URL` (default: `http://localhost:3002/api/v1`)
- `SCRAPER_BASE_URL` (default: `http://localhost:3003/api/v1`)
- `JWT_SECRET` (defina o mesmo valor no `auth_service`)

## Fluxo
1. Registrar/entrar
2. Criar tarefa com URL da Webmotors
3. Job async coleta marca, modelo e preco
4. Notificacoes sao armazenadas no banco do `notifications_service`

## Limitacao encontrada: bloqueio anti-scraping
Durante os testes, foi identificado que o site alvo pode aplicar mecanismos
anti-bot (ex.: bloqueio de requests automatizadas, CAPTCHA ou respostas
inconsistentes para trafego nao-humano). Esse cenario foi tratado como parte do
desafio.

### Decisao adotada neste projeto
- O sistema **nao tenta contornar protecoes do site** de forma indevida.
- Quando ha bloqueio, a tarefa e marcada como falha/sem dados e o evento fica
	registrado para observabilidade.
- A arquitetura permanece desacoplada: o `scraper_service` pode ser substituido
	por outro coletor sem impactar autenticacao/notificacoes.


### Observacao importante
Este projeto tem foco educacional/avaliativo. Em cenario real, o recomendado e
sempre respeitar termos de uso, `robots.txt`, limites legais e acordos de
consumo de dados.


## Docker
Requisitos: Docker e Docker Compose instalados.

Subir tudo:
- `docker-compose up --build`

O arquivo .env ja vem com valores padrao para rodar localmente.

Portas:
- App principal: http://localhost:3000
- Auth: http://localhost:3001
- Notifications: http://localhost:3002
- Scraper: http://localhost:3003
