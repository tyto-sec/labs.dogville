# Dog Ville — CTF Lab

Laboratório de pentest web + escalação de privilégios, autocontido e
determinístico. Sobe com um único comando e reproduz sempre o mesmo estado.

> **Aviso de spoiler:** a resolução completa, com payloads e comandos na ordem
> exata, está em [`SOLUTION.md`](SOLUTION.md). Leia só se quiser as respostas.

## Visão geral

A **Dog Ville** é um pet shop fictício. O ambiente simula o host `web01` com
três frentes web (site institucional, loja e agenda) e um servidor NFS legado
usado para backups. O objetivo é obter execução de código na loja e escalar
privilégios até `root`.

Cadeia (alto nível):

1. Repositório Git exposto no site institucional → vhosts e endpoints.
2. Fuzzing da agenda → credenciais administrativas da loja.
3. `robots.txt` da loja → painel administrativo (nome não trivial).
4. Edição de perfil do painel → SSTI → shell como `www-data`.
5. NFS com `no_root_squash` → SUID root → `root`.

## Requisitos

- Docker + Docker Compose v2.
- Para a etapa final (NFS): cliente NFS no host (`nfs-common`) e `gcc` para
  compilar o binário SUID estático. Em Debian/Kali:
  `sudo apt install nfs-common gcc libc6-dev`.
- O kernel do host precisa suportar `nfsd` (o container NFS roda privilegiado).

## Subir

```bash
docker compose up -d --build
```

Aguarde alguns segundos até o banco e o NFS ficarem saudáveis
(`docker compose ps`). O estado inicial (schema, seed, usuários, share NFS e
`.git` exposto) é criado na build/entrypoint, sem passos manuais.

## Portas publicadas

| Porta | Serviço                         |
|-------|---------------------------------|
| 8080  | HTTP (nginx / todos os vhosts)  |
| 2049  | NFS v4 (share de backups)       |

Não há conflito com 80/443/3306/5432 do host.

## Domínios

Adicione ao `/etc/hosts` da sua máquina (uma vez):

```
127.0.0.1 localhost bestbuy.dogville.local schedule.dogville.local
```

- Site institucional: <http://localhost:8080/>
- Loja: <http://bestbuy.dogville.local:8080/>
- Agenda: <http://schedule.dogville.local:8080/>

## Como jogar

- Comece pelo site institucional em `localhost:8080`.
- Inspecione a aplicação normalmente (páginas públicas, comentários no HTML,
  e-mails, `robots.txt`, metadados). A descoberta do endpoint `/staff` na agenda
  é feita por fuzzing de diretórios com uma wordlist comum; o restante da cadeia
  é guiado por pistas.
- Cada etapa tem uma condição objetiva de sucesso (arquivo, flag ou resposta
  verificável).
- Flags: uma de usuário (`www-data`) e uma de `root`.

## Reset

```bash
docker compose down -v
docker compose up -d --build
```

`down -v` remove volumes (banco e share NFS) e a próxima subida recria o estado
inicial idêntico.

## Estrutura

```
lab-dogville/
├── docker-compose.yml
├── README.md
├── SOLUTION.md
├── .env.example
├── app/          # landing (nginx), bestbuy (Flask), schedule (Flask), nfs
├── db/           # schema.sql + seed.sql
├── files/        # árvore plantada (share NFS + flags)
└── scripts/      # build do .git exposto
```

## Regras

- Ambiente de laboratório: não use nada disso contra sistemas sem autorização.
- O container `nfs` roda privilegiado por necessidade do `nfsd`; é intencional.
- Não edite o seed para "facilitar": o desafio foi desenhado para ser resolvido
  como está.
