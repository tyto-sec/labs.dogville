# Notas internas — Dog Ville Web

Ambiente `web01`. Três frentes:

- **Institucional** — `http://localhost/` (este repositório, pasta `public/`).
- **Loja (e-commerce)** — `http://bestbuy.dogville.local/`
  - API de catálogo: `/api/products`, `/api/products/<id>`
  - Login: `/login`
- **Agenda (banho & tosa)** — `http://schedule.dogville.local/`
  - API: `/api/appointments`

Os vhosts estão configurados no nginx (`deploy/nginx/dogville.conf`).
O painel da loja e a integração com a agenda ficam no deploy separado.

> Lembrete: subir as entradas em `/etc/hosts` do host de teste apontando os
> dois domínios para o IP do `web01`.
