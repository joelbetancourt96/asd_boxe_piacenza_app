---
name: rails-boxe-guard
description: Usala sempre quando modifichi modelli, controller, migrazioni, view ERB o componenti Vue in ASD Boxe Piacenza.
---
# Regole tecniche ASD Boxe Piacenza

## Checklist prima di scrivere codice
1. **Database & Modelli:** Se aggiungi campi a `Profile` o `AthleteDetail`, verifica `strong_parameters` nei controller (`BoxersController`, `RegistrationsController`) e le fixture in `test/fixtures/`[cite: 52].
2. **Autorizzazioni:** Ogni endpoint che crea, modifica o elimina dati deve verificare `logged_in?` o `admin_user?` e restituire redirect/status appropriati[cite: 52].
3. **Vue & CSP:** In `app/views/boxers/index.html.erb` Vue è montato su `#boxers-list` e consuma `/boxers.json`[cite: 52]. Mantieni sincronizzata la struttura JSON restituita dal controller con il template Vue[cite: 52].
4. **I18n & Testi:** Tutti i testi visibili all'utente devono essere in italiano (preferibilmente usando `config/locales/it.yml`)[cite: 52].

## Verifiche obbligatorie al termine
- Esegui `bin/rails test`[cite: 52].
- Esegui `bin/rubocop` (nessuna offesa consentita)[cite: 52].
- Esegui `bin/brakeman --no-pager --exit-on-warn` se hai toccato controller, input utente o query SQL[cite: 52].
- Se hai toccato file in `app/views/` o `app/javascript/`, avvia il server e verifica con Chrome DevTools (desktop e mobile 375px) che non ci siano errori nella console JS[cite: 52].