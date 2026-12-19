# MEMORY.md — ASD Boxe Piacenza

Memoria condivisa tra sessioni (max ~50 righe).

## Stato attuale
- App Rails 8.1 live su Render (`https://asd-boxe-piacenza.onrender.com`) tramite Docker in regione Frankfurt, con CI GitHub Actions verde (Ruby 3.3.14, RuboCop, Brakeman).
- Database PostgreSQL (`asd-boxe-piacenza-db`) attivo e popolato via `db:seed`.
- Storage attualmente su `:local` (effimero ad ogni re-deploy) e invio email tramite Gmail SMTP: mittente `r.joelbetancourt96@gmail.com`, destinatario `info.boxepiacenzacr@gmail.com`, Reply-To email del visitatore.
- Pagine attive: Home, Chi siamo, Corsi, Contatti (`ContactMailer`), Pugili (`/boxers` + `/boxers.json` con filtro live, solo profili `isVisible: true`, gestione riservata ad `admin`), Signup/Login/Logout custom (`has_secure_password`).

## Decisioni (e perché)
- **Strategia a costo zero iniziale:** Web Service e DB su piano Render Free in attesa dei dati di pagamento della società (entro 30 giorni va effettuato l'upgrade del DB per evitarne la scadenza).
- **Storage temporaneo `:local` con fallback su `:cloudflare` R2:** Predisposto in `config/storage.yml` ma attivabile via `ENV` appena la dirigenza fornisce accesso per Cloudflare R2.
- **Autenticazione custom e Vue 3 mirato:** `has_secure_password` invece di Devise per controllo completo; Vue 3 solo su navbar mobile e filtro pugili senza trasformare l'app in SPA.
- **Cache di 24h su `GymInfo.first`:** Evita query ripetute su header e footer.

## Apprendimenti ed errori da evitare
- **Bug aperto — Invio mail `/contatti` in produzione:** diagnosticato `Net::OpenTimeout` su `smtp.gmail.com:587`: Render Free blocca le porte SMTP in uscita. In attesa del piano a pagamento; resta attivo il logging dell'eccezione in `ContactsController#create`.
- **Fix (2026-12-10):** rimossi i `puts` di debug da `SessionsController#create` (il login con email inesistente non va più in 500) e aggiunto il filtro `isVisible: true` in `BoxersController#index`; coperti da test in `test/controllers/sessions_controller_test.rb` e `test/controllers/boxers_controller_test.rb`.
- **Seeds idempotenti (2026-12-19):** `GymInfo` usa `find_or_create_by!` (niente `destroy_all`) per non cancellare modifiche fatte dalla società; footer e pagina Contatti usano safe navigation su tutti i campi `@gym_info` (testata con `GymInfo` assente).
- `ContactMailer#submission_email` invia a `info.boxepiacenzacr@gmail.com` con `reply_to` dell'utente; il mittente deve coincidere con `SMTP_USERNAME` (o `SMTP_USER`) e usare una App Password Gmail. `GymInfo.info_email` alimenta la pagina Contatti: tenerlo allineato.
- La CI esegue `bin/brakeman`, `bin/importmap audit`, `bin/rubocop` e `bin/rails db:test:prepare test test:system`.

## Prossimi step
- Completare setup SDD e subagenti in `.opencode/`.
- Al ricevimento dei dati dalla dirigenza: configurare variabili `R2_*` su Render, passare alla Gmail ufficiale e fare upgrade del DB Render.
