# iLoveEyes — App Store Connect Metadata, 12+ Language Descriptions, Review Notes & Screenshot Spec

---

## 1. Core ASO Metadata (Verified Character Limits)

- **Categories:** Primary `Health & Fitness`, Secondary `Trivia`
- **Pricing:** 100% Free (No IAP, No Ad SDKs)
- **Availability:** Worldwide **except China mainland**
- **App Privacy:** `Data Not Collected`
- **Hardware:** iPhone only (`TARGETED_DEVICE_FAMILY = 1`), Face ID / TrueDepth required

### English (U.S.) — Primary Global Slot
- **Title (25/30):** `iLoveEyes: Eye Break Quiz`
- **Subtitle (29/30):** `Hands-Free Screen Rest Trivia`
- **Keywords (98/100):** `strain,exercise,yoga,20,rule,desk,vision,relief,gaze,relax,computer,focus,blink,fatigue,work,care`
- **Promotional Text:** `Take a 2-minute screen break: look 2+ meters past your iPhone (Left = NO, Right = YES) to answer smart trivia. 100% on-device — zero video recorded.`

### Spanish (Mexico) — Mexico + 2nd Free US Indexing Slot
- **Title (28/30):** `iLoveEyes: Pausa Visual Quiz`
- **Subtitle (25/30):** `Descanso Ocular Sin Manos`
- **Keywords (96/100):** `ojos,vista,pantalla,fatiga,pomodoro,office,monitor,tired,dry,workout,stretch,pause,timer,refresh`

### Slovak (`sk`)
- **Title (28/30):** `iLoveEyes: Očný kvíz a pauza`
- **Subtitle (27/30):** `Oddych od monitora pohľadom`
- **Keywords (95/100):** `oči,zrak,cvik,joga,únava,počítač,práca,prestávka,sústredenie,tréning,obrazovka,hlava,kancelária`

---

## 2. App Review Notes (Paste directly into App Store Connect)

```text
Thank you for reviewing iLoveEyes!

1. Hardware Requirement (TrueDepth / Face ID):
iLoveEyes uses ARKit ARFaceTrackingConfiguration on the front TrueDepth camera to detect left/right eye gaze without requiring touch. It requires an iPhone with Face ID (iPhone X or newer, excluding iPhone SE). Devices without TrueDepth display a clear compatibility message.

2. How to Test Gaze Answering:
- On first launch, tap "Allow Camera & Try First Break" on the onboarding screen and grant camera permission.
- Hold the iPhone comfortably at ~35–50 cm in front of your face.
- A brief 1.5s center calibration runs, followed by a quick 5-second live gaze test:
  * Look FAR LEFT past the left edge of the iPhone (focusing 2+ meters away) -> Left arrow lights up and checks off.
  * Look FAR RIGHT past the right edge of the iPhone -> Right arrow lights up and checks off.
- The quiz begins automatically: read the Yes/No question during the countdown, then look far LEFT for NO or far RIGHT for YES. Keep your head steady and move your eyes.

3. TrueDepth Privacy Guarantee:
All ARFaceAnchor gaze calculations run 100% on-device in volatile RAM in real time and are discarded immediately after each frame. No video, photos, face meshes, or biometric data are ever recorded, stored, or transmitted. There are no third-party analytics or ad SDKs (Data Not Collected).

4. Cross-Promotion:
The app is 100% free with no paywall. A subtle native card in Settings ("More from Developer") and on the summary screen (from session #2+) opens our companion reader app iLoveRead (App ID 6846890315) using Apple's native SKStoreProductViewController.
```

---

## 3. High-Contrast Screenshot Specification (First 3 Screenshots)

> **Critical Contrast Rule:** Inside the app we keep the calm night-slate `#0B0F14` + `#40C7C2` palette, but on the App Store canvas a dark iPhone on a pure black background disappears in search thumbnails.
> **Solution:** Use a deep indigo-slate gradient backdrop (`#0F1A2B` → `#0B0F14`) with a **luminous radial teal glow (`#40C7C2` at 28–35% opacity) directly behind the iPhone** + a crisp **1.5 pt `#40C7C2` rim highlight** around the device bezel. Keep headlines **96–110 pt ExtraBold (`#F4FAFC`)** and subheadlines **44–50 pt Medium (`#B8D4E3`)** so every word is effortlessly readable in tiny search thumbnails.

