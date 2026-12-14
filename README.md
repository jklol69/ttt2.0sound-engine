# GRID//DUEL - Shared Voice Studio

Eraldi privaatne arendustooriist. Mangukoodi ega mangus kasutatavaid helifaile see ei muuda.

## Kuidas tiim kasutab

1. UPLOAD: vali tegelane ja WIN/LOSE, lohista mitu originaalfaili, kinnita jagamisluba ja vajuta Upload. Iga fail saab oma ID. Piir: 30 s, 6 MiB faili kohta; brauser peab formaati dekodeerima.
2. EDIT: vali uks jagatud originaal. Kasuta senise Mix Labi liugureid, animatsiooni, Original/Processed ning Voice Only/Game Ambient valikuid. Anna variandile nimi ja vajuta SAVE AS NEW VARIANT. Iga salvestus loob uue WAV-i, mitte ei kirjuta vana ule. Export processed WAV on samuti alles.
3. FINISHED: vali variant. PLAY BOTH esitab salvestatud WAV-i koos originaalanimatsiooni ja valitud ambient-mootoriga. Uuesti saab valida vastast, helitugevust ja soundscape'i. DOWNLOAD WAV salvestab ainult toodeldud haale (mitte taustamuusika ega videot). EDIT ORIGINAL WITH THESE SETTINGS taastab originaali ja salvestatud parameetrid; uus salvestus loob uue variandi.

Originaalid, variandid, nimed ja autorid on tiimis uhised. Nimekiri uueneb iga 15 sekundi jarel aktiivsel lehel, Refresh library uuendab kohe. Liugurite mustandid on lokaalsed; teised naevad tulemust alles salvestamisel. Nii ei teki sama faili ule kirjutamise konflikti. Uhine parool + kasutaja valitud nimi on lihtne tiimiligipaas, mitte kontrollitud individuaalsed kontod. Arge jagage parooli valjapoole tiimi. Salvestage ainult helisid, mille jagamiseks on luba.

## Esmalt kohalik test (Windows PowerShell)

Paki ZIP lahti, ava voice-studio kaust terminalis. Node.js 22.16+ (voi uuem LTS).

```powershell
Copy-Item .env.example .env
notepad .env
```

Asenda STUDIO_PASSWORD enda pika juhusliku parooliga (min 12 marka; soovitatav 24+). Jata Supabase'i read tuhjaks. Salvesta ja sule Notepad.

```powershell
npm.cmd start
```

Ava Chrome'is http://localhost:8090. Brauser kusib nime ja parooli. Nimi on klippide juures kuvatav autorinimi. Proovi teise nimega inkognito aknas. Failid salvestuvad kohalikku studio-data kausta; serveri taaskaivitamine neid ei kustuta. Kohalik server kuulab vaikimisi ainult loopback-aadressi. Interneti kaudu koostooks kasuta allolevat HTTPS-serverit; ara ava oma arvuti porte.

## Jagatud veebiversioon (Render + Supabase)

Soovitus: tee eraldi privaatne GitHubi repo ja uus Render Web Service, et testlabor ei puutuks kokku manguserveri koodiga. Void kasutada ka olemasolevat repot, paigutades kogu voice-studio kausta sinna ning maarates Renderi Root Directory = voice-studio. Helifaile ega .env faili ara commiti.

