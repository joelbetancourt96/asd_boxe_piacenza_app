---
name: rails-boxe-guard
description: Usala sempre quando modifichi modelli, controller, migrazioni, view ERB o componenti Vue in ASD Boxe Piacenza.
---
# Regole tecniche ASD Boxe Piacenza

## Checklist prima di scrivere codice
1. **Database & Modelli:** Se aggiungi campi a `Profile` o `AthleteDetail`, verifica `strong_parameters` nei controller (`BoxersController`, `RegistrationsController`), le fixture in `test/fixtures/` e l'idempotenza di `db/seeds.rb`. Rispetta il camelCase esatto della colonna `profiles.isVisible`.
2. **Autorizzazioni & Sicurezza:** Ogni endpoint che crea, modifica o elimina dati deve verificare `logged_in?` o `require_admin!` / `admin_user?` e restituire redirect/status appropriati. Non esporre segreti o credenziali fuori da `ENV`.
3. **Gestione Errori & Mailer:** Nei blocchi `rescue` dei controller (es. `ContactsController`), registra sempre l'errore con `Rails.logger.error` prima di fare redirect con messaggio flash in italiano. Verifica che `GymInfo` sia gestito con safe navigation (`&.`) nelle viste condivise.
4. **Active Storage:** Non assumere che i file locali persistano in produzione (Render usa `:local` finché `R2_BUCKET` non è attivo). Usa sempre gli helper standard di Active Storage (`url_for`, `rails_blob_path`).
5. **Vue & CSP:** In `app/views/boxers/index.html.erb` Vue è montato su `#boxers-list` e consuma `/boxers.json`. Mantieni sincronizzata la struttura JSON restituita dal controller con il template Vue.
6. **I18n & Testi:** Tutti i testi visibili all'utente devono essere in italiano (preferibilmente usando `config/locales/it.yml`).

## Verifiche obbligatorie al termine
- Esegui `bin/rails test`.
- Esegui `bin/rubocop` (nessuna offesa consentita).
- Esegui `bin/brakeman --no-pager --exit-on-warn` se hai toccato controller, input utente o query SQL.
- Se hai toccato file in `app/views/` o `app/javascript/`, avvia il server e verifica con Chrome DevTools (desktop e mobile 375px) che non ci siano errori nella console JS.