1. **Screenshot #1 (Hero — 1-Second Mechanic + Curiosity Gap):**
   - **Headline:** `2-Min Eye Break.` / `Answer With Your Eyes.`
   - **Visual:** Glowing dark iPhone centered with luminous teal halo; **outside the phone bezel** oversized high-contrast pills **`← NO`** (left) and **`YES →`** (right) with soft directional gaze rays extending 2+ m past the phone. Screen shows real Curiosity Gap question: *„Did Oxford University exist before the Aztec Empire?“*
2. **Screenshot #2 (Camera Privacy Trust + „Aha“ Moment):**
   - **Headline:** `100% On-Device.` / `Zero Video Recorded.`
   - **Visual:** Result card (`+1 pt • Correct!`) with 1-sentence aha explanation (*„Teaching at Oxford began around 1096 — over 300 years before the Aztec Empire.“*) + bold green shield badge **`On-Device TrueDepth • Data Not Collected`**.
3. **Screenshot #3 (Desk Habit, Reminders & Snooze):**
   - **Headline:** `Beat Screen Fatigue.` / `Smart Desk Breaks.`
   - **Visual:** Daily goal ring (`3/5 today`), Workday Streak badge, topic chips (`Science`, `History`, `Nature`, `Geography`), and a crisp floating iOS notification card showing **`Start 2-Min Break`** & **`Snooze 10 min`**.

---

## 4. App Store Descriptions (13 Languages — Hook + Benefits + How It Works + Privacy + Disclaimer)

### English (`en-US`)
Take a 2-minute eye break from your monitor — without touching your screen.
Answer smart Yes/No trivia by focusing 2+ meters past the edge of your iPhone (Left = NO, Right = YES).
100% processed on your device. No video is ever recorded, stored, or sent.

Staring at a laptop all day locks your eye muscles at one close distance. iLoveEyes turns a healthy screen break into an engaging, hands-free micro-quiz — a smart alternative to doomscrolling.

WHY YOU'LL LOVE IT
• Hands-Free Eye Stretch: Focus far past the phone edge to give your eye muscles a real break from close-up screens.
• Curiosity-Driven Trivia: Over 2,100 questions across Science, History, Nature, Geography, and optional Mental Math — with crisp 1-sentence "aha" explanations.
• Smart Desk Reminders + Snooze: Set work hours (Mon–Fri) and intervals (20 / 45 / 60 min) with one-tap Snooze directly from your Lock Screen.
• Workday Streak & Daily Goal: Track your daily breaks with a calm Workday Streak that never penalizes weekends.
• Gentle Zen Feedback: Calm dark interface, soft audio chimes, haptics, and Glasses Mode.
• 100% Free: No paywalls, no accounts, no ads tracking you.

HOW IT WORKS
1. Read a quick Yes/No question during the short countdown.
2. Focus 2+ meters past the phone: look far LEFT for NO, or far RIGHT for YES.
3. Get instant feedback and a 1-sentence explanation, then return to work refreshed.

PRIVACY FIRST
iLoveEyes uses the front TrueDepth camera (Face ID iPhones) solely to detect left/right gaze direction in real time in volatile memory. Zero video, photos, or face data are ever saved or transmitted. App Privacy: Data Not Collected.

DISCLAIMER
iLoveEyes is a general wellness and screen-break companion designed to encourage regular breaks from digital displays. It is not a medical device and does not diagnose, treat, cure, or prevent any medical or eye condition.

---

### Slovak (`sk`)
Dopraj očiam 2-minútovú pauzu od monitora — úplne bez dotyku displeja.
Odpovedaj na chytrý Áno/Nie kvíz tým, že zaostríš 2+ metre mimo okraj iPhonu (Vľavo = NIE, Vpravo = ÁNO).
100 % spracovanie priamo v iPhone. Žiadne video sa neukladá ani nikam neodosiela.

Celodenné pozeranie do monitora unavuje oči aj hlavu. iLoveEyes premieňa zdravú pracovnú prestávku na príjemný, hands-free mikro-kvíz — inteligentný oddych namiesto bezcieľneho scrollovania.

