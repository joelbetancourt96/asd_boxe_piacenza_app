# AGENTS.md — ASD Boxe Piacenza

Web app ufficiale della palestra ASD Boxe Piacenza (dal 1968): vetrina pubblica e area admin per pugili, corsi, dati palestra e notizie.

## Stack e struttura
- Ruby 3.3.14, Rails 8.1, PostgreSQL, Active Storage (`:local` in dev, `:cloudflare`/R2 in produzione), ERB, Tailwind CSS v4, Vue 3 via importmap solo dove serve.
- Hosting Render Frankfurt (Web Starter + DB Basic); produzione su https://boxepiacenza.it; unico DB da `DATABASE_URL` per primary/cache/queue/cable.
- Modelli in `app/models/`: `User`, `Profile`, `AthleteDetail`, `Course`, `Enrollment`, `GymInfo`, `NewsPost`; controller admin in `app/controllers/admin/`; test Minitest in `test/`.

## Comandi
- Dev: `bin/dev`; test: `bin/rails test` e `bin/rails test:system`; lint/sicurezza: `bin/rubocop`, `bin/brakeman --no-pager --exit-on-warn`; pulizia notizie datate (distruttiva, solo su richiesta): `bin/rails news:cleanup_old`.

## Convenzioni
- Codice, modelli, rotte e test in inglese; UI, flash, mailer, errori di validazione ed etichette enum in italiano (`config/locales/it.yml`) più traduzione inglese (`en.yml`). Ogni testo visibile passa da `t()`/`I18n.t`; i dati DB restano contenuto.
- Segui `rubocop-rails-omakase`: logica nei modelli, controller snelli, niente gemme o dipendenze non necessarie. Per moduli JS locali con importmap: `pin "nome"` in `config/importmap.rb` e import bare (`"nome"`), mai path relativi `./file`.
- Footer pubblico: sfondo brand `bg-[#ee1D23]`, testo bianco con opacità, griglia desktop 5/4/3, una colonna su mobile; telefono/email come link `tel:`/`mailto:` con safe navigation.
- Favicon/PWA: derivati da `app/assets/images/logo_app.jpg` su tela quadrata brand `#ee1D23`, file in `public/` linkati da layout e manifest; niente SVG segnaposto e usare nuovi filename per evitare la cache Chrome dei favicon.

## Regole di dominio / trappole conosciute
- `profiles.isVisible` è camelCase nel DB; `profiles.show_record` (default `false`) controlla solo la griglia V/P/S in `/boxers`: se `false` è nascosta a tutti (admin compreso), mentre `wins/draws/losses` restano in `/boxers.json`.
- `/boxers` è solo vetrina (Vue su `/boxers.json`); creazione/modifica/toggle stanno in `/admin/impostazioni` e nel form pugile, preservando lista e `#pugili`. `Profile` ha `belongs_to :user, optional: true`: i pugili creati da `/boxers/new` non hanno account; `/boxers/new` è admin-only, forza `atleta_agonista` e `athlete_details.fpi_card_id` è unico.
- `/admin/impostazioni` è un accordion: Pugili è server-side; Corsi, Dati Palestra e Notizie sono lazy da `/admin/impostazioni/{corsi,dati-palestra,notizie}`; gli hash `#pugili`/`#corsi`/`#dati-palestra`/`#notizie` aprono una sezione e chiudono le altre.
- `GymInfo.current` è in cache 24h (`gym_info_global`), invalidata dai callback `after_commit`; usare sempre `@gym_info&.campo`. `GymInfo` è record unico (`singleton`), modificabile dalla sezione Dati Palestra; `info_email` alimenta Contatti, footer, Privacy e destinatario di `ContactMailer`.
- `Course`: `end_time > start_time`, giorni facoltativi; eliminazione bloccata se esistono `Enrollment`. `description` è nel form ma non nella tabella admin.
- `NewsPost`: titolo/data obbligatori, `is_visible` default `true`, max 8 immagini JPEG/PNG/WebP da 8 MB. `/notizie` mostra solo notizie visibili: ultimo evento passato mascherato (“Evento concluso”) + 5 prossimi eventi in ordine crescente (oggi è prossimo). Click su una foto apre un lightbox full-screen nativo (`<dialog>`, solo foto dell’evento, vanilla JS) con frecce, contatore e chiusura via Escape/sfondo. In update usare `images.attach(images)` dopo `assign_attributes`, mai `images:` dentro `update`; su errore le nuove foto vanno riselezionate.
- `db/seeds.rb` deve restare idempotente (`find_or_create_by!`/`find_or_initialize_by`, mai `destroy_all` su dati modificabili; `GymInfo` con `singleton: true`, `User` con `password_confirmation`).
- `config/storage.yml` R2 richiede `request_checksum_calculation` e `response_checksum_validation` = `"when_required"`. Gmail SMTP: `From` coincide con `SMTP_USERNAME`/`SMTP_USER`, `To` = `GymInfo.info_email`, `Reply-To` visitatore.
- Debito noto: `SOLID_QUEUE_IN_PUMA` non attivo (possibili blob orfani, pulibili con `ActiveStorage::Blob.unattached.find_each(&:purge)`); `default_url_options` usa `RENDER_EXTERNAL_HOSTNAME` finché le email non avranno link.

## Memoria
- All’inizio leggi `MEMORY.md`, `docs/constitution.md` e la spec attiva (`specs/NNN-*/`) se presente; il codice resta la fonte di verità per i dettagli.
- Al termine di ogni task aggiorna `MEMORY.md` (stato, decisioni con perché, errori da evitare, prossimi passi), max ~50 righe: sintetizza o elimina ciò che non serve più. Se un’informazione diventa regola permanente, spostala in `AGENTS.md`; non salvare mai password, chiavi o `RAILS_MASTER_KEY`.

## Modo di lavorare
- Fai solo ciò che è richiesto; cambi piccoli e mirati, senza riscrivere ciò che funziona.
- Per funzionalità nuove o refactor usa il Modo Plan: prima file da toccare, casi limite, decisioni da chiarire e aggiornamenti a `AGENTS.md`/`MEMORY.md`, senza scrivere codice finché non approvo. Al termine riassumi cosa hai cambiato e ogni decisione presa in autonomia.

## Limiti
- ✅ Sempre: eseguire `bin/rails test` e `bin/rubocop` (più `bin/brakeman` per modifiche sensibili) prima di dichiarare concluso; verificare le UI anche a 375px con Chrome DevTools quando disponibile; chiedere sporadicamente all’utente se vuole eseguire `bin/rails news:cleanup_old` (distruttivo).
- ⚠ Pregunta antes: aggiungere gemme, creare migrazioni DB, modificare `config/database.yml`, cambiare il contratto JSON di `/boxers.json`, introdurre dipendenze o funzionalità non richieste.
- 🚫 Nunca: toccare `config/credentials.yml.enc`/`backup_boxe.dump`, rimuovere `require_admin!` dalle rotte admin o hardcodare credenziali (`SMTP_*`, `R2_*`, `DATABASE_URL`, `RAILS_MASTER_KEY`).
