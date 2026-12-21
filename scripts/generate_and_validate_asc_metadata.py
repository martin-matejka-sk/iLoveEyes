#!/usr/bin/env python3
"""Generate and validate App Store Connect metadata for all 13 iLoveReset locales."""

from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parent.parent
OUT_DIR = ROOT / "docs" / "asc" / "metadata"

SUPPORT_URL = "https://martin-matejka-sk.github.io/iLoveEyes/support.html"
MARKETING_URL = "https://martin-matejka-sk.github.io/iLoveEyes/"
PRIVACY_URL = "https://martin-matejka-sk.github.io/iLoveEyes/privacy-policy.html"

LIMITS = {
    "name.txt": 30,
    "subtitle.txt": 30,
    "keywords.txt": 100,
    "promotional_text.txt": 170,
    "description.txt": 4000,
    "release_notes.txt": 4000,
}

LOCALES = {
    "en-US": {
        "name": "iLoveReset",
        "subtitle": "Eye, Neck & Back Micro-Breaks",
        "keywords": "stretch,posture,desk,strain,gaze,spine,trivia,quiz,work,office,focus,relax,yoga,pomodoro,fatigue,20",
        "promotional_text": "Formerly iLoveEyes — now a complete 2-minute desk reset! Answer hands-free Yes/No trivia with your eyes, neck stretches, or torso side bends. 100% on-device.",
        "description": """Give your eyes, neck, and back a 2-minute hands-free reset — without touching your screen.
iLoveReset (formerly iLoveEyes) turns healthy desk breaks into a smart, engaging Yes/No trivia micro-session powered by your iPhone's front TrueDepth camera.

Staring at a monitor all day locks your eye muscles, stiffens your neck, and tightens your spine. Instead of doomscrolling on your break, pick a 2-minute mode and move naturally while answering curiosity-gap questions:

4 GUIDED BREAK MODES
• Eyes: Focus 2+ meters past the edge of your iPhone (Left = NO, Right = YES) while keeping your head steady to relax close-up eye strain.
• Neck: Gently tilt your ear toward your shoulder OR turn your head left/right and hold 2 seconds — both neck movements are detected automatically.
• Back: Keep your phone steady in front of you, lean your whole upper body left/right, and hold 2 seconds for a seated spinal side stretch.
• Mix: One complete top-down desk break (Eyes → Neck → Back) with clear transition cues and balanced left/right stretching.

BUILT FOR REAL WORKDAYS
• Hold-to-Stretch Mechanic: Smooth 2-second hold ring with soft zen chimes and haptics so you stretch safely without rushing — even when looking away during head turns.
• Smart 50/50 Side Balance: Stretch rounds quietly balance Left (NO) and Right (YES) answers so both sides of your neck and spine get equal relief.
• 1,400+ Curiosity Trivia Questions: Science, History, Nature, Geography, Body & Myths, and optional Mental Math across 13 languages, complete with crisp 1-sentence explanations.
• Workday Reminders & One-Tap Snooze: Schedule work hours (Mon–Fri) and intervals (20 / 45 / 60 min) with instant Lock Screen Snooze (+10 / +30 min).
• Stress-Free Workday Streak: Track your daily reset goal without weekends ever breaking your streak.
• 100% Free: No subscriptions, no accounts, no ads.

PRIVACY BY DESIGN (100% ON-DEVICE)
iLoveReset uses Apple's ARKit and the front TrueDepth camera (Face ID iPhones) solely in volatile memory (RAM) to detect gaze, head orientation, and torso lean in real time. Zero video, photos, face meshes, or biometric data are ever recorded, stored, or transmitted. App Privacy: Data Not Collected.

DISCLAIMER
iLoveReset is a general wellness and desk-break companion designed to encourage regular eye, neck, and back breaks from digital displays. It is not a medical device and does not diagnose, treat, cure, or prevent any medical condition.""",
        "release_notes": """iLoveEyes is now iLoveReset!

We expanded your 2-minute hands-free break beyond eyes so your whole upper body can recover from screen time:
• NEW Break Mode Switcher: Choose Eyes, Neck, Back, or Mix right from the Home screen.
• NEW Neck Stretch Mode: Tilt your ear toward your shoulder OR gently turn your head left/right — both movements are detected automatically.
• NEW Back Side-Bend Mode: Seated torso side stretches with relaxed posture calibration.
• NEW Mix Mode (Eyes → Neck → Back): One complete 2-minute desk reset with big visual block transitions.
• Hold-to-Stretch & Smart 50/50 Balance: Smooth 2-second hold confirmation with audio/haptic cues and balanced left/right stretches.
• Updated animated in-app guide covering Eyes, Neck, and Back, plus a reliability fix for opening breaks directly from iOS notifications.
• All your existing settings, calibration, and Workday Streak stay intact!""",
    },
    "sk": {
        "name": "iLoveReset",
        "subtitle": "Oči, krk a chrbát za 2 min",
        "keywords": "strečing,pauza,kvíz,zrak,chrbtica,počítač,práca,únava,cviky,držanie,tela,kancelária,oddych,hlava",
        "promotional_text": "Predtým iLoveEyes — teraz kompletný 2-minútový reset pri stole! Odpovedaj na kvíz pohľadom očí, strečingom krku alebo úklonom chrbta. 100 % priamo v iPhone.",
        "description": """Dopraj očiam, krku a chrbtu 2-minútový hands-free reset od monitora — úplne bez dotyku displeja.
iLoveReset (predtým iLoveEyes) premieňa zdravú pracovnú prestávku na chytrý Áno/Nie kvíz ovládaný prednou TrueDepth kamerou iPhonu.

Celodenné sedenie pri obrazovke unavuje oči, stuhne z neho šija a trpí chrbtica. Namiesto bezcieľneho scrollovania si vyber jeden zo 4 režimov a rozhýb sa pri zaujímavých otázkach:

4 REŽIMY MIKRO-PAUZY
• Oči: Zaostri 2+ metre mimo okraj iPhonu (Vľavo = NIE, Vpravo = ÁNO) s nehybnou hlavou a uvoľni zaostrovacie svaly.
• Krk: Nakloň ucho k ramenu ALEBO plynulo otoč hlavu do strany a podrž 2 sekundy — kamera rozpozná oba pohyby automaticky.
• Chrbát: Polož telefón pred seba, nakloň celý trup v sede doľava/doprava a podrž 2 sekundy pre bočný strečing chrbtice.
• Mix: Kompletný 2-minútový reset zhora nadol (Oči → Krk → Chrbát) v jednom sedení s výrazným prechodom medzi partiami.

NAVRHNUTÉ PRE PRACOVNÝ DEŇ
• Hold-to-Stretch: Plynulý 2-sekundový prstenec výdrže s jemným zen zvukom a haptikou — vieš, kedy si v správnej polohe, aj keď otočíš hlavu nabok.
• Chytré 50/50 vyváženie strán: V strečingových kolách aplikácia vyvažuje ľavú a pravú stranu, aby si telo pretiahol rovnomerne.
• Vyše 1 400 zvedavostných otázok: Veda, História, Príroda, Geografia, Telo a mýty a voliteľná Matematika v 13 jazykoch s krátkym vysvetlením.
• Pripomienky a Snooze na 1 klik: Nastav si pracovný čas (Po–Pi), interval (20 / 45 / 60 min) a odlož pauzu priamo zo zamknutej obrazovky.
• Pracovná séria bez stresu: Všetky režimy sa rátajú do denného cieľa a víkendy tvoju sériu nerozbijú.
• 100 % zadarmo: Bez predplatného, bez registrácie, bez reklám.

SÚKROMIE NA PRVOM MIESTE (100 % V ZARIADENÍ)
iLoveReset využíva ARKit a prednú TrueDepth kameru (iPhony s Face ID) výhradne v operačnej pamäti (RAM) na okamžité rozpoznanie pohľadu, polohy hlavy a úklonu trupu. Žiadne video, fotky ani tvárové dáta sa nikdy neukladajú ani nikam neodosielajú.

UPOZORNENIE
iLoveReset je wellness spoločník na podporu pravidelných prestávok od monitora. Nie je zdravotníckou pomôckou a neslúži na diagnostiku, liečbu ani prevenciu ochorení.""",
        "release_notes": """iLoveEyes je po novom iLoveReset!

Rozšírili sme 2-minútovú hands-free pauzu z očí na celú hornú časť tela:
• NOVÝ prepínač režimov priamo na úvodnej obrazovke: Oči, Krk, Chrbát alebo Mix.
• NOVÝ režim Krk: Nakloň ucho k ramenu ALEBO plynulo otoč hlavu do strany — oba pohyby fungujú automaticky.
• NOVÝ režim Chrbát: Bočný strečing trupu v sede s prispôsobenou kalibráciou držania tela.
• NOVÝ režim Mix (Oči → Krk → Chrbát): Kompletný 2-minútový reset s výraznými prechodovými kartami medzi partiami.
• Hold-to-Stretch & 50/50 vyváženie strán: Plynulá 2-sekundová výdrž so zvukovo-haptickým potvrdením a rovnomerným natiahnutím oboch strán.
• Doplnený animovaný návod (?) pre Oči, Krk aj Chrbát a oprava otvárania aplikácie po kliknutí na iOS notifikáciu.
• Všetky doterajšie nastavenia, kalibrácia aj Pracovná séria zostávajú zachované!""",
    },
    "cs": {
        "name": "iLoveReset",
        "subtitle": "Oči, krk a záda za 2 min",
        "keywords": "strečink,pauza,kvíz,zrak,páteř,počítač,práce,únava,cviky,držení,těla,kancelář,odpočinek,hlava",
        "promotional_text": "Dříve iLoveEyes — nyní kompletní 2minutový reset u stolu! Odpovídej na kvíz pohledem očí, protažením krku nebo úklonem zad. 100 % přímo v iPhonu.",
        "description": """Dopřej očím, krku a zádům 2minutový hands-free reset od monitoru — úplně bez dotyku displeje.
iLoveReset (dříve iLoveEyes) proměňuje zdravou pracovní přestávku v chytrý Ano/Ne kvíz ovládaný přední TrueDepth kamerou iPhonu.

Celodenní sezení u obrazovky unavuje oči, zatuhne z něj šíje a trpí páteř. Místo bezcílného scrollování si vyber jeden ze 4 režimů a rozhýbej se u zajímavých otázek:

4 REŽIMY MIKROPAUZY
• Oči: Zaostři 2+ metry mimo okraj iPhonu (Vlevo = NE, Vpravo = ANO) s nehybnou hlavou a uvolni zaostřovací svaly.
• Krk: Nakloň ucho k rameni NEBO plynule otoč hlavu do strany a podrž 2 sekundy — kamera rozpozná oba pohyby automaticky.
• Záda: Polož telefon před sebe, nakloň celý trup vsedě doleva/doprava a podrž 2 sekundy pro boční protažení páteře.
• Mix: Kompletní 2minutový reset shora dolů (Oči → Krk → Záda) v jednom sezení s jasným přechodem mezi partiemi.

NAVRŽENO PRO PRACOVNÍ DEN
• Hold-to-Stretch: Plynulý 2sekundový prstenec výdrže s jemným zen zvukem a haptikou — víš, kdy jsi ve správné poloze, i když otočíš hlavu na stranu.
• Chytré 50/50 vyvážení stran: V protahovacích kolech aplikace vyvažuje levou a pravou stranu, aby se tělo protáhlo rovnoměrně.
• Přes 1 400 zvídavých otázek: Věda, Historie, Příroda, Zeměpis, Tělo a mýty a volitelná Matematika ve 13 jazycích s krátkým vysvětlením.
• Připomínky a Snooze na 1 klik: Nastav si pracovní dobu (Po–Pá), interval (20 / 45 / 60 min) a odlož pauzu přímo ze zamčené obrazovky.
• Pracovní série bez stresu: Všechny režimy se počítají do denního cíle a víkendy tvou sérii nerozbijí.
• 100 % zdarma: Bez předplatného, bez registrace, bez reklam.

SOUKROMÍ NA PRVNÍM MÍSTĚ (100 % V ZAŘÍZENÍ)
iLoveReset využívá ARKit a přední TrueDepth kameru (iPhony s Face ID) výhradně v operační paměti (RAM) pro okamžité rozpoznání pohledu, polohy hlavy a úklonu trupu. Žádné video, fotky ani obličejová data se nikdy neukládají ani nikam neodesílají.

UPOZORNĚNÍ
iLoveReset je wellness společník pro podporu pravidelných přestávek od monitoru. Není zdravotnickým prostředkem a neslouží k diagnostice, léčbě ani prevenci onemocnění.""",
        "release_notes": """iLoveEyes je nově iLoveReset!

Rozšířili jsme 2minutovou hands-free pauzu z očí na celou horní část těla:
• NOVÝ přepínač režimů přímo na úvodní obrazovce: Oči, Krk, Záda nebo Mix.
• NOVÝ režim Krk: Nakloň ucho k rameni NEBO plynule otoč hlavu do strany — oba pohyby fungují automaticky.
• NOVÝ režim Záda: Boční protažení trupu vsedě s přizpůsobenou kalibrací držení těla.
• NOVÝ režim Mix (Oči → Krk → Záda): Kompletní 2minutový reset s výraznými přechodovými kartami.
• Hold-to-Stretch & 50/50 vyvážení stran: Plynulá 2sekundová výdrž se zvukově-haptickým potvrzením.
• Doplněný animovaný návod (?) pro Oči, Krk i Záda a oprava otevírání aplikace po klepnutí na iOS notifikaci.
• Všechna dosavadní nastavení, kalibrace i Pracovní série zůstávají zachovány!""",
    },
    "de-DE": {
        "name": "iLoveReset",
        "subtitle": "Augen, Nacken & Rücken Pause",
        "keywords": "dehnen,haltung,büro,quiz,blick,wirbelsäule,arbeit,fokus,entspannung,yoga,pomodoro,müdigkeit,20",
        "promotional_text": "Früher iLoveEyes — jetzt der komplette 2-Minuten-Desk-Reset! Beantworte Ja/Nein-Quiz freihändig mit Blick, Nackendehnung oder Rumpfneigung. 100 % auf dem Gerät.",
        "description": """Gönn deinen Augen, deinem Nacken und deinem Rücken einen 2-minütigen freihändigen Reset — ganz ohne Berührung des Bildschirms.
iLoveReset (ehemals iLoveEyes) macht aus gesunden Bildschirmpausen ein smartes Ja/Nein-Wissensquiz über die TrueDepth-Frontkamera deines iPhones.

Langes Starren auf den Monitor ermüdet die Augenmuskeln, verspannt den Nacken und belastet die Wirbelsäule. Statt in der Pause endlos zu scrollen, wähle einen von 4 Modi und bewege dich natürlich:

4 GEFÜHRTE PAUSENMODI
• Augen: Fokussiere 2+ Meter am iPhone vorbei (Links = NEIN, Rechts = JA), während dein Kopf ruhig bleibt, um Nahstress zu lösen.
• Nacken: Neige sanft dein Ohr zur Schulter ODER drehe den Kopf nach links/rechts und halte 2 Sekunden — beide Bewegungen werden automatisch erkannt.
• Rücken: Halte das iPhone ruhig vor dir, neige den gesamten Oberkörper im Sitzen nach links/rechts und halte 2 Sekunden für eine seitliche Rückendehnung.
• Mix: Ein kompletter 2-Minuten-Reset von oben nach unten (Augen → Nacken → Rücken) mit klaren Übergängen.

FÜR ECHTE ARBEITSTAGE GEMACHT
• Hold-to-Stretch: Ruhiger 2-Sekunden-Haltering mit sanftem Zen-Ton und Haptik — du weißt genau, wann die Dehnung zählt, selbst beim Wegschauen.
• Smartes 50/50-Seiten-Gleichgewicht: Dehnrunden balancieren Links (NEIN) und Rechts (JA) aus, damit beide Seiten gleichmäßig entlastet werden.
• Über 1.400 Wissensfragen: Wissenschaft, Geschichte, Natur, Geografie, Körper & Mythen sowie optional Kopfrechnen in 13 Sprachen mit kurzer Erklärung.
• Erinnerungen & 1-Tap-Snooze: Arbeitszeiten (Mo–Fr) und Intervalle (20 / 45 / 60 Min) mit sofortigem Sperrbildschirm-Snooze (+10 / +30 Min).
• Stressfreier Arbeitstage-Streak: Wochenenden unterbrechen deinen Streak niemals.
• 100 % kostenlos: Keine Abos, keine Konten, keine Werbung.

DATENSCHUTZ AB WERK (100 % ON-DEVICE)
iLoveReset nutzt Apple ARKit und die TrueDepth-Frontkamera (Face ID iPhones) ausschließlich im Arbeitsspeicher (RAM) zur Echtzeit-Erkennung von Blick, Kopf- und Oberkörperbewegung. Es werden niemals Videos, Fotos oder Gesichtsdaten gespeichert oder übertragen.

HINWEIS
iLoveReset ist ein allgemeiner Wellness-Begleiter für regelmäßige Bildschirmpausen. Es ist kein Medizinprodukt und dient weder der Diagnose noch der Behandlung oder Vorbeugung von Krankheiten.""",
        "release_notes": """iLoveEyes heißt jetzt iLoveReset!

Wir haben deine 2-minütige freihändige Pause von den Augen auf den gesamten Oberkörper erweitert:
• NEUER Modus-Wechsler direkt auf dem Startbildschirm: Augen, Nacken, Rücken oder Mix.
• NEUER Nacken-Modus: Neige das Ohr zur Schulter ODER drehe den Kopf sanft nach links/rechts — beides wird automatisch erkannt.
• NEUER Rücken-Modus: Seitliche Oberkörperdehnung im Sitzen mit angepasster Haltungskalibrierung.
• NEUER Mix-Modus (Augen → Nacken → Rücken): Ein kompletter 2-Minuten-Reset mit deutlichen Übergangskarten.
• Hold-to-Stretch & 50/50-Balance: 2-Sekunden-Bestätigung mit Klang/Haptik und ausgewogener Dehnung beider Seiten.
• Aktualisierte animierte Anleitung (?) für Augen, Nacken und Rücken sowie Fix für das direkte Öffnen aus iOS-Mitteilungen.
• Alle bestehenden Einstellungen, Kalibrierung und dein Streak bleiben vollständig erhalten!""",
    },
    "es-ES": {
        "name": "iLoveReset",
        "subtitle": "Ojos, cuello y espalda en 2m",
        "keywords": "estirar,postura,escritorio,vista,columna,trivia,quiz,trabajo,oficina,relax,yoga,pomodoro,fatiga",
        "promotional_text": "Antes iLoveEyes — ¡ahora un reset completo de 2 minutos! Responde trivia Sí/No sin manos con tu mirada, estiramientos de cuello o inclinación de espalda.",
        "description": """Regala a tus ojos, cuello y espalda un reset de 2 minutos sin tocar la pantalla.
iLoveReset (antes iLoveEyes) convierte tus pausas saludables frente al ordenador en un ágil quiz de Sí/No controlado por la cámara frontal TrueDepth de tu iPhone.

Mirar la pantalla todo el día cansa la vista, tensa el cuello y sobrecarga la espalda. En lugar de hacer scroll sin fin en tu descanso, elige un modo de 2 minutos y muévete de forma natural:

4 MODOS DE PAUSA GUIADA
• Ojos: Enfoca a más de 2 metros más allá del borde del iPhone (Izquierda = NO, Derecha = SÍ) manteniendo la cabeza quieta para relajar la fatiga visual.
• Cuello: Inclina suavemente la oreja hacia el hombro O gira la cabeza a izquierda/derecha y mantén 2 segundos — ambos movimientos se detectan automáticamente.
• Espalda: Deja el teléfono firme frente a ti, inclina todo el torso sentado hacia izquierda/derecha y mantén 2 segundos para estirar la columna.
• Mix: Un reset completo de arriba abajo (Ojos → Cuello → Espalda) con avisos claros de transición.

DISEÑADO PARA JORNADAS REALES
• Mecánica Hold-to-Stretch: Anillo de retención de 2 segundos con sonido zen y háptica suave para estirar sin prisas, incluso al girar la cabeza.
• Equilibrio inteligente 50/50: Las rondas de estiramiento equilibran izquierda (NO) y derecha (SÍ) para aliviar ambos lados por igual.
• Más de 1.400 preguntas curiosas: Ciencia, Historia, Naturaleza, Geografía, Cuerpo y mitos, y Cálculo opcional en 13 idiomas con explicación breve.
• Recordatorios y Snooze en 1 toque: Programa tu horario laboral (Lun–Vie) e intervalos (20 / 45 / 60 min) con Snooze desde la pantalla bloqueada.
• Racha laboral sin estrés: Los fines de semana nunca rompen tu racha.
• 100 % gratis: Sin suscripciones, sin cuentas, sin anuncios.

PRIVACIDAD TOTAL (100 % EN EL DISPOSITIVO)
iLoveReset usa Apple ARKit y la cámara TrueDepth (iPhone con Face ID) solo en memoria RAM en tiempo real. Nunca se graban, almacenan ni envían vídeos, fotos ni datos faciales.

AVISO
iLoveReset es una app de bienestar general para fomentar pausas regulares frente a pantallas. No es un dispositivo médico ni diagnostica, trata o previene enfermedades.""",
        "release_notes": """¡iLoveEyes ahora es iLoveReset!

Ampliamos tu pausa de 2 minutos sin manos más allá de los ojos para aliviar toda la parte superior del cuerpo:
• NUEVO selector de modos en la pantalla principal: Ojos, Cuello, Espalda o Mix.
• NUEVO modo Cuello: Inclina la oreja al hombro O gira la cabeza a izquierda/derecha — ambos se detectan automáticamente.
• NUEVO modo Espalda: Estiramiento lateral de torso sentado con calibración de postura.
• NUEVO modo Mix (Ojos → Cuello → Espalda): Reset completo de 2 minutos con transiciones visuales claras.
• Hold-to-Stretch y equilibrio 50/50: Confirmación suave de 2 segundos con sonido/háptica y estiramiento equilibrado.
• Guía animada (?) actualizada para Ojos, Cuello y Espalda, además de corrección al abrir desde notificaciones de iOS.
• ¡Todos tus ajustes, calibración y racha laboral se conservan intactos!""",
    },
    "fr-FR": {
        "name": "iLoveReset",
        "subtitle": "Pauses yeux, cou et dos 2 min",
        "keywords": "étirement,posture,bureau,fatigue,regard,colonne,quiz,travail,détente,yoga,pomodoro,écran,pause",
        "promotional_text": "Anciennement iLoveEyes — désormais un reset complet de 2 min ! Répondez à des quiz Oui/Non mains libres avec le regard, le cou ou le dos. 100 % sur l'appareil.",
        "description": """Offrez à vos yeux, votre cou et votre dos un reset de 2 minutes — sans jamais toucher l'écran.
iLoveReset (anciennement iLoveEyes) transforme vos pauses écran en un quiz Oui/Non mains libres propulsé par la caméra frontale TrueDepth de votre iPhone.

Fixer un écran toute la journée fatigue les yeux, raidit la nuque et tend le dos. Plutôt que de scroller pendant votre pause, choisissez un mode de 2 minutes et bougez naturellement :

4 MODES DE PAUSE GUIDÉE
• Yeux : Regardez à 2+ mètres au-delà du bord de l'iPhone (Gauche = NON, Droite = OUI) en gardant la tête fixe pour relâcher la fatigue visuelle.
• Cou : Inclinez doucement l'oreille vers l'épaule OU tournez la tête à gauche/droite et maintenez 2 secondes — les deux mouvements sont détectés automatiquement.
• Dos : Gardez le téléphone stable devant vous, penchez tout le buste assis à gauche/droite et maintenez 2 secondes pour un étirement latéral du dos.
• Mix : Un reset complet de haut en bas (Yeux → Cou → Dos) avec des transitions visuelles claires.

CONÇU POUR VOS JOURNÉES DE TRAVAIL
• Hold-to-Stretch : Anneau fluide de 2 secondes avec son zen et retour haptique pour s'étirer sans se presser, même en détournant le regard.
• Équilibre intelligent 50/50 : Les sessions d'étirement équilibrent gauche (NON) et droite (OUI) pour soulager les deux côtés.
• Plus de 1 400 questions de culture : Sciences, Histoire, Nature, Géographie, Corps & mythes et Calcul optionnel en 13 langues avec explication courte.
• Rappels et Snooze en 1 geste : Planifiez vos horaires (Lun–Ven) et intervalles (20 / 45 / 60 min) avec Snooze depuis l'écran verrouillé.
• Série de jours ouvrés sans stress : Les week-ends ne cassent jamais votre série.
• 100 % gratuit : Sans abonnement, sans compte, sans publicité.

CONFIDENTIALITÉ PAR CONCEPTION (100 % LOCAL)
iLoveReset utilise Apple ARKit et la caméra TrueDepth (iPhone avec Face ID) uniquement en mémoire vive (RAM) en temps réel. Aucune vidéo, photo ni donnée faciale n'est jamais enregistrée ou transmise.

AVERTISSEMENT
iLoveReset est un compagnon de bien-être conçu pour encourager des pauses régulières devant les écrans. Ce n'est pas un dispositif médical.""",
        "release_notes": """iLoveEyes devient iLoveReset !

Nous avons étendu votre pause mains libres de 2 minutes au-delà des yeux pour soulager tout le haut du corps :
• NOUVEAU sélecteur de mode sur l'écran d'accueil : Yeux, Cou, Dos ou Mix.
• NOUVEAU mode Cou : Inclinez l'oreille vers l'épaule OU tournez la tête à gauche/droite — les deux mouvements sont reconnus automatiquement.
• NOUVEAU mode Dos : Étirement latéral du buste assis avec calibration de posture.
• NOUVEAU mode Mix (Yeux → Cou → Dos) : Reset complet de 2 minutes avec cartes de transition claires.
• Hold-to-Stretch & équilibre 50/50 : Maintien de 2 secondes avec repères audio/haptiques et étirements équilibrés.
• Guide animé (?) mis à jour pour Yeux, Cou et Dos, plus correctif d'ouverture depuis les notifications iOS.
• Tous vos réglages, votre calibration et votre série restent intacts !""",
    },
    "it": {
        "name": "iLoveReset",
        "subtitle": "Pause occhi, collo e schiena",
        "keywords": "stretching,postura,scrivania,vista,colonna,quiz,lavoro,ufficio,relax,yoga,pomodoro,fatica,20",
        "promotional_text": "Ex iLoveEyes — ora un reset completo di 2 minuti! Rispondi ai quiz Sì/No senza mani con lo sguardo, lo stretching del collo o l'inclinazione della schiena.",
        "description": """Regala a occhi, collo e schiena un reset di 2 minuti senza toccare lo schermo.
iLoveReset (ex iLoveEyes) trasforma le pause dal monitor in un quiz Sì/No hands-free guidato dalla fotocamera frontale TrueDepth del tuo iPhone.

Fissare uno schermo tutto il giorno affatica la vista, irrigidisce il collo e appesantisce la schiena. Invece di fare scrolling durante la pausa, scegli una modalità da 2 minuti e muoviti in modo naturale:

4 MODALITÀ DI PAUSA GUIDATA
• Occhi: Metti a fuoco a 2+ metri oltre il bordo dell'iPhone (Sinistra = NO, Destra = SÌ) tenendo la testa ferma per rilassare gli occhi.
• Collo: Inclina dolcemente l'orecchio verso la spalla OPPURE ruota la testa a sinistra/destra e mantieni per 2 secondi — entrambi i movimenti sono rilevati automaticamente.
• Schiena: Tieni il telefono fermo davanti a te, inclina tutto il busto da seduto a sinistra/destra e mantieni per 2 secondi.
• Mix: Un reset completo dall'alto in basso (Occhi → Collo → Schiena) con chiare transizioni tra i blocchi.

PENSATO PER LA GIORNATA LAVORATIVA
• Hold-to-Stretch: Anello fluido da 2 secondi con suono zen e feedback aptico per allungarti con calma, anche quando volti lo sguardo.
• Bilanciamento 50/50: Le sessioni di stretching bilanciano sinistra (NO) e destra (SÌ) per dare sollievo a entrambi i lati.
• Oltre 1.400 domande curiose: Scienza, Storia, Natura, Geografia, Corpo e miti e Calcolo opzionale in 13 lingue con spiegazione breve.
• Promemoria e Snooze rapido: Imposta orario lavorativo (Lun–Ven) e intervalli (20 / 45 / 60 min) con Snooze dalla schermata di blocco.
• Serie lavorativa senza stress: I weekend non interrompono mai la tua serie.
• 100 % gratis: Nessun abbonamento, nessun account, nessuna pubblicità.

PRIVACY TOTALE (100 % SUL DISPOSITIVO)
iLoveReset usa Apple ARKit e la fotocamera TrueDepth (iPhone con Face ID) solo nella memoria RAM in tempo reale. Nessun video, foto o dato facciale viene mai salvato o inviato.

AVVISO
iLoveReset è un'app di benessere generale per favorire pause regolari dagli schermi. Non è un dispositivo medico.""",
        "release_notes": """iLoveEyes ora è iLoveReset!

Abbiamo ampliato la tua pausa hands-free di 2 minuti dagli occhi a tutta la parte superiore del corpo:
• NUOVO selettore modalità nella Home: Occhi, Collo, Schiena o Mix.
• NUOVA modalità Collo: Inclina l'orecchio verso la spalla OPPURE ruota la testa a sinistra/destra — rilevamento automatico di entrambi.
• NUOVA modalità Schiena: Stretching laterale del busto da seduto con calibrazione della postura.
• NUOVA modalità Mix (Occhi → Collo → Schiena): Reset completo di 2 minuti con schede di transizione chiare.
• Hold-to-Stretch & bilanciamento 50/50: Conferma di 2 secondi con audio/aptica e allungamento equilibrato.
• Guida animata (?) aggiornata per Occhi, Collo e Schiena e fix per l'apertura diretta dalle notifiche iOS.
• Tutte le tue impostazioni, calibrazione e serie restano intatte!""",
    },
    "pl": {
        "name": "iLoveReset",
        "subtitle": "Oczy, szyja i plecy w 2 min",
        "keywords": "rozciąganie,postawa,biurko,wzrok,kręgosłup,quiz,praca,biuro,relaks,joga,pomodoro,zmęczenie,przerwa",
        "promotional_text": "Dawniej iLoveEyes — teraz pełny 2-minutowy reset przy biurku! Odpowiadaj na quiz Tak/Nie wzrokiem, rozciąganiem szyi lub skłonem tułowia. 100% na urządzeniu.",
        "description": """Podaruj oczom, szyi i plecom 2-minutowy reset od monitora — bez dotykania ekranu.
iLoveReset (dawniej iLoveEyes) zamienia zdrową przerwę w pracy w inteligentny quiz Tak/Nie sterowany przednią kamerą TrueDepth w iPhonie.

Całodzienne patrzenie w ekran męczy wzrok, usztywnia kark i obciąża kręgosłup. Zamiast bezmyślnie scrollować w przerwie, wybierz jeden z 4 trybów i rozruszaj się przy ciekawych pytaniach:

4 TRYBY PRZERWY Z PRZEWODNIKIEM
• Oczy: Skieruj wzrok 2+ metry poza krawędź iPhone'a (Lewo = NIE, Prawo = TAK) przy nieruchomej głowie, aby rozluźnić mięśnie oczu.
• Szyja: Delikatnie przechyl ucho do barku LUB obróć głowę w lewo/prawo i przytrzymaj 2 sekundy — oba ruchy są wykrywane automatycznie.
• Plecy: Postaw telefon przed sobą, przechyl cały tułów na siedząco w lewo/prawo i przytrzymaj 2 sekundy, aby rozciągnąć kręgosłup.
• Mix: Kompletny 2-minutowy reset z góry na dół (Oczy → Szyja → Plecy) z wyraźnymi przejściami między partiami.

STWORZONE NA PRAWDZIWY DZIEŃ PRACY
• Hold-to-Stretch: Płynny 2-sekundowy pierścień z delikatnym dźwiękiem zen i haptyką — wiesz, kiedy pozycja jest zaliczona, nawet gdy odwracasz wzrok.
• Inteligentny balans 50/50: Rundy rozciągania równoważą lewą (NIE) i prawą (TAK) stronę, zapewniając równomierną ulgę.
• Ponad 1400 ciekawostek: Nauka, Historia, Przyroda, Geografia, Ciało i mity oraz opcjonalna Matematyka w 13 językach z krótkim wyjaśnieniem.
• Przypomnienia i drzemka 1 kliknięciem: Ustaw godziny pracy (Pn–Pt) i interwały (20 / 45 / 60 min) z drzemką na ekranie blokady.
• Bezstresowa seria robocza: Weekendy nigdy nie przerywają Twojej serii.
• 100% za darmo: Bez subskrypcji, bez konta, bez reklam.

PRYWATNOŚĆ OD PODSTAW (100% NA URZĄDZENIU)
iLoveReset korzysta z Apple ARKit i kamery TrueDepth (iPhone z Face ID) wyłącznie w pamięci RAM w czasie rzeczywistym. Żadne wideo, zdjęcia ani dane twarzy nigdy nie są zapisywane ani wysyłane.

ZASTRZEŻENIE
iLoveReset to aplikacja wellness wspierająca regularne przerwy od ekranu. Nie jest wyrobem medycznym.""",
        "release_notes": """iLoveEyes zmienia nazwę na iLoveReset!

Rozszerzyliśmy 2-minutową przerwę bez użycia rąk z oczu na całą górną część ciała:
• NOWY przełącznik trybów na ekranie głównym: Oczy, Szyja, Plecy lub Mix.
• NOWY tryb Szyja: Przechyl ucho do barku LUB obróć głowę w lewo/prawo — oba ruchy wykrywane automatycznie.
• NOWY tryb Plecy: Boczne rozciąganie tułowia na siedząco z kalibracją postawy.
• NOWY tryb Mix (Oczy → Szyja → Plecy): Pełny 2-minutowy reset z czytelnymi kartami przejścia.
• Hold-to-Stretch i balans 50/50: 2-sekundowe potwierdzenie dźwiękiem/haptyką i równomierne rozciąganie obu stron.
• Zaktualizowany animowany przewodnik (?) oraz poprawka otwierania aplikacji z powiadomień iOS.
• Wszystkie ustawienia, kalibracja i seria robocza pozostają zachowane!""",
    },
    "pt-BR": {
        "name": "iLoveReset",
        "subtitle": "Olhos, pescoço e costas em 2m",
        "keywords": "alongar,postura,mesa,vista,coluna,quiz,trabalho,escritório,relax,yoga,pomodoro,fadiga,pausa,20",
        "promotional_text": "Antigo iLoveEyes — agora um reset completo de 2 minutos! Responda quizzes Sim/Não sem mãos com o olhar, alongamento de pescoço ou inclinação das costas.",
        "description": """Dê aos seus olhos, pescoço e costas um reset de 2 minutos — sem tocar na tela.
iLoveReset (antigo iLoveEyes) transforma pausas saudáveis no trabalho em um quiz de Sim/Não sem usar as mãos, movido pela câmera frontal TrueDepth do seu iPhone.

Olhar para a tela o dia todo cansa a vista, enrijece o pescoço e tensiona a coluna. Em vez de rolar o feed na pausa, escolha um modo de 2 minutos e movimente-se naturalmente:

4 MODOS DE PAUSA GUIADA
• Olhos: Foque a 2+ metros além da borda do iPhone (Esquerda = NÃO, Direita = SIM) mantendo a cabeça parada para relaxar o cansaço visual.
• Pescoço: Incline suavemente a orelha em direção ao ombro OU vire a cabeça para esquerda/direita e segure 2 segundos — ambos os movimentos são detectados automaticamente.
• Costas: Mantenha o celular firme à sua frente, incline todo o tronco sentado para esquerda/direita e segure 2 segundos para alongar a coluna.
• Mix: Um reset completo de cima para baixo (Olhos → Pescoço → Costas) com transições visuais claras.

FEITO PARA DIAS REAIS DE TRABALHO
• Hold-to-Stretch: Anel suave de 2 segundos com som zen e háptica para alongar sem pressa, mesmo ao virar a cabeça.
• Equilíbrio inteligente 50/50: As rodadas de alongamento equilibram esquerda (NÃO) e direita (SIM) para aliviar ambos os lados igualmente.
• Mais de 1.400 perguntas curiosas: Ciência, História, Natureza, Geografia, Corpo e mitos e Cálculo opcional em 13 idiomas com explicação curta.
• Lembretes e Soneca em 1 toque: Configure seu expediente (Seg–Sex) e intervalos (20 / 45 / 60 min) com soneca na tela bloqueada.
• Sequência sem estresse: Os fins de semana nunca quebram sua sequência.
• 100% grátis: Sem assinaturas, sem contas, sem anúncios.

PRIVACIDADE TOTAL (100% NO DISPOSITIVO)
iLoveReset usa Apple ARKit e a câmera TrueDepth (iPhones com Face ID) apenas na memória RAM em tempo real. Nenhum vídeo, foto ou dado facial é gravado, armazenado ou enviado.

AVISO
iLoveReset é um companheiro de bem-estar para incentivar pausas regulares das telas. Não é um dispositivo médico.""",
        "release_notes": """iLoveEyes agora é iLoveReset!

Expandimos sua pausa de 2 minutos sem mãos dos olhos para toda a parte superior do corpo:
• NOVO seletor de modo na tela inicial: Olhos, Pescoço, Costas ou Mix.
• NOVO modo Pescoço: Incline a orelha ao ombro OU vire a cabeça para esquerda/direita — ambos detectados automaticamente.
• NOVO modo Costas: Alongamento lateral do tronco sentado com calibração de postura.
• NOVO modo Mix (Olhos → Pescoço → Costas): Reset completo de 2 minutos com cartões de transição claros.
• Hold-to-Stretch e equilíbrio 50/50: Confirmação suave de 2 segundos com áudio/háptica e alongamento equilibrado.
• Guia animado (?) atualizado para Olhos, Pescoço e Costas, além de correção ao abrir por notificações do iOS.
• Todas as suas configurações, calibração e sequência permanecem intactas!""",
    },
    "ja": {
        "name": "iLoveReset",
        "subtitle": "目・首・背中の2分リセット",
        "keywords": "ストレッチ,姿勢,デスクワーク,眼精疲労,クイズ,休憩,オフィス,リフレッシュ,ヨガ,ポモドーロ,肩こり,健康",
        "promotional_text": "旧iLoveEyesが進化！画面に触れず目線・首ストレッチ・背中の側屈で〇×クイズに答える2分間デスク休憩アプリ。完全オンデバイス処理。",
        "description": """画面に触れず、目・首・背中を2分でリフレッシュ。
iLoveReset（旧iLoveEyes）は、iPhoneのTrueDepthカメラを使って、健康的なデスク休憩を楽しい〇×クイズに変えるハンズフリー・ウェルネスアプリです。

長時間のモニター作業は目の疲れ、首のこり、背中の張りにつながります。休憩中にスマホをダラダラ眺める代わりに、4つのモードから選んで自然に体を動かしましょう。

4つのガイド付き休憩モード
• 目（Eyes）：頭を動かさずにiPhoneの端から2m以上先を見る（左＝いいえ、右＝はい）ことで、近くを見続ける目の緊張をほぐします。
• 首（Neck）：耳を肩に傾ける、または顔を左右に向ける動きを2秒キープ。どちらの動きも自動で認識します。
• 背中（Back）：iPhoneを前に置き、座ったまま上半身を左右に傾けて2秒キープ。背骨の側面を心地よく伸ばします。
• ミックス（Mix）：目 → 首 → 背中を順番にめぐる2分間のトータルリセット。切り替えも大きく分かりやすく表示します。

毎日の仕事に寄り添う設計
• 2秒ホールド（Hold-to-Stretch）：穏やかな音と振動で2秒キープをお知らせ。首を横に向けたままでも安心です。
• スマート50/50バランス：ストレッチ時は左右が均等になるよう自動で出題を調整します。
• 1,400問以上の雑学クイズ：科学・歴史・自然・地理・体と健康の雑学・計算（任意）を13言語で収録。1文解説付き。
• 平日リマインダー＆ワンタップ延期：勤務時間（月〜金）と間隔（20 / 45 / 60分）を設定でき、ロック画面から即スヌーズ可能。
• 週末で途切れない継続記録：平日ストリークで無理なく習慣化。
• 完全無料：課金・アカウント登録・広告なし。

プライバシー設計（完全オンデバイス）
iLoveResetはAppleのARKitとTrueDepthカメラ（Face ID搭載iPhone）をRAM上でのみリアルタイム処理します。映像・写真・顔データが保存・送信されることは一切ありません。

免責事項
iLoveResetは画面作業の合間の休憩を促す一般ウェルネスアプリであり、医療機器ではありません。""",
        "release_notes": """iLoveEyesは「iLoveReset」へ生まれ変わりました！

2分間のハンズフリー休憩を目だけでなく上半身全体へ拡大しました：
• 新機能 モード切替：ホーム画面から「目・首・背中・ミックス」を選択可能。
• 新機能 首ストレッチ：首の傾け・左右への振り向きをどちらも自動検出。
• 新機能 背中ストレッチ：座ったままの上半身側屈に対応。
• 新機能 ミックスモード：目 → 首 → 背中を1回でこなす2分間リセット。
• 2秒ホールド＆左右50/50バランス：音と振動のガイドで両側を均等にストレッチ。
• アニメーションガイド（?）を更新し、iOS通知からアプリが開かない不具合を修正。
• これまでの設定・キャリブレーション・継続記録はそのまま引き継がれます！""",
    },
    "ko": {
        "name": "iLoveReset",
        "subtitle": "눈·목·허리 2분 데스크 리셋",
        "keywords": "스트레칭,자세,거북목,눈피로,퀴즈,휴식,오피스,집중,요가,뽀모도로,건강,모니터,재택",
        "promotional_text": "구 iLoveEyes가 진화했습니다! 화면 터치 없이 시선, 목 스트레칭, 상체 기울이기로 OX 퀴즈를 푸는 2분 데스크 리셋. 100% 온디바이스.",
        "description": """화면 터치 없이 눈, 목, 허리를 2분 만에 상쾌하게 리셋하세요.
iLoveReset(구 iLoveEyes)은 iPhone의 전면 TrueDepth 카메라를 활용해 건강한 업무 휴식을 재미있는 OX 상식 퀴즈로 바꿔주는 핸즈프리 앱입니다.

하루 종일 모니터를 바라보면 눈이 피로해지고 목과 척추가 굳어집니다. 쉬는 시간에 무의미하게 스크롤하는 대신, 4가지 2분 모드로 자연스럽게 몸을 풀어보세요.

4가지 가이드 휴식 모드
• 눈(Eyes): 머리를 고정한 채 iPhone 바깥 2m 이상 먼 곳을 바라보며(왼쪽=아니오, 오른쪽=예) 근거리 눈 피로를 풀어줍니다.
• 목(Neck): 귀를 어깨 쪽으로 기울이거나 고개를 좌우로 돌려 2초간 유지하세요 — 두 동작 모두 자동으로 인식합니다.
• 허리(Back): 휴대폰을 앞에 두고 앉은 채 상체를 좌우로 기울여 2초간 유지하며 척추 측면을 시원하게 늘려줍니다.
• 믹스(Mix): 눈 → 목 → 허리 순서로 이어지는 완벽한 2분 데스크 리셋.

실제 업무 환경에 맞춘 기능
• 2초 홀드(Hold-to-Stretch): 부드러운 사운드와 햅틱으로 2초 유지를 알려주어 고개를 돌린 상태에서도 안전하게 스트레칭할 수 있습니다.
• 스마트 50/50 좌우 균형: 스트레칭 라운드에서 왼쪽(아니오)과 오른쪽(예)을 균형 있게 배치해 양쪽을 고르게 풀어줍니다.
• 1,400개 이상의 흥미로운 퀴즈: 과학, 역사, 자연, 지리, 인체와 오해, 선택형 암산까지 13개 언어로 1줄 해설과 함께 제공합니다.
• 업무 알림 & 원탭 미루기: 평일 근무 시간과 간격(20/45/60분)을 설정하고 잠금 화면에서 바로 미룰 수 있습니다.
• 스트레스 없는 평일 연속 기록: 주말에는 연속 기록이 끊기지 않습니다.
• 100% 무료: 구독, 회원가입, 광고 없음.

완벽한 개인정보 보호 (100% 온디바이스)
iLoveReset은 Apple ARKit과 TrueDepth 카메라(Face ID iPhone)를 실시간 RAM 메모리에서만 처리합니다. 영상, 사진, 얼굴 데이터는 절대 저장되거나 전송되지 않습니다.

안내
iLoveReset은 규칙적인 화면 휴식을 돕는 일반 웰니스 앱이며 의료 기기가 아닙니다.""",
        "release_notes": """iLoveEyes가 이제 iLoveReset으로 새롭게 바뀝니다!

2분 핸즈프리 휴식을 눈에서 상체 전체로 확장했습니다:
• 신규 모드 전환: 홈 화면에서 눈, 목, 허리, 믹스를 바로 선택하세요.
• 신규 목 스트레칭: 옆으로 기울이기와 좌우 고개 돌리기를 모두 자동 인식합니다.
• 신규 허리 스트레칭: 앉아서 상체를 좌우로 기울이는 척추 측면 스트레칭.
• 신규 믹스 모드(눈 → 목 → 허리): 뚜렷한 전환 안내와 함께하는 2분 풀 리셋.
• 2초 홀드 & 50/50 균형: 사운드/햅틱 안내와 균형 잡힌 좌우 스트레칭.
• 눈·목·허리 애니메이션 가이드(?) 업데이트 및 iOS 알림 탭 시 앱이 열리지 않던 오류 수정.
• 기존 설정, 보정 값, 연속 기록은 그대로 유지됩니다!""",
    },
    "zh-Hans": {
        "name": "iLoveReset",
        "subtitle": "护眼、颈部与背部2分钟放松",
        "keywords": "拉伸,坐姿,办公,护眼,颈椎,脊柱,问答,休息,放松,瑜伽,番茄钟,疲劳,健康",
        "promotional_text": "原 iLoveEyes 全面升级！免触屏用眼神、颈部拉伸或背部侧倾回答是非趣味问答，2分钟轻松舒缓久坐疲劳，100% 本地隐私处理。",
        "description": """无需触碰屏幕，2分钟让眼睛、颈部和背部彻底放松。
iLoveReset（原 iLoveEyes）借助 iPhone 前置原深感摄像头，将健康的办公微休息变成有趣的免触屏是非趣味问答。

整天盯着屏幕会让眼肌紧绷、颈椎僵硬、脊柱酸痛。休息时别再漫无目的地刷手机了，选一个2分钟模式，自然舒展身体：

4种引导式休息模式
• 护眼：保持头部不动，将视线投向手机边缘外2米以上远处（左=否，右=是），舒缓近距离用眼疲劳。
• 颈部：轻柔地将耳朵靠向肩膀，或左右转头并保持2秒——两种颈部动作均自动识别。
• 背部：将手机稳放身前，坐姿向左右侧倾上半身并保持2秒，舒展脊柱两侧。
• 综合：自上而下完整2分钟放松（护眼 → 颈部 → 背部），切换提示清晰直观。

专为真实工作日打造
• 2秒保持拉伸（Hold-to-Stretch）：流畅的2秒进度环搭配柔和禅音与触感反馈，即使转头移开视线也能准确感知完成。
• 智能 50/50 左右平衡：拉伸回合自动平衡左右方向，让颈部和背部两侧获得均等放松。
• 1,400+ 趣味百科问答：涵盖科学、历史、自然、地理、人体与误区及可选心算，支持13种语言并附简短解析。
• 工作日提醒与一键推迟：自定义周一至周五工作时段与间隔（20/45/60分钟），锁屏即可一键延后。
• 无压力工作日连胜：周末不会打断你的连胜记录。
• 100% 免费：无订阅、无账号、无广告。

隐私优先（100% 设备端本地运行）
iLoveReset 仅在设备运行内存（RAM）中使用 Apple ARKit 与原深感摄像头（面容 ID iPhone）实时识别视线与姿态，绝不录制、存储或上传任何视频、照片或面部数据。

免责声明
iLoveReset 是一款鼓励规律离开屏幕休息的日常健康伴侣应用，非医疗器械，不用于诊断、治疗或预防任何疾病。""",
        "release_notes": """iLoveEyes 现已升级更名为 iLoveReset！

我们将2分钟免触屏休息从护眼扩展至整个上半身：
• 全新模式切换：在首页直接选择护眼、颈部、背部或综合模式。
• 全新颈部模式：支持侧倾或左右转头拉伸，两种动作自动识别。
• 全新背部模式：坐姿上半身左右侧倾拉伸与专属姿态校准。
• 全新综合模式（护眼 → 颈部 → 背部）：完整2分钟放松与醒目过渡卡片。
• 2秒保持与 50/50 左右平衡：柔和音效触感反馈，双侧均衡拉伸。
• 更新护眼/颈部/背部动画指南（?），并修复点击 iOS 通知无法打开应用的问题。
• 您原有的设置、校准与连胜记录均完整保留！""",
    },
    "ar-SA": {
        "name": "iLoveReset",
        "subtitle": "استراحة للعين والرقبة والظهر",
        "keywords": "تمدد,وضعية,مكتب,إجهاد,نظر,عمود,فقري,مسابقة,عمل,استرخاء,يوغا,بومودورو,صحة,راحة",
        "promotional_text": "سابقاً iLoveEyes — الآن استراحة مكتبية كاملة بدقيقتين! أجب عن أسئلة نعم/لا دون لمس بنظرك أو بتمدد الرقبة أو إمالة الظهر. 100% على جهازك.",
        "description": """امنح عينيك ورقبتك وظهرك استراحة لمدة دقيقتين دون لمس الشاشة.
يحوّل iLoveReset (سابقاً iLoveEyes) الاستراحات الصحية أمام الشاشة إلى مسابقة ثقافية ممتعة (نعم/لا) تعمل بكاميرا TrueDepth الأمامية في iPhone.

التحديق في الشاشة طوال اليوم يرهق العينين ويشد الرقبة والظهر. بدلاً من التصفح العشوائي في استراحتك، اختر أحد الأوضاع الأربعة وتحرك بشكل طبيعي:

4 أوضاع استراحة موجهة
• العيون: انظر لمسافة تزيد عن مترين خارج حافة الهاتف (يسار = لا، يمين = نعم) مع تثبيت الرأس لإراحة عضلات العين.
• الرقبة: أمِل أذنك بلطف نحو الكتف أو أدر رأسك يميناً/يساراً واثبت لثانيتين — يتم التعرف على الحركتين تلقائياً.
• الظهر: ثبّت الهاتف أمامك وأمِل الجزء العلوي من جسمك أثناء الجلوس يميناً/يساراً لثانيتين لتمدد جانبي للعمود الفقري.
• شامل (Mix): استراحة كاملة من الأعلى للأسفل (العيون ← الرقبة ← الظهر) مع انتقالات واضحة.

مصمم لأيام العمل الحقيقية
• آلية الثبات لثانيتين (Hold-to-Stretch): حلقة سلسة مع صوت هادئ واهتزاز لطيف لتمدد آمن حتى عند إدارة رأسك جانباً.
• توازن ذكي 50/50: يوازن تلقائياً بين اليسار (لا) واليمين (نعم) لإراحة جانبي الرقبة والظهر بالتساوي.
• أكثر من 1400 سؤال ثقافي: العلوم، التاريخ، الطبيعة، الجغرافيا، الجسم والخرافات، والحساب الاختياري بـ 13 لغة مع شرح موجز.
• تذكيرات العمل والغفوة بنقرة واحدة: حدد ساعات عملك والفترات (20 / 45 / 60 دقيقة) مع تأجيل فوري من شاشة القفل.
• سلسلة أيام عمل بلا توتر: عطلات نهاية الأسبوع لا تكسر سلسلتك أبداً.
• مجاني 100%: بلا اشتراكات، بلا حسابات، بلا إعلانات.

الخصوصية أولاً (100% على الجهاز)
يستخدم iLoveReset تقنية Apple ARKit وكاميرا TrueDepth (أجهزة iPhone المزودة بـ Face ID) في الذاكرة المؤقتة (RAM) فقط بالوقت الفعلي. لا يتم تسجيل أو حفظ أو إرسال أي فيديو أو صور أو بيانات وجه أبداً.

إخلاء مسؤولية
iLoveReset تطبيق عافية عام لتشجيع الاستراحات المنتظمة من الشاشات، وليس جهازاً طبياً.""",
        "release_notes": """أصبح iLoveEyes الآن باسم iLoveReset!

وسّعنا استراحتك ذات الدقيقتين دون لمس من العيون لتشمل الجزء العلوي كاملاً:
• مبدّل أوضاع جديد على الشاشة الرئيسية: العيون، الرقبة، الظهر، أو شامل.
• وضع الرقبة الجديد: إمالة الأذن للكتف أو إدارة الرأس يميناً/يساراً مع تعرّف تلقائي.
• وضع الظهر الجديد: تمدد جانبي للجذع أثناء الجلوس مع معايرة مناسبة.
• وضع شامل (العيون ← الرقبة ← الظهر): استراحة متكاملة مع بطاقات انتقال واضحة.
• ثبات لثانيتين وتوازن 50/50 بين الجانبين مع تنبيهات صوتية ولمسية.
• دليل متحرك محدّث (?) وإصلاح فتح التطبيق مباشرة من إشعارات iOS.
• جميع إعداداتك ومعايرتك وسلسلة أيام العمل محفوظة بالكامل!""",
    },
}


def main() -> int:
    errors: list[str] = []
    OUT_DIR.mkdir(parents=True, exist_ok=True)

    print(f"Generating & validating {len(LOCALES)} locales into {OUT_DIR}...\n")
    print(f"{'Locale':<8} {'Name':>6} {'Sub':>6} {'KW':>6} {'Promo':>7} {'Desc':>7} {'Notes':>7}  Status")
    print("-" * 68)

    for locale, data in LOCALES.items():
        loc_dir = OUT_DIR / locale
        loc_dir.mkdir(parents=True, exist_ok=True)

        files = {
            "name.txt": data["name"].strip(),
            "subtitle.txt": data["subtitle"].strip(),
            "keywords.txt": data["keywords"].strip(),
            "promotional_text.txt": data["promotional_text"].strip(),
            "description.txt": data["description"].strip(),
            "release_notes.txt": data["release_notes"].strip(),
            "support_url.txt": SUPPORT_URL,
            "marketing_url.txt": MARKETING_URL,
            "privacy_url.txt": PRIVACY_URL,
        }

        loc_ok = True
        for filename, content in files.items():
            (loc_dir / filename).write_text(content + "\n", encoding="utf-8")
            if filename in LIMITS and len(content) > LIMITS[filename]:
                errors.append(f"{locale}/{filename}: {len(content)} > {LIMITS[filename]}")
                loc_ok = False

        print(
            f"{locale:<8} "
            f"{len(files['name.txt']):>3}/30 "
            f"{len(files['subtitle.txt']):>3}/30 "
            f"{len(files['keywords.txt']):>3}/100 "
            f"{len(files['promotional_text.txt']):>3}/170 "
            f"{len(files['description.txt']):>4}/4k "
            f"{len(files['release_notes.txt']):>4}/4k  "
            f"{'OK' if loc_ok else 'FAIL'}"
        )

    if errors:
        print("\nVALIDATION FAILED:")
        for e in errors:
            print(f"  - {e}")
        return 1

    print("\nALL 13 LOCALES PASSED APPLE LENGTH LIMITS.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