HLAVNÉ VÝHODY
• Uvoľnenie očí pohľadom do diaľky: Zaostrenie 2+ metre mimo telefón dáva očným svalom skutočnú úľavu od blízkej obrazovky.
• Zvedavostný kvíz s „aha“ efektom: Vyše 2 100 otázok (Veda, História, Príroda, Geografia a voliteľná Matematika) s krátkymi vysvetleniami.
• Chytré pripomienky + Snooze: Nastav si pracovný čas (Po–Pi), interval (20 / 45 / 60 min) a odlož pauzu na 1 klik priamo zo zamknutej obrazovky.
• Denný cieľ a Pracovná séria: Sleduj svoj denný rytmus bez stresu — víkendy tvoju sériu nerozbijú.
• Pokojný tmavý dizajn: Šetrný nočný vizuál, jemné zen zvuky, haptika a Režim okuliare.
• 100 % zadarmo: Bez predplatného, bez registrácie, bez sledovania.

AKO TO FUNGUJE
1. Počas krátkeho odpočtu si prečítaš otázku.
2. Zaostríš 2+ metre mimo telefón: ďaleko VĽAVO = NIE, ďaleko VPRAVO = ÁNO.
3. Okamžite uvidíš výsledok s 1-vetovým vysvetlením a vrátiš sa k práci s čistou hlavou.

SÚKROMIE NA PRVOM MIESTE
iLoveEyes používa prednú TrueDepth kameru (iPhony s Face ID) výhradne na rozpoznanie smeru pohľadu v reálnom čase v pamäti RAM. Žiadne video, fotky ani tvárové dáta sa nikdy neukladajú ani neodosielajú.

UPOZORNENIE
iLoveEyes je wellness a screen-break spoločník na podporu pravidelných prestávok od obrazoviek. Nie je zdravotníckou pomôckou a neslúži na diagnostiku, liečbu ani prevenciu očných ochorení.

---

### Czech (`cs`)
Dopřej očím 2minutovou pauzu od monitoru — úplně bez dotyku displeje.
Odpovídej na chytrý Ano/Ne kvíz tím, že zaostříš 2+ metry mimo okraj iPhonu (Vlevo = NE, Vpravo = ANO).
100 % zpracování přímo v iPhonu. Žádné video se neukládá ani nikam neodesílá.

Celodenní koukání do monitoru unavuje oči i hlavu. iLoveEyes proměňuje zdravou přestávku v příjemný hands-free mikro-kvíz — chytrý odpočinek místo bezcílného scrollování.

HLAVNÍ PŘÍNOSY
• Uvolnění očí pohledem do dálky: Zaostření 2+ metry mimo telefon uleví očím od blízké obrazovky.
• Zvědavostní kvíz s vysvětlením: Přes 2 100 otázek (Věda, Historie, Příroda, Geografie a volitelná Matematika).
• Chytré připomínky + Snooze: Nastav si pracovní dobu (Po–Pá), interval (20 / 45 / 60 min) a odlož pauzu na 1 kliknutí ze zamčené obrazovky.
• Denní cíl a Pracovní série: Sleduj svůj rytmus bez stresu — víkendy tvou sérii nerozbijí.
• Klidný tmavý vzhled, jemné zen zvuky, haptika a Režim brýle. 100 % zdarma.

JAK TO FUNGUJE
1. Během krátkého odpočtu si přečteš otázku.
2. Zaostříš 2+ metry mimo telefon: daleko VLEVO = NE, daleko VPRAVO = ANO.
3. Okamžitě uvidíš výsledek s krátkým vysvětlením a vrátíš se k práci odpočatý.

SOUKROMÍ NA PRVNÍM MÍSTĚ
iLoveEyes využívá přední TrueDepth kameru (iPhony s Face ID) výhradně pro detekci směru pohledu v reálném čase v paměti RAM. Žádné video ani fotky se neukládají ani neodesílají.

UPOZORNĚNÍ
iLoveEyes je wellness společník pro pravidelné pauzy od obrazovek. Není zdravotnickým prostředkem a neslouží k diagnostice, léčbě ani prevenci očních onemocnění.

---

### German (`de-DE`)
Gönn deinen Augen eine 2-Minuten-Pause vom Monitor – ganz ohne Berührung.
Beantworte clevere Ja/Nein-Fragen, indem du 2+ Meter am iPhone vorbeischaust (Links = NEIN, Rechts = JA).
100 % lokal auf dem Gerät. Kein Video wird jemals gespeichert oder gesendet.

• Augen-Entspannung in die Ferne: Der Blick über den Bildschirmrand hinaus entspannt die Augenmuskeln.
• Clevere Trivia: Über 2.100 Fragen aus Wissenschaft, Geschichte, Natur, Geografie und optional Mathe – mit kurzen Aha-Erklärungen.
• Pausen-Erinnerungen + Snooze: Arbeitszeiten (Mo–Fr), Intervalle (20 / 45 / 60 Min.) und Snooze direkt vom Sperrbildschirm.
• Werktags-Serie & Tagesziel: Wochenenden unterbrechen deine Serie nie.
• Augenschonendes dunkles Design, Zen-Klänge, Haptik & Brillenmodus. 100 % kostenlos.

SO FUNKTIONIERT'S
1. Lies die Frage während des Countdowns.
2. Schau 2+ Meter am iPhone vorbei: LINKS = NEIN, RECHTS = JA.
3. Erhalte sofort Feedback und eine kurze Erklärung.

DATENSCHUTZ
TrueDepth (iPhone mit Face ID) erkennt nur die Blickrichtung in Echtzeit im Arbeitsspeicher. Keine Aufzeichnung, keine Speicherung, keine Weitergabe.

HINWEIS
iLoveEyes ist eine Wellness-App für regelmäßige Bildschirmpausen. Sie ist kein Medizinprodukt und dient nicht der Diagnose, Behandlung oder Vorbeugung von Augenerkrankungen.

---

### Spanish (`es-ES` & `es-MX`)
Tómate una pausa visual de 2 minutos lejos del monitor — sin tocar la pantalla.
Responde preguntas curiosas de Sí/No enfocando 2+ metros más allá de tu iPhone (Izquierda = NO, Derecha = SÍ).
Procesamiento 100 % en el dispositivo. No se graba, guarda ni envía ningún vídeo.

• Descanso visual a distancia: Enfocar lejos del teléfono relaja los músculos oculares tras horas de pantalla.
• Trivia inteligente: Más de 2.100 preguntas de Ciencia, Historia, Naturaleza, Geografía y Matemáticas opcionales con explicaciones breves.
• Recordatorios + Snooze: Configura tu horario laboral (Lun–Vie), intervalos (20 / 45 / 60 min) y pospón desde la pantalla bloqueada.
• Meta diaria y racha laboral: Los fines de semana nunca rompen tu racha.
• Modo oscuro relajante, sonidos zen, háptica y Modo gafas. 100 % gratis.

CÓMO FUNCIONA
1. Lee la pregunta durante la cuenta atrás.
2. Enfoca 2+ metros fuera del iPhone: IZQUIERDA = NO, DERECHA = SÍ.
3. Recibe respuesta instantánea con una breve explicación.

PRIVACIDAD
TrueDepth (iPhone con Face ID) solo detecta la dirección de la mirada en tiempo real en la memoria RAM. Cero grabaciones, cero envío de datos.

AVISO
iLoveEyes es una app de bienestar para pausas visuales. No es un dispositivo médico ni diagnostica, trata ni previene enfermedades oculares.

---

### French (`fr-FR`)
Offrez à vos yeux une pause de 2 minutes loin de l'écran — sans toucher votre iPhone.
Répondez à un quiz Oui/Non en regardant à 2+ mètres au-delà du téléphone (Gauche = NON, Droite = OUI).
Traitement 100 % sur l'appareil. Aucune vidéo n'est enregistrée, stockée ou envoyée.

• Détente visuelle au loin : Regarder au-delà de l'écran relâche la tension oculaire.
• Culture générale stimulante : Plus de 2 100 questions (Science, Histoire, Nature, Géographie, Maths en option) avec explications concises.
• Rappels intelligents + Snooze : Horaires de travail (Lun–Ven), intervalles (20 / 45 / 60 min) et report depuis l'écran verrouillé.
• Objectif quotidien & série semaine : Les week-ends ne cassent jamais votre série.
• Interface sombre apaisante, sons zen, haptique et Mode lunettes. 100 % gratuit.

