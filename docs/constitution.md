# Costituzione — ASD Boxe Piacenza
Principi non negoziabili. Ogni spec, plan e task deve rispettare questi vincoli.

1. **Stack monolitico snello:** Ruby 3.3.14, Rails 8.1, PostgreSQL, ERB, Tailwind CSS v4 e Vue 3 mirato. Niente framework SPA esterni o gemme non strettamente necessarie.
2. **La spec comanda:** Nessuna funzionalità viene implementata se non è definita nella spec attiva. In caso di dubbi o ambiguità, ci si ferma e si chiede.
3. **Logica nei modelli, controller snelli:** Validazioni, query complesse e regole di business risiedono nei modelli ActiveRecord (o service objects), non nelle view o nei controller.
4. **Tests e CI come gate:** Ogni nuova logica va coperta con Minitest (`bin/rails test`). Vietato avanzare con test rossi, warning di `bin/brakeman` o errori di `bin/rubocop`.
5. **Protezione dati, ruoli e segreti:** Le azioni amministrative richiedono autorizzazione esplicita (`require_admin!` / `admin_user?`), rispetto del GDPR e nessuna credenziale hardcodata nel repository (solo `ENV`).
6. **Lingua:** Codice, classi, colonne DB e commenti tecnici in inglese; tutta l'interfaccia utente, le email e i messaggi di errore in italiano.