# AGENTS.md — ASD Boxe Piacenza

Web app ufficiale della palestra ASD Boxe Piacenza (Palestra Bruno Orsi dal 1968): vetrina pubblica, corsi, pugili agonisti, contatti e area gestione atleti.

## Stack e struttura
- **Backend:** Ruby 3.3.14, Rails 8.1, PostgreSQL, Active Storage (`:local` di default in dev, `:cloudflare` su Cloudflare R2 in produzione — bucket `asd-boxe-piacenza-prod`, piano free 10 GB).
- **Frontend:** ERB + Tailwind CSS v4 (`app/assets/tailwind/application.css`) + Vue 3 (via `importmap` nella navbar e script inline in `app/views/boxers/index.html.erb`).
- **Hosting & DB:** Render in regione Frankfurt — Web Service Docker piano **Starter** ($7/mese, SMTP in uscita sbloccate, niente stand-by) + PostgreSQL piano **Basic** ($6/mese, backup automatici, nessuna scadenza a 30 giorni). `config/database.yml` unifica `primary`, `cache`, `queue` e `cable` sullo stesso `DATABASE_URL`.
- **Produzione:** live su **https://boxepiacenza.it** (dominio Aruba, scadenza 19/12/2027; `www.boxepiacenza.it` redirige al dominio principale; l'URL `https://asd-boxe-piacenza.onrender.com` resta abilitato).
- **Modelli di dominio (`app/models/`):** `User` (1:1 con `Profile`), `Profile` (`enum profile_type`: `admin`, `allenatore`, `atleta_agonista`, `amatore`), `AthleteDetail`, `Course`, `Enrollment`, `GymInfo`.

## Comandi
- Avvio dev: `bin/dev` (avvia Rails server + `tailwindcss:watch`)
- Test suite: `bin/rails test` (unit/integration) e `bin/rails test:system`
- Linter & Sicurezza (CI): `bin/rubocop` e `bin/brakeman --no-pager --exit-on-warn`

## Convenzioni e regole di dominio
- **Lingua:** Codice, modelli, rotte interne e test in **inglese**; testi UI, messaggi flash, mailer, errori di validazione ed etichette enum in **italiano** (locale di default `config/locales/it.yml`) con traduzione **inglese** in `config/locales/en.yml`. Tutte le stringhe visibili passano da `t()`/`I18n.t` (niente testo hardcoded in viste/controller); i dati DB (nomi/descrizioni corsi, categorie) restano contenuto e non si traducono. `config.i18n.available_locales` include `:es` ma non esiste `es.yml`.
- **Stile:** Seguire `rubocop-rails-omakase`.
- **Trappole note nel DB/Codice:**
  - `profiles.isVisible` usa camelCase nel DB: rispettare il nome esatto della colonna. `profiles.show_record` è snake_case, default `false`: controlla la griglia record V/P/S in `/boxers` (nascosta a tutti, admin compreso, quando `false`); è indipendente da `isVisible` e non va confuso con la visibilità del profilo.
  - `@gym_info` è in cache per 24 ore (`Rails.cache.fetch("gym_info_global")`) in `ApplicationController`; in tutte le viste (footer, Contatti, ecc.) usare sempre safe navigation (`@gym_info&.campo`).
  - `db/seeds.rb` viene eseguito al primo avvio da `bin/rails db:prepare`: deve restare idempotente (`find_or_create_by!`, mai `destroy_all` su dati modificabili dalla società come `GymInfo`) e includere sempre `password_confirmation` per `User`.
  - `config/storage.yml` (provider `cloudflare`/R2) richiede `request_checksum_calculation` e `response_checksum_validation` = `"when_required"`, altrimenti gli upload falliscono con `InvalidRequest`.
  - Gmail SMTP in produzione: `From` = `r.joelbetancourt96@gmail.com` (deve coincidere con `SMTP_USERNAME`/`SMTP_USER` + App Password), `To` = `info.boxepiacenzacr@gmail.com`, `Reply-To` = email del visitatore. `GymInfo.info_email` alimenta la pagina Contatti: tenerlo allineato.
  - Nota aperta: `ActiveStorage::PurgeJob` può lasciare blob orfani senza queue adapter persistente (`SOLID_QUEUE_IN_PUMA` non attivo); pulizia manuale con `ActiveStorage::Blob.unattached.find_each(&:purge)`.
  - Nota aperta: `config.action_mailer.default_url_options` usa ancora `RENDER_EXTERNAL_HOSTNAME`; aggiornare a `boxepiacenza.it` se le email conterranno link.
  - `Profile` ha `belongs_to :user, optional: true`: i pugili creati da `/boxers/new` non hanno account (`user_id: nil`) e non possono fare login finché non viene collegato un `User`; non assumere `profile.user` presente.
  - `/boxers/new` è admin-only, non permette `profile_type` nei params e forza `atleta_agonista`; anche `PATCH /boxers/:id` non permette più di cambiare `profile_type` (select rimosso dal form: tutti i pugili della sezione sono `atleta_agonista`). Il form condiviso `app/views/boxers/_form.html.erb` ha checkbox `isVisible` (default `true`) e `show_record` (default `false`); `create_profile_params`/`profile_params` permettono `:isVisible` e `:show_record`. `athlete_details.fpi_card_id` è unico (validazione + indice DB).
  - La pagina `/boxers` carica i dati asincroni da `/boxers.json` tramite componente Vue 3 ed è solo vetrina: creazione, modifica e toggle di visibilità/record si raggiungono esclusivamente da `/admin/impostazioni` e dal form pugile (nessun controllo admin sulle card). `/boxers.json` include `show_record`; la griglia V/P/S è renderizzata solo se `show_record` è `true` (nascosta a tutti quando `false`, mentre `wins/draws/losses` restano nel JSON).
  - In `/admin/impostazioni` (tabella desktop + card mobile) ci sono due toggle inline indipendenti, entrambi su profili `atleta_agonista` e con redirect che preserva stato lista e ancora `#pugili`: visibilità profilo via `PATCH /admin/impostazioni/pugili/:id/visibilita` (`Admin::BoxersController#update_visibility`, param `visible`) e record via `PATCH /admin/impostazioni/pugili/:id/record-visibilita` (`Admin::BoxersController#update_record_visibility`, param `show_record`).
  - Le tre sezioni di `/admin/impostazioni` (Pugili, Corsi, Dati Palestra) sono pannelli accordion impilati con toggle indipendenti e JS vanilla inline (`button[aria-expanded][aria-controls]`, pannello con `hidden`, chevron decorativo): Pugili è aperta di default col contenuto server-side invariato, Corsi e Dati Palestra sono chiuse di default e mostrano la sola descrizione (nessun badge “Prossimamente” né bottone “In arrivo”). `GET /admin/impostazioni` interroga solo i pugili; `GymInfo` viene dalla cache globale 24h del layout e `Course` non viene interrogato: espandere Corsi/Dati Palestra non esegue query né richieste.
  - Il pulsante “Elimina” della tabella pugili chiama `DELETE /admin/impostazioni/pugili/:id` (`Admin::BoxersController#destroy`) con conferma JS: in un'unica transazione elimina le `Enrollment` del profilo, il `Profile` (con `AthleteDetail` via `dependent: :destroy`) e lo `User` collegato se presente; il `User` non esiste per i pugili creati da `/boxers/new`.
  - La tabella pugili di `/admin/impostazioni` è paginata lato server (`Admin::SettingsController`, 10 per pagina) con parametri query `q`, `sort` (`last_name`/`first_name`), `direction` (`asc`/`desc`) e `page`, whitelistati; ricerca multi-parola `ILIKE` su nome/cognome con `sanitize_sql_like`; default cognome ascendente; indice DB composito `profiles(profile_type, last_name, first_name)`. `Admin::SettingsHelper` genera link/form preservando lo stato; i redirect di toggle/elimina mantengono `q`/`sort`/`direction`/`page` e l'ancora `#pugili`.
  - Le funzionalità di gestione vivono sotto `namespace :admin` con `Admin::BaseController`; `admin_user?`/`require_admin!` sono centralizzati in `ApplicationController` (helper per la navbar). Il link "Impostazioni" è visibile solo agli admin ma non sostituisce l'autorizzazione server-side; `/admin` e `/admin/impostazioni` mostrano la dashboard.

## Flusso SDD e Memoria
- Leggi `MEMORY.md`, `docs/constitution.md` e la spec attiva (`specs/NNN-*/`) prima di toccare codice.
- Aggiorna `MEMORY.md` al termine di ogni task (max ~50 righe, senza mai salvare password, chiavi o `RAILS_MASTER_KEY`).

## Limiti
- **Sempre:** Eseguire `bin/rails test` e `bin/rubocop` prima di dichiarare concluso un task; verificare modifiche UI anche su viewport mobile (375px) con Chrome DevTools.
- **Chiedi prima:** Aggiungere gemme nel `Gemfile`, creare nuovi file di migrazione DB, separare i database in `config/database.yml`, modificare il contratto JSON di `/boxers.json`.
- **Mai:** Toccare `config/credentials.yml.enc`, `backup_boxe.dump`, rimuovere la protezione `require_admin!` dalle rotte amministrative o hardcodare credenziali (`SMTP_*`, `R2_*`, `DATABASE_URL`, `RAILS_MASTER_KEY`) nel codice.