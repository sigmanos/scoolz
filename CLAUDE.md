# HTL School Tool

## Tech Stack

- Next.js mit App Router
- TypeScript
- Supabase
- Docker
- pnpm

## Struktur

- `src/app` – App-Router-Seiten und Layouts
- `src/components` – wiederverwendbare UI-Komponenten
- `src/lib/supabase` – Supabase-Clients und Hilfsfunktionen
- `supabase/migrations` – Datenbankmigrationen

## Befehle

```bash
pnpm dev
pnpm lint
pnpm typecheck
pnpm test
pnpm build
docker compose up -d
```

## Regeln

- Vor Änderungen zuerst einen Plan erstellen.
- Nie direkt auf `main` pushen.
- Keine Secrets committen.
- Vor „fertig“ `pnpm lint`, `pnpm typecheck` und `pnpm test` ausführen.
- `supabase/migrations` nur nach vorheriger Rücksprache ändern.