COMMENT ÇA MARCHE
1. Lisez la question pendant le compte à rebours.
2. Fixez un point à 2+ mètres hors écran : GAUCHE = NON, DROITE = OUI.
3. Découvrez la réponse avec une explication en une phrase.

CONFIDENTIALITÉ
La caméra TrueDepth (iPhone avec Face ID) détecte uniquement la direction du regard en temps réel en mémoire vive. Aucune image ni donnée faciale n'est enregistrée ou partagée.

AVERTISSEMENT
iLoveEyes est une application de bien-être pour encourager les pauses d'écran. Ce n'est pas un dispositif médical et elle ne diagnostique ni ne traite aucune pathologie oculaire.

---

### Italian (`it`)
Concedi ai tuoi occhi una pausa di 2 minuti dal monitor — senza toccare lo schermo.
Rispondi a quiz Sì/No mettendo a fuoco 2+ metri oltre il tuo iPhone (Sinistra = NO, Destra = SÌ).
Elaborazione 100% sul dispositivo. Nessun video viene mai registrato o inviato.

• Relax visivo a distanza: Guardare oltre lo schermo scioglie la tensione oculare.
• Quiz intelligenti: Oltre 2.100 domande (Scienza, Storia, Natura, Geografia e Matematica opzionale) con brevi spiegazioni.
• Promemoria + Snooze: Orario lavorativo (Lun–Ven), intervalli (20 / 45 / 60 min) e rinvio rapido dalla schermata di blocco.
• Obiettivo giornaliero e serie lavorativa: I weekend non interrompono mai la tua serie.
• Interfaccia scura riposante, suoni zen, aptica e Modalità occhiali. 100% gratis.

PRIVACY E AVVISO
TrueDepth (iPhone con Face ID) rileva solo la direzione dello sguardo in tempo reale in RAM, senza salvare o inviare dati. iLoveEyes è un'app di benessere per pause dallo schermo, non un dispositivo medico.

---

### Portuguese (`pt-BR`)
Faça uma pausa visual de 2 minutos longe do monitor — sem tocar na tela.
Responda a um quiz Sim/Não focando 2+ metros além do seu iPhone (Esquerda = NÃO, Direita = SIM).
Processamento 100% no dispositivo. Nenhum vídeo é gravado, salvo ou enviado.

• Alívio visual à distância: Olhar além da tela relaxa os músculos oculares cansados.
• Curiosidades inteligentes: Mais de 2.100 perguntas (Ciência, História, Natureza, Geografia e Matemática opcional) com explicações diretas.
• Lembretes + Snooze: Horário comercial (Seg–Sex), intervalos (20 / 45 / 60 min) e soneca direto da tela bloqueada.
• Meta diária e sequência útil: Finais de semana nunca quebram sua sequência.
• Tema escuro suave, sons zen, vibração tátil e Modo óculos. 100% gratuito.

PRIVACIDADE E AVISO
O TrueDepth (iPhone com Face ID) detecta apenas a direção do olhar em tempo real na RAM, sem gravar ou compartilhar dados. O iLoveEyes é um app de bem-estar para pausas de tela, não um dispositivo médico.

---

### Polish (`pl`)
Zrób 2-minutową przerwę dla oczu od monitora — całkowicie bez dotykania ekranu.
Odpowiadaj na mądry quiz Tak/Nie, patrząc 2+ metry poza krawędź iPhone'a (Lewo = NIE, Prawo = TAK).
100% przetwarzania na urządzeniu. Żadne wideo nie jest zapisywane ani wysyłane.

• Rozluźnienie wzroku w oddali: Patrzenie daleko za telefon daje oczom prawdziwy odpoczynek od monitora.
• Ciekawostki z efektem „aha”: Ponad 2100 pytań (Nauka, Historia, Przyroda, Geografia, opcjonalna Matematyka) z krótkimi wyjaśnieniami.
• Przypomnienia + Drzemka: Godziny pracy (Pn–Pt), interwały (20 / 45 / 60 min) i drzemka z ekranu blokady.
• Dzienny cel i seria robocza: Weekendy nigdy nie przerywają serii.
• Ciemny, łagodny motyw, dźwięki zen, haptyka i Tryb okularów. 100% za darmo.

