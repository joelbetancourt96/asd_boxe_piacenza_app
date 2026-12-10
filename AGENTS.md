# AGENTS.md — ASD Boxe Piacenza

Web app ufficiale della palestra ASD Boxe Piacenza (Palestra Bruno Orsi dal 1968): vetrina pubblica, corsi, pugili agonisti, contatti e area gestione atleti.

## Stack e struttura
- **Backend:** Ruby 3.3.14, Rails 8.1, PostgreSQL, Active Storage (`:local` in dev, `:cloudflare` R2 in prod)[cite: 52].
- **Frontend:** ERB + Tailwind CSS v4 (`app/assets/tailwind/application.css`) + Vue 3 (via `importmap` nella navbar e script inline in `app/views/boxers/index.html.erb`)[cite: 52].
- **Dominio (`app/models/`):** `User` (1:1 con `Profile`), `Profile` (`enum profile_type`: `admin`, `allenatore`, `atleta_agonista`, `amatore`), `AthleteDetail`, `Course`, `Enrollment`, `GymInfo`[cite: 52].

## Comandi
- Avvio dev: `bin/dev` (avvia Rails server + `tailwindcss:watch`)[cite: 52]
- Test suite: `bin/rails test` (unit/integration) e `bin/rails test:system`[cite: 52]
- Linter & Sicurezza (CI): `bin/rubocop` e `bin/brakeman --no-pager --exit-on-warn`[cite: 52]

## Convenzioni e regole di dominio
- **Lingua:** Codice, modelli, rotte interne e test in **inglese**; testi UI, messaggi flash, mailer e locale di default (`config/locales/it.yml`) in **italiano**[cite: 52].
- **Stile:** Seguire `rubocop-rails-omakase`[cite: 52].
- **Trappole note nel DB/Codice:**
  - `profiles.isVisible` usa camelCase nel DB: rispettare il nome esatto della colonna[cite: 52].
  - `@gym_info` è in cache per 24 ore (`Rails.cache.fetch("gym_info_global")`) in `ApplicationController`[cite: 52].
  - La pagina `/boxers` carica i dati asincroni da `/boxers.json` tramite componente Vue 3[cite: 52].

## Flusso SDD e Memoria
- Leggi `MEMORY.md`, `docs/constitution.md` e la spec attiva (`specs/NNN-*/`) prima di toccare codice.
- Aggiorna `MEMORY.md` al termine di ogni task (max ~50 righe, senza mai salvare password, chiavi o `RAILS_MASTER_KEY`).

## Limiti
- **Sempre:** Eseguire `bin/rails test` e `bin/rubocop` prima di dichiarare concluso un task; verificare modifiche UI anche su viewport mobile (375px) con Chrome DevTools[cite: 52].
- **Chiedi prima:** Aggiungere gemme nel `Gemfile`, creare nuovi file di migrazione DB, modificare il contratto JSON di `/boxers.json`[cite: 52].
- **Mai:** Toccare `config/credentials.yml.enc`, `backup_boxe.dump`, o rimuovere la protezione `require_admin!` dalle rotte amministrative[cite: 52].