1. Supabase: ava SQL Editor ja kaivita supabase-setup.sql. See lisab ainult voice_studio_clips tabeli, privaatse grid-duel-voice-studio bucket'i ja selle ligipaasupiirangu. Soovi korral kasuta laborile eraldi Supabase'i projekti, et lahutada arendustooriista andmed mangust. SQL ei muuda mangutabeleid.
2. GitHub Desktop: loo privaatne repo, kopeeri voice-studio kausta SISU uude reposse, commit ja push. Alternatiivina lisa kaust olemasolevasse reposse.
3. Render: New > Web Service, uhenda repo. Runtime Node, Node versioon 22.16+ voi uuem LTS, Build Command `npm ci`, Start Command `npm start`, Health Check Path `/health`. Kui repo sisaldab voice-studio alamkausta, Root Directory `voice-studio`; muidu jata tuhjaks. Free sobib prototuubiks, kuid arvestage Renderi ja Supabase'i kasutuspiirangutega.
4. Render Environment (serveris, mitte GitHubis ega HTML-is):
   - STUDIO_PASSWORD = pikk juhuslik tiimiparool
   - SUPABASE_URL = projekti URL (https://...supabase.co)
   - SUPABASE_SERVICE_ROLE_KEY = projekti legacy service_role voti (mitte anon/public voti). See voti on rangelt serverisisene; ara saada seda vestlusse ega jaga tiimile.
   - Render maarab PORT ise.
5. Deploy. Jaga tiimile ainult uue Voice Studio HTTPS-aadress ja labori parool privaatse kanali kaudu. Iga inimene sisestab enda autorinime. Veendu, et sisselogimata API tagastab 401 ning Supabase bucket on Private.

Renderi tasuta teenuse lokaalne ketas ei ole pusiv. Seepärast keeldub server Renderis ilma Supabase'i konfiguratsioonita kaivitumast. Pilveklipid ja metadata sailivad Supabase'is, mitte Renderi lokaalsel kettal. Kohalikke proovifaile ei migreerita automaatselt pilve.

## Kontroll ja piirangud

`npm.cmd test` kaivitab Node'i testid: kolm algfaili, uheksa varianti, autorid, autentimine, lubade kontroll, eksporditud WAV-i baidid, taaskaivitus ja Supabase REST-lepingu mock-test. Brauseri komponendid kontrolliti kolme eraldi Chromiumi testisessiooniga, kasutades kohalikku API testisilda; 3 originaali -> 9 varianti -> esitus/ambient -> WAV eksport -> edit'i taastamine. Tavaline browseri URL navigatsioon oli testikeskkonnas blokeeritud, seega reaalset HTTPS-sisselogimist ja live Supabase'i/Renderi deploy'd pole testitud. Subjektiivset helimixi ei hinnatud.

UPLOADis saab kustutada originaale ja FINISHEDis variante. Originaali ei saa kustutada enne sellest tehtud variantide kustutamist. Kustutamine on kogu tiimi jaoks püsiv ja vajab kinnitust. Kõigil tiimiparooliga kasutajatel on kustutamisõigus. Parooli jagavad koik liikmed ja autorinimi on nende endi sisestatud. Valmis helivariandid ei lahe automaatselt mangusse. Failid on maksimaalselt 6 MiB; originaalid kuni 30 s. Kui pilve metadata salvestamine nurjub parast edukat object upload'i, voib maha jaada orbobjekt; server logib ID, et omanik saaks seda kontrollida. Tavaparselt ei eemalda server kunagi helifaile automaatselt. Salvestusmaht ja kasutuslimiidid soltuvalt Supabase'i paketist.


## V2 update (loudness normalization + delete)

1. Existing Voice Studio Supabase project -> SQL Editor -> New query. Run `supabase-update-v3.sql` once. It includes the DELETE grant, name UPDATE grant and index; it does not delete any data. Do not run this in the game database by mistake if a separate project is used.
2. Extract the update ZIP into a separate folder. Copy its contents (preserving `public/index.html`) into the existing `ttt2.0sound-engine` repository via GitHub Desktop -> Repository -> Show in Explorer. Replace existing files. Do not copy into the game repo.
3. Commit, push, deploy existing Render service. No new environment variables, new project, or password required. Refresh browser.
4. In EDIT, new originals default to normalization enabled, -18 LUFS. Keep the same target across clips. The processed preview and WAV use the same rendered buffer, after trim, fade, EQ and reverb. Original bypasses processing. Short clips (<400ms) use a shortened measurement window. K-weighted gated loudness is an estimate; mono is measured as dual mono. Sample peak ceiling -1 dBFS (not oversampled true peak), maximum boost +18 dB; crest-heavy or very quiet recordings may fall below the target. Manual voice gain precedes normalization. Existing finished WAVs are not changed, and old saved recipes without normalization settings reopen with normalization off. To normalize old clips, re-edit the original and save a new variant. No changes to game audio.
5. UPLOAD and FINISHED each have Delete buttons. A confirmation is required. Delete an unused source or a variant; other variants are preserved. A source with dependent variants cannot be deleted. Other users see changes at the next library refresh (15s when visible). If someone deletes an original while another user is editing, saving a new variant will be rejected. Database deletion precedes audio cleanup to protect references; cleanup retries once and reports the ID if cleanup fails. An administrator can remove an orphan object in the private bucket by that ID after verifying the metadata row is absent. Shared-password users can delete one another's files; only share with trusted teammates.

V2 tests: `npm test` passed all 3 suites (local persistent deletion, multi-user access, dependent source protection, validation, mock Supabase DELETE/storage contract). Chromium UI tested via local HTTP test bridge (direct browser navigation blocked by environment), including upload, automatic normalization, save, finished playback and deletion. Two synthetic signals with measured levels -34.0 and -7.9 LUFS both reached -18.0 LUFS. Real Supabase/Render deployment and subjective listening are not tested. No existing data migrated or deleted by the update itself.

## V3 combined update (V2 + rename)

If V2 has not been installed, install this package directly. Run `supabase-update-v3.sql` once in the existing Voice Studio Supabase project; it includes the V2 DELETE grant and index, plus a column-level UPDATE grant for name. It is safe to repeat and does not change existing clips. Copy the package into the sound-engine repository, preserving public/index.html. Commit, push, deploy, refresh.

Rename is available in UPLOAD and FINISHED next to Delete. All signed-in team members can rename shared clips. It changes only the display name (1-100 characters), not original filenames, audio bytes, IDs, authors, processing, context, or source links. Other users see the updated name at the next library refresh. Finished export uses the current display name. Concurrent name changes use last successful write. Existing V2 audio processing and deletion are retained.

V3 verification: node --test test.cjs passed 4/4 suites, including local and mocked Supabase rename, cross-user access, invalid names/fields, missing clips, audio equality, source protection and restart persistence. Server and embedded browser scripts passed syntax checks. V3 has not been tested in an interactive browser or on live Supabase/Render.