PRYWATNOŚĆ I ZASTRZEŻENIE
TrueDepth (iPhone z Face ID) wykrywa jedynie kierunek wzroku w pamięci RAM w czasie rzeczywistym — bez zapisu i udostępniania. iLoveEyes to aplikacja wellness, nie wyrób medyczny.

---

### Japanese (`ja`)
モニターから離れる2分間の目の休憩 — 画面に触れずに楽しめます。
iPhoneの端から2m以上遠くを見て回答するスマートな「はい／いいえ」クイズ（左＝いいえ、右＝はい）。
100% 端末内で処理。映像の録画・保存・送信は一切行いません。

• 遠くを見る目のリフレッシュ：画面から目を離し遠くにピントを合わせることで目の緊張をほぐします。
• 知的好奇心クイズ：科学・歴史・自然・地理（任意で計算）の2,100問以上、1行解説付き。
• 休憩リマインダー＆スヌーズ：平日・勤務時間・間隔（20/45/60分）を設定し、ロック画面から1タップでスヌーズ。
• 毎日の目標と平日ストリーク：週末に休んでも記録は途切れません。
• 目にやさしいダークUI、禅サウンド、触覚、メガネモード対応。完全無料。

プライバシー・免責事項
Face ID対応iPhoneのTrueDepthカメラはRAM上でリアルタイムに視線方向のみを検出し、映像や顔データは一切保存・共有しません。本アプリは健康習慣を支援するウェルネスアプリであり、医療機器ではありません。

---

### Korean (`ko`)
모니터에서 잠시 벗어나는 2분 눈 휴식 — 화면을 터치하지 않고 즐기세요.
iPhone 너머 2m 이상 멀리 바라보며 답하는 스마트 예/아니오 퀴즈(왼쪽 = 아니오, 오른쪽 = 예).
100% 기기 내 처리. 영상은 절대 녹화, 저장 또는 전송되지 않습니다.

• 원거리 시선 스트레칭: 화면 너머 먼 곳을 바라보며 긴장된 눈 근육을 풀어줍니다.
• 지적 호기심 퀴즈: 과학, 역사, 자연, 지리(선택 수학) 2,100+ 문제와 한 줄 해설.
• 스마트 알림 & 스누즈: 평일 업무 시간과 간격(20/45/60분) 설정, 잠금 화면에서 바로 미루기.
• 일일 목표 & 평일 연속 기록: 주말에는 쉬어도 기록이 끊기지 않습니다.
• 편안한 다크 UI, 젠 사운드, 햅틱, 안경 모드 지원. 100% 무료.

개인정보 및 안내
Face ID 지원 iPhone의 TrueDepth 카메라는 RAM에서 실시간 시선 방향만 감지하며 어떠한 영상이나 얼굴 데이터도 저장·공유하지 않습니다. 본 앱은 일반 웰니스 앱이며 의료 기기가 아닙니다.

---

### Arabic (`ar-SA`)
امنح عينيك استراحة لمدة دقيقتين بعيداً عن الشاشة — دون لمس الهاتف.
أجب عن أسئلة ذكية بـ نعم/لا عبر النظر لمسافة تزيد عن مترين خارج حافة iPhone (يسار = لا، يمين = نعم).
معالجة 100% على جهازك. لا يتم تسجيل أو حفظ أو إرسال أي فيديو أبداً.

• إراحة العين بالنظر للبعيد: التركيز خارج الشاشة يخفف إجهاد العمل الطويل أمام الحاسوب.
• أكثر من 2,100 سؤال شيّق في العلوم والتاريخ والطبيعة والجغرافيا مع شروحات مختصرة.
• تذكيرات ذكية مع ميزة الغفوة (Snooze) مباشرة من شاشة القفل خلال ساعات العمل.
• هدف يومي وسلسلة أيام عمل لا تنقطع في عطلة نهاية الأسبوع.
• واجهة داكنة مريحة للعين، أصوات هادئة، ووضع النظارات. مجاني 100%.

الخصوصية وإخلاء المسؤولية
تستخدم كاميرا TrueDepth (أجهزة iPhone بـ Face ID) فقط لاكتشاف اتجاه النظر في الذاكرة المؤقتة RAM دون أي حفظ أو مشاركة. التطبيق مخصص للعافية العامة وليس جهازاً طبياً.
