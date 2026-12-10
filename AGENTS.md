# AGENTS.md — ASD Boxe Piacenza

Web app ufficiale della palestra ASD Boxe Piacenza (Palestra Bruno Orsi dal 1968): vetrina pubblica, corsi, pugili agonisti, contatti e area gestione atleti.

## Stack e struttura
- **Backend:** Ruby 3.3.14, Rails 8.1, PostgreSQL, Active Storage (`:local` di default o fallback se `R2_BUCKET` è assente, `:cloudflare` R2 in prod quando configurato).
- **Frontend:** ERB + Tailwind CSS v4 (`app/assets/tailwind/application.css`) + Vue 3 (via `importmap` nella navbar e script inline in `app/views/boxers/index.html.erb`).
- **Hosting & DB:** Render (Web Service Docker + singolo DB PostgreSQL in regione Frankfurt). `config/database.yml` unifica `primary`, `cache`, `queue` e `cable` sullo stesso `DATABASE_URL`.
- **Dominio (`app/models/`):** `User` (1:1 con `Profile`), `Profile` (`enum profile_type`: `admin`, `allenatore`, `atleta_agonista`, `amatore`), `AthleteDetail`, `Course`, `Enrollment`, `GymInfo`.

## Comandi
- Avvio dev: `bin/dev` (avvia Rails server + `tailwindcss:watch`)
- Test suite: `bin/rails test` (unit/integration) e `bin/rails test:system`
- Linter & Sicurezza (CI): `bin/rubocop` e `bin/brakeman --no-pager --exit-on-warn`

## Convenzioni e regole di dominio
- **Lingua:** Codice, modelli, rotte interne e test in **inglese**; testi UI, messaggi flash, mailer e locale di default (`config/locales/it.yml`) in **italiano**.
- **Stile:** Seguire `rubocop-rails-omakase`.
- **Trappole note nel DB/Codice:**
  - `profiles.isVisible` usa camelCase nel DB: rispettare il nome esatto della colonna.
  - `@gym_info` è in cache per 24 ore (`Rails.cache.fetch("gym_info_global")`) in `ApplicationController`; nelle viste condivise usare sempre safe navigation (`@gym_info&.campo`).
  - `db/seeds.rb` viene eseguito al primo avvio da `bin/rails db:prepare`: deve restare idempotente (`find_or_create_by!`) e includere sempre `password_confirmation` per `User`.
  - La pagina `/boxers` carica i dati asincroni da `/boxers.json` tramite componente Vue 3.

## Flusso SDD e Memoria
- Leggi `MEMORY.md`, `docs/constitution.md` e la spec attiva (`specs/NNN-*/`) prima di toccare codice.
- Aggiorna `MEMORY.md` al termine di ogni task (max ~50 righe, senza mai salvare password, chiavi o `RAILS_MASTER_KEY`).

## Limiti
- **Sempre:** Eseguire `bin/rails test` e `bin/rubocop` prima di dichiarare concluso un task; verificare modifiche UI anche su viewport mobile (375px) con Chrome DevTools.
- **Chiedi prima:** Aggiungere gemme nel `Gemfile`, creare nuovi file di migrazione DB, separare i database in `config/database.yml`, modificare il contratto JSON di `/boxers.json`.
- **Mai:** Toccare `config/credentials.yml.enc`, `backup_boxe.dump`, rimuovere la protezione `require_admin!` dalle rotte amministrative o hardcodare credenziali (`SMTP_*`, `R2_*`, `DATABASE_URL`, `RAILS_MASTER_KEY`) nel codice.