# MEMORY.md — ASD Boxe Piacenza

Memoria del progetto tra sessioni. Max ~50 righe: sintetizza o elimina ciò che non serve più.

## Stato attuale
- Produzione live su https://boxepiacenza.it (dominio Aruba fino al 19/12/2027; `www` redirige; URL Render attivo). Render Frankfurt: Web Starter + PostgreSQL Basic; unico DB da `DATABASE_URL`.
- Pagine pubbliche: Home, Chi siamo, Corsi, Notizie, Contatti, Privacy/Cookie, Pugili (`/boxers` vetrina + `/boxers.json`); auth custom `has_secure_password`; i18n completo it/en; CI GitHub Actions verde (`brakeman`, `importmap audit`, `rubocop`, `rails test` + `system`).
- Storage immagini su Cloudflare R2 (`asd-boxe-piacenza-prod`, 10 GB free) in produzione; `/contatti` via Gmail SMTP 587 (mittente `r.joelbetancourt96@gmail.com`, destinatario `GymInfo.info_email`).
- Admin `/admin/impostazioni`: accordion Pugili (tabella server-side 10/pagina, ricerca multi-parola, ordinamento, toggle visibilità/record, elimina in transazione), Corsi (CRUD), Dati Palestra (record unico), Notizie (CRUD + upload/purge foto).
- Notizie pubbliche `/notizie`: solo visibili, ultimo passato mascherato + 5 futuri in ordine crescente; click su una foto apre il lightbox full-screen nativo (solo foto dell’evento, vanilla JS, nessuna dipendenza); pulizia periodica con `bin/rails news:cleanup_old` (distruttiva, su richiesta).
- Favicon/PWA con logo Boxe Piacenza intero generato da `logo_app.jpg` su tela quadrata `#ee1D23` (`favicon.ico`, PNG 16/32, apple-touch 180, PWA 192/512); rimossi `public/icon.png` e `icon.svg` rossi.
- Test suite verde: 161 test, 1034 assertion (25/12/2026); verifica UI mobile con Chrome DevTools quando il MCP è disponibile.

## Decisioni (e perché)
- Render Starter + DB Basic: evitano stand-by, scadenza DB e blocco SMTP del piano Free.
- R2 + `when_required`: foto persistenti ai deploy e upload funzionanti su R2.
- Auth custom + Vue mirato: meno dipendenze; Vue solo su navbar mobile e filtro pugili.
- Cache 24h `GymInfo.current`: riduce query ripetute; invalidazione `after_commit` su create/update/destroy.
- Flag `isVisible` e `show_record` separati: visibilità profilo distinta dalla griglia record; pugili admin senza account (`user_id: nil`) e `profile_type` forzato `atleta_agonista`.
- Notizie con `is_visible`: nasconde bozze/vecchie notizie senza cancellarle; pulizia distruttiva solo con rake su richiesta.
- NewsPost foto: `removed_image_ids` virtuale esclude le foto da rimuovere dal limite di 8; purge solo dopo `save` riuscito, su errore le foto restano.
- `Admin::BaseController` + `require_admin!`: autorizzazione admin centralizzata; il link “Impostazioni” è solo UI e non sostituisce il controllo server-side.
- Seed idempotenti: `db:prepare` li esegue al primo avvio e non deve sovrascrivere dati modificati dall’admin.
- Favicon con nuovi filename e SVG segnaposto rimosso: Chrome cachea a lungo i favicon e la SVG rossa aveva precedenza sul PNG.

## Apprendimenti ed errori da evitare
- Blob orfani: `ActiveStorage::PurgeJob` può lasciarli senza queue persistente; pulire con `ActiveStorage::Blob.unattached.find_each(&:purge)`.
- Email con link: aggiornare `default_url_options` da `RENDER_EXTERNAL_HOSTNAME` a `https://boxepiacenza.it`.
- Validazione foto NewsPost: `attachment_changes["images"]` include già le foto esistenti; non sommarle di nuovo.
- Form foto esistenti news: X overlay con checkbox `sr-only` + card `has-[:checked]:hidden`, per nascondere subito senza salvare.
- Upload foto pugile fallito: mostrare preview solo se `blob&.persisted?`, messaggio `photo_not_saved`; campi obbligatori con `required`.
- `@gym_info` sempre con safe navigation; `profiles.isVisible` è camelCase, non confonderlo con `show_record`.
- Importmap e moduli locali: un import relativo (`./file`) dentro `application.js` risolve a `/assets/file` e dà 404, bloccando tutto `application.js` (navbar Vue inclusa); aggiungere `pin "file"` in `config/importmap.rb` e importarlo con nome bare.

## Prossimi step
- Valutare attivazione Solid Queue (`SOLID_QUEUE_IN_PUMA`) per purge e job.
- Aggiornare `default_url_options` quando le email conterranno link.
- Completare setup SDD/subagenti in `.opencode/` e collegare un `User` ai pugili admin quando servirà il login atleta.
- Verificare a 375px le ultime modifiche UI quando Chrome DevTools torna disponibile.
