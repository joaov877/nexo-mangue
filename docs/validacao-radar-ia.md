# Roteiro de validação — Radar de Editais com IA

Execute os comandos na raiz do repositório, em Git Bash. Não execute `prisma migrate reset`: esse comando pode apagar dados.

## 1. Conferir ambiente e iniciar dependências

```bash
node --version
npm --version
npm run db:up
docker compose ps
```

Confirme que PostgreSQL aparece como `healthy` e Redis como `Up`.

## 2. Conferir migrações e gerar Prisma Client

```bash
npm run prisma:generate -w apps/api
npx prisma migrate status --schema apps/api/prisma/schema.prisma
```

O resultado esperado é que o banco esteja atualizado. Se houver migração pendente, pare e revise antes de aplicar.

## 3. Executar verificações automatizadas

```bash
npm ci
npm run typecheck
npm test
npm run build
```

Todos os comandos devem terminar com código de saída zero. O teste pode apresentar aviso do Jest sobre encerramento de worker; registre o aviso mesmo se os testes passarem.

## 4. Iniciar API e verificar saúde

Em um terminal:

```bash
npm run dev:api
```

Em outro terminal, na raiz:

```bash
curl -i http://localhost:3000/api/health
```

Esperado: HTTP 200 e JSON com `status: "ok"`.

## 5. Verificar dados do Radar

```bash
cd apps/api
npx prisma studio
```

Abra `PublicCall`. A tabela vazia é válida antes da primeira análise; não crie registros manualmente para simular uma execução da IA.

## 6. Teste integrado da IA — requisitos

A rota administrativa exige um JWT de usuário com papel `ADMIN`; o seed atual cria startups, mentores e investidores, mas não cria administrador. A chave `OPENAI_API_KEY` deve existir somente no arquivo de ambiente local da API ou no ambiente de execução, nunca em comandos, commits ou mensagens.

Antes de fazer uma chamada real à OpenAI, confirme que existe um administrador autorizado e que o texto enviado é de um edital público. A chamada pode gerar custo. Não use dados pessoais ou documentos privados.

Quando houver administrador e API ativa, testar:
- `POST /api/admin/editais/analisar` com `sourceUrl` e `sourceText` (texto com pelo menos 100 caracteres);
- `GET /api/admin/editais/pendentes`;
- `PATCH /api/admin/editais/:id/revisao` com status `REVIEWED` ou `REJECTED`;
- endpoint de startup `GET /api/startups/me/editais-sugeridos`, com perfil de startup e edital revisado.

Uma resposta da análise deve ser confirmada também em `PublicCall`; apenas compilar ou receber HTTP 200 não comprova que o registro foi persistido corretamente.
