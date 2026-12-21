# MEMORY.md — ASD Boxe Piacenza

Memoria condivisa tra sessioni (max ~50 righe).

## Stato attuale (2026-12-19)
- Sito live in produzione su **https://boxepiacenza.it** (dominio Aruba, scadenza 19/12/2027, 14,63 €/anno IVA incl.); `www` redirige al dominio principale e l'URL `https://asd-boxe-piacenza.onrender.com` resta abilitato.
- Render: Web Service **Starter** ($7/mese, 0.5 CPU/512 MB, niente stand-by, porte SMTP sbloccate) + PostgreSQL **Basic** ($6/mese, backup automatici, nessuna scadenza a 30 giorni), regione Frankfurt, deploy Docker.
- Password PostgreSQL ruotata via `ALTER USER` (DBeaver) e sincronizzata in `DATABASE_URL` su Render.
- Storage immagini su **Cloudflare R2** (`asd-boxe-piacenza-prod`, free tier 10 GB); upload foto pugili verificato in produzione. Blob orfani ripuliti con `ActiveStorage::Blob.unattached.find_each(&:purge)`.
- Email `/contatti` funzionante via Gmail SMTP 587: mittente `r.joelbetancourt96@gmail.com`, destinatario `info.boxepiacenzacr@gmail.com`, Reply-To email del visitatore.
- Pagine attive: Home, Chi siamo, Corsi, Contatti, Pugili (`/boxers` + `/boxers.json` con filtro live e `isVisible: true`, solo vetrina), Impostazioni admin (`/admin/impostazioni`, card Pugili con tabella e toggle visibilità inline), Signup/Login/Logout custom (`has_secure_password`).
- i18n completo it/en (2026-12-20): tutte le viste pubbliche e admin (`/admin/impostazioni`, form pugili, auth, privacy/cookie), mailer, flash e errori di validazione usano `t()`/`I18n.t`; etichette enum `profile_type` tradotte; `test/integration/i18n_test.rb` verifica l'assenza di `translation missing` in italiano e inglese.
- CI GitHub Actions verde: `bin/brakeman`, `bin/importmap audit`, `bin/rubocop`, `bin/rails test` + `test:system`.

## Decisioni (e perché)
- **Piani a pagamento attivati:** Starter + DB Basic per eliminare stand-by, scadenza DB e blocco SMTP del piano Free.
- **R2 free tier** invece dello storage locale: le foto pugili non sono più effimere ai re-deploy.
- **`request_checksum_calculation` / `response_checksum_validation` = `when_required`** in `config/storage.yml`: senza questa patch gli upload R2 fallivano con `InvalidRequest`.
- **Autenticazione custom + Vue 3 mirato:** `has_secure_password` invece di Devise; Vue solo su navbar mobile e filtro pugili.
- **Cache 24h su `GymInfo.first`:** riduce query ripetute su header e footer.
- **Pugili creati dall'admin senza account (2026-12-19):** `profiles.user_id` reso nullable (`belongs_to :user, optional: true`); `/boxers/new` crea solo profili `atleta_agonista` visibili (ignora `profile_type` dai params) con `athlete_detail` annidato e contatori a 0. `athlete_details.fpi_card_id` unico anche a livello DB (indice unico + validazione).
- **Flag `show_record` (2026-12-21):** nuova colonna `profiles.show_record` (boolean, default `false`, `null: false`, migration `20261221120000`); in `/boxers` la griglia record V/P/S è nascosta a tutti (admin compreso) quando `false`, mentre `wins/draws/losses` restano in `/boxers.json` (aggiunto campo `show_record`). Gestibile inline in `/admin/impostazioni` (tabella + card mobile, `PATCH /admin/impostazioni/pugili/:id/record-visibilita` → `Admin::BoxersController#update_record_visibility`) e dal form pugile con checkbox `isVisible` e `show_record`; `profile_type` rimosso da edit e strong params (sempre `atleta_agonista`). Al deploy i profili esistenti hanno `show_record: false` finché non riattivati.
- **Sezione Impostazioni admin (2026-12-20):** namespace `admin` con `Admin::BaseController` e dashboard `/admin/impostazioni` (anche `/admin`); card Pugili a tutta larghezza con tabella paginata lato server (10 per pagina via query `q`, `sort` last_name|first_name, `direction` asc|desc, `page`; ricerca multi-parola ILIKE su nome/cognome; default cognome asc; colonne Cognome/Nome ordinabili, nickname, peso, FPI Card, toggle `isVisible` inline via `PATCH .../pugili/:id/visibilita`, “Modifica” e “Elimina” via `DELETE .../pugili/:id` in transazione su iscrizioni + profilo/detail + user; toggle ed elimina preservano lo stato lista). Indice composito `profiles(profile_type, last_name, first_name)` (migration 20261220120000).
- **Accordion `/admin/impostazioni` (2026-12-21):** le tre sezioni (Pugili, Corsi, Dati Palestra) sono pannelli impilati espandibili indipendentemente con JS vanilla inline (`aria-expanded`/`aria-controls`/`hidden`, chevron); Pugili aperta di default, Corsi e Dati Palestra chiuse con la sola descrizione (rimosse chiavi i18n `coming_soon`/`coming_soon_button` e diciture “Prossimamente”/“In arrivo”). `GET /admin/impostazioni` interroga solo i pugili; `GymInfo` arriva dalla cache 24h globale per il footer e `Course` non viene interrogato: espandere le sezioni statiche non fa query.
- **Mobile-first `/admin/impostazioni` (2026-12-20):** sotto `md` la tabella (8 colonne, `min-w-[800px]`) è sostituita da card impilate `app/views/admin/settings/_boxer_card.html.erb` (nome, nickname, badge visibilità, peso, FPI Card, toggle e azioni full-width); tabella desktop solo `hidden md:block`. Il clipping orizzontale su iPhone era causato dal grid item senza `min-w-0` che si allargava a 720px. Paginazione compatta con `Admin::SettingsHelper#admin_boxers_pagination_items` (finestra ±1 + ellissi, max 5 voci). Gli `id` del toggle mobile usano il suffisso `_mobile_` per non duplicare quelli della tabella.

## Apprendimenti ed errori da evitare
- **Nota aperta — blob orfani Active Storage:** sovrascrivendo un allegato, `ActiveStorage::PurgeJob` può lasciare blob orfani finché non si attiva un queue adapter persistente (Solid Queue + `SOLID_QUEUE_IN_PUMA`, già predisposti ma non attivi).
- **Nota aperta — `default_url_options`:** in produzione usa ancora `RENDER_EXTERNAL_HOSTNAME` (`asd-boxe-piacenza.onrender.com`); se le email conterranno link, passare a `boxepiacenza.it`.
- **Fix (2026-12-21) — upload foto su validazione fallita:** in `boxers/_form` `image_tag boxer.profile_image` lanciava `ArgumentError (Cannot get a signed_id for a new record)` quando il form veniva ri-renderizzato con un file appena caricato ma non salvato; ora la preview si mostra solo se `profile_image.blob&.persisted?`, altrimenti messaggio `boxers.form.photo_not_saved` che invita a riselezionare la foto. `_form` marca `required` i campi obbligatori (`first_name`, `last_name`, `fpi_card_id`, `category`, `wins`, `draws`, `losses`, `weight` con `min 0.1`) per bloccare l’invio nel browser; il riuso della foto tramite blob firmato è stato valutato e rinviato finché non c’è pulizia dei blob orfani.
- **Fix (2026-12-19):** footer e pagina Contatti con safe navigation `@gym_info&.`; `GymInfo` nei seed con `find_or_create_by!` (niente `destroy_all`).
- **Fix (2026-12-10):** rimossi i `puts` da `SessionsController#create` (login con email inesistente non più 500) e filtro `isVisible: true` in `/boxers.json`; test di regressione.
- `ContactMailer` usa come mittente `SMTP_USERNAME`/`SMTP_USER` Gmail + App Password; `GymInfo.info_email` alimenta la pagina Contatti: tenerlo allineato.

## Prossimi step
- Valutare attivazione Solid Queue (`SOLID_QUEUE_IN_PUMA`) per purge degli allegati e job.
- Aggiornare `default_url_options` a `https://boxepiacenza.it` quando serviranno link nelle email.
- Completare setup SDD e subagenti in `.opencode/`.
- Collegare un `User` ai profili pugile creati dall'admin (`user_id: nil`) quando servirà il login dell'atleta.
