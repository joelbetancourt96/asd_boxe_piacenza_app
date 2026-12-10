# MEMORY.md — ASD Boxe Piacenza

Memoria condivisa tra sessioni (max ~50 righe).

## Stato attuale
- App Rails 8.1 funzionante in produzione (Docker/Kamal su Render, storage Cloudflare R2)[cite: 52].
- Pagine attive: Home, Chi siamo, Corsi, Contatti (con `ContactMailer`), Pugili (`/boxers` + `/boxers.json` con filtro live e modifica riservata ad `admin`), Signup/Login/Logout custom (`has_secure_password`)[cite: 52].
- Test suite Minitest presente ma minimale (`test/models/` ancora vuoti, test base su controller e mailer)[cite: 52].

## Decisioni (e perché)
- Autenticazione custom con `has_secure_password` e sessione Rails invece di Devise per mantenere il controllo completo e poche dipendenze[cite: 52].
- Vue 3 usato solo per componenti reattivi mirati (navbar mobile e filtro pugili) senza trasformare l'app in una SPA completa[cite: 52].
- Cache di 24h su `GymInfo.first` per evitare query ripetute su ogni pagina (header/footer)[cite: 52].

## Apprendimenti ed errori da evitare
- In `SessionsController#create` sono presenti due `puts` di debug residui (`user.email` causa `NoMethodError` se l'utente non esiste!): da ripulire appena si tocca l'autenticazione[cite: 52].
- `ContactMailer#submission_email` chiama `GymInfo.first.info_email`: assicurarsi che nei test e negli ambienti ci sia sempre un record `GymInfo`[cite: 52].
- La CI esegue `bin/brakeman`, `bin/importmap audit`, `bin/rubocop` e `bin/rails db:test:prepare test test:system`[cite: 52].

## Prossimi step
- Configurare `docs/constitution.md`, skill SDD e subagenti.
- Definire la prossima funzionalità tramite `/sdd-spec` o `/coordinator`.