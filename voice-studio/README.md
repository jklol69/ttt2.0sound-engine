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

Praegu on variantide loend append-only; kustutamisnuppu ega tiimi haldusliidest ei ole. Parooli jagavad koik liikmed ja autorinimi on nende endi sisestatud. Valmis helivariandid ei lahe automaatselt mangusse. Failid on maksimaalselt 6 MiB; originaalid kuni 30 s. Kui pilve metadata salvestamine nurjub parast edukat object upload'i, voib maha jaada orbobjekt; server logib ID, et omanik saaks seda kontrollida. Tavaparselt ei eemalda server kunagi helifaile automaatselt. Salvestusmaht ja kasutuslimiidid soltuvalt Supabase'i paketist.
