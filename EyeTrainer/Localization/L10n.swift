import Foundation

public enum L10nKey: Sendable {
    case yes
    case no
    case left
    case right
    case center
    case subtitleQuiz
    case howToPlay
    case rule1
    case rule2
    case rule3
    case startQuiz
    case settings
    case done
    case language
    case readingTime
    case answeringTime
    case detectionGrace
    case resultDisplayTime
    case calibrateNow
    case difficultyTitle
    case difficultyAdaptive
    case sessionLength
    case questionCount
    case endless
    case glassesMode
    case headTolerance
    case sensorDiagnostics
    case zenSounds
    case haptics
    case mockMode
    case trueDepthMode
    case trueDepthUnavailable
    case questionProgress
    case calibrateTitle
    case calibrateSubtitle
    case readingHint
    case lookPrompt
    case holdPrompt
    case straightenHeadBanner
    case pausedTitle
    case resume
    case holdPosition
    case headPausedSubtitle
    case correctResult
    case wrongResult
    case timeoutResult
    case pointsPlus1
    case pointsZero
    case pointsMinus1
    case summaryTitle
    case summarySubtitle
    case scoreLabel
    case hitsLabel
    case missesLabel
    case timeoutsLabel
    case playAgain
    case returnHome
    case alignNotVisible
    case alignEyesNotDetected
    case alignLeft
    case alignRight
    case alignUp
    case alignDown
    case alignCloser
    case alignFarther
    case alignStraighten

    // Categories
    case catScience
    case catHistory
    case catNature
    case catGeography
    case catMath
    case categoriesTitle

    // Onboarding & Privacy
    case onboardingSampleQuestion
    case onboardingTitle
    case onboardingSubtitle
    case privacyCardTitle
    case privacyCardBody
    case privacyPillOnDevice
    case privacyPillNoVideo
    case privacyBadgeShort
    case cameraDeniedHint
    case openSettings
    case onboardingCTA
    case onboardingLater
    case trueDepthRequiredTitle
    case trueDepthRequiredBody

    // Daily Goal, Streak & Reminders
    case todayBreaks
    case workdayStreak
    case dailyGoalLabel
    case remindersSection
    case remindersEnable
    case remindersInterval
    case remindersWorkHours
    case remindersWeekdaysOnly
    case remindersSnooze10
    case remindersSnoozeConfirmed
    case notifActionStart
    case notifActionSnooze10
    case notifActionSnooze30
    case notifTitle
    case notifSnoozedTitle
    case notifBody

    // iLoveRead Cross-Promo
    case promoSectionTitle
    case promoMoreFromDev
    case promoILoveReadBody

    // Accessibility
    case pauseAction
    case endSessionAction

    // Animated Tutorial & 5s Live Gaze Test
    case tutorialDistanceLabel
    case tutorialFarFocusCaption
    case tutorialTipDistance
    case try5sGazeTest
    case gazeTestBadge
    case gazeTestLookLeft
    case gazeTestLookRight
    case gazeTestDone

    // About & Non-Medical Disclaimer
    case aboutSectionTitle
    case disclaimerText
}

public enum L10n {
    public static func t(_ key: L10nKey, lang: AppLanguage) -> String {
        switch key {
        case .yes:
            return pick(lang, en: "YES", es: "SÍ", fr: "OUI", de: "JA", it: "SÌ", pt: "SIM", ja: "はい", ko: "예", zh: "是", ar: "نعم", sk: "ÁNO", cs: "ANO", pl: "TAK")
        case .no:
            return pick(lang, en: "NO", es: "NO", fr: "NON", de: "NEIN", it: "NO", pt: "NÃO", ja: "いいえ", ko: "아니오", zh: "否", ar: "لا", sk: "NIE", cs: "NE", pl: "NIE")
        case .left:
            return pick(lang, en: "Left", es: "Izquierda", fr: "Gauche", de: "Links", it: "Sinistra", pt: "Esquerda", ja: "左", ko: "왼쪽", zh: "左", ar: "يسار", sk: "Vľavo", cs: "Vlevo", pl: "Lewo")
        case .right:
            return pick(lang, en: "Right", es: "Derecha", fr: "Droite", de: "Rechts", it: "Destra", pt: "Direita", ja: "右", ko: "오른쪽", zh: "右", ar: "يمين", sk: "Vpravo", cs: "Vpravo", pl: "Prawo")
        case .center:
            return pick(lang, en: "CENTER", es: "CENTRO", fr: "CENTRE", de: "MITTE", it: "CENTRO", pt: "CENTRO", ja: "中央", ko: "중앙", zh: "中心", ar: "الوسط", sk: "STRED", cs: "STŘED", pl: "ŚRODEK")
        case .subtitleQuiz:
            return pick(lang, en: "2-Min Eye Break Quiz", es: "Pausa visual de 2 min", fr: "Pause oculaire de 2 min", de: "2-Min Augenpause-Quiz", it: "Pausa occhi da 2 min", pt: "Pausa ocular de 2 min", ja: "2分間の視線クイズ休憩", ko: "2분 눈 휴식 퀴즈", zh: "2分钟护眼视线问答", ar: "استراحة عين لمدة دقيقتين", sk: "2-min očný kvíz a pauza", cs: "2min oční kvíz a pauza", pl: "2-min przerwa i quiz wzrokowy")
        case .howToPlay:
            return pick(lang, en: "How it works", es: "Cómo funciona", fr: "Comment ça marche", de: "So funktioniert's", it: "Come funziona", pt: "Como funciona", ja: "使い方", ko: "사용 방법", zh: "玩法说明", ar: "كيف يعمل", sk: "Ako to funguje", cs: "Jak to funguje", pl: "Jak to działa")
        case .rule1:
            return pick(lang, en: "Read the question during the countdown.", es: "Lee la pregunta durante la cuenta atrás.", fr: "Lisez la question pendant le compte à rebours.", de: "Lies die Frage während des Countdowns.", it: "Leggi la domanda durante il conto alla rovescia.", pt: "Leia a pergunta durante a contagem regressiva.", ja: "カウントダウン中に問題を読んでください。", ko: "카운트다운 동안 문제를 읽으세요.", zh: "倒计时期间阅读题目。", ar: "اقرأ السؤال أثناء العد التنازلي.", sk: "Prečítaj si otázku počas odpočtu.", cs: "Přečti si otázku během odpočtu.", pl: "Przeczytaj pytanie podczas odliczania.")
        case .rule2:
            return pick(lang, en: "Look past the phone: LEFT = NO, RIGHT = YES.", es: "Mira más allá del teléfono: IZQ = NO, DER = SÍ.", fr: "Regardez hors écran : GAUCHE = NON, DROITE = OUI.", de: "Blicke am Handy vorbei: LINKS = NEIN, RECHTS = JA.", it: "Guarda oltre il telefono: SINISTRA = NO, DESTRA = SÌ.", pt: "Olhe além do celular: ESQ = NÃO, DIR = SIM.", ja: "画面の外を見る：左 = いいえ、右 = はい。", ko: "화면 밖을 보세요: 왼쪽 = 아니오, 오른쪽 = 예.", zh: "看向手机外侧：左 = 否，右 = 是。", ar: "انظر خارج الهاتف: يسار = لا، يمين = نعم.", sk: "Pozri mimo telefón: VĽAVO = NIE, VPRAVO = ÁNO.", cs: "Podívej se mimo telefon: VLEVO = NE, VPRAVO = ANO.", pl: "Spójrz poza telefon: LEWO = NIE, PRAWO = TAK.")
        case .rule3:
            return pick(lang, en: "Green = correct (+1), Yellow = wrong (0). Auto-pauses if eyes aren't visible.", es: "Verde = acierto (+1), Amarillo = fallo (0). Se pausa si no detecta los ojos.", fr: "Vert = juste (+1), Jaune = faux (0). Pause auto si les yeux ne sont pas visibles.", de: "Grün = richtig (+1), Gelb = falsch (0). Pausiert, wenn Augen nicht sichtbar sind.", it: "Verde = esatto (+1), Giallo = errato (0). In pausa se gli occhi non sono visibili.", pt: "Verde = acerto (+1), Amarelo = erro (0). Pausa se os olhos não forem detectados.", ja: "緑 = 正解(+1)、黄 = 不正解(0)。目が見えない時は自動一時停止。", ko: "초록 = 정답(+1), 노랑 = 오답(0). 눈이 보이지 않으면 자동 일시정지.", zh: "绿色 = 正确(+1)，黄色 = 错误(0)。未检测到眼睛时自动暂停。", ar: "أخضر = صحيح (+1)، أصفر = خطأ (0). يتوقف تلقائياً إذا لم تُرصد العين.", sk: "Zelená = správne (+1), žltá = nesprávne (0). Bez detekcie očí sa pauza zastaví.", cs: "Zelená = správně (+1), žlutá = špatně (0). Bez detekce očí se pauza zastaví.", pl: "Zielony = dobrze (+1), żółty = źle (0). Brak oczu wstrzymuje quiz.")
        case .startQuiz:
            return pick(lang, en: "Start Eye Break", es: "Iniciar pausa visual", fr: "Démarrer la pause", de: "Augenpause starten", it: "Inizia pausa occhi", pt: "Iniciar pausa ocular", ja: "目の休憩を始める", ko: "눈 휴식 시작", zh: "开始护眼问答", ar: "ابدأ استراحة العين", sk: "Spustiť očnú pauzu", cs: "Spustit oční pauzu", pl: "Rozpocznij przerwę")
        case .settings:
            return pick(lang, en: "Settings", es: "Ajustes", fr: "Réglages", de: "Einstellungen", it: "Impostazioni", pt: "Ajustes", ja: "設定", ko: "설정", zh: "设置", ar: "الإعدادات", sk: "Nastavenia", cs: "Nastavení", pl: "Ustawienia")
        case .done:
            return pick(lang, en: "Done", es: "Listo", fr: "Terminé", de: "Fertig", it: "Fine", pt: "Concluído", ja: "完了", ko: "완료", zh: "完成", ar: "تم", sk: "Hotovo", cs: "Hotovo", pl: "Gotowe")
        case .language:
            return pick(lang, en: "Language", es: "Idioma", fr: "Langue", de: "Sprache", it: "Lingua", pt: "Idioma", ja: "言語", ko: "언어", zh: "语言", ar: "اللغة", sk: "Jazyk", cs: "Jazyk", pl: "Język")
        case .readingTime:
            return pick(lang, en: "Reading time", es: "Tiempo de lectura", fr: "Temps de lecture", de: "Lesezeit", it: "Tempo di lettura", pt: "Tempo de leitura", ja: "読む時間", ko: "읽기 시간", zh: "阅读时间", ar: "وقت القراءة", sk: "Čas na prečítanie", cs: "Čas na přečtení", pl: "Czas na czytanie")
        case .answeringTime:
            return pick(lang, en: "Answering time", es: "Tiempo de respuesta", fr: "Temps de réponse", de: "Antwortzeit", it: "Tempo di risposta", pt: "Tempo de resposta", ja: "回答時間", ko: "응답 시간", zh: "作答时间", ar: "وقت الإجابة", sk: "Čas na odpoveď", cs: "Čas na odpověď", pl: "Czas na odpowiedź")
        case .detectionGrace:
            return pick(lang, en: "Reaction grace delay", es: "Tolerancia de reacción", fr: "Délai de réaction", de: "Reaktionstoleranz", it: "Tolleranza reazione", pt: "Tolerância de reação", ja: "反応猶予時間", ko: "반응 유예 시간", zh: "反应缓冲时间", ar: "مهلة رد الفعل", sk: "Reakčná tolerancia", cs: "Reakční tolerance", pl: "Tolerancja reakcji")
        case .resultDisplayTime:
            return pick(lang, en: "Result pause before next question", es: "Pausa del resultado", fr: "Pause du résultat", de: "Ergebnis-Anzeigezeit", it: "Pausa risultato", pt: "Pausa do resultado", ja: "結果表示の間隔", ko: "결과 표시 시간", zh: "结果停留时间", ar: "مدة عرض النتيجة", sk: "Čas na prečítanie vyhodnotenia", cs: "Čas na přečtení vyhodnocení", pl: "Czas wyświetlania wyniku")
        case .calibrateNow:
            return pick(lang, en: "Calibrate Gaze Now", es: "Calibrar mirada ahora", fr: "Calibrer le regard", de: "Blick jetzt kalibrieren", it: "Calibra sguardo ora", pt: "Calibrar olhar agora", ja: "視線を今すぐキャリブレーション", ko: "지금 시선 보정하기", zh: "立即校准视线", ar: "معايرة النظر الآن", sk: "Kalibrovať pohľad", cs: "Kalibrovat pohled", pl: "Kalibruj wzrok")
        case .difficultyTitle:
            return pick(lang, en: "Difficulty", es: "Dificultad", fr: "Difficulté", de: "Schwierigkeit", it: "Difficoltà", pt: "Dificuldade", ja: "難易度", ko: "난이도", zh: "难度", ar: "الصعوبة", sk: "Obtiažnosť", cs: "Obtížnost", pl: "Poziom trudności")
        case .difficultyAdaptive:
            return pick(lang, en: "Adaptive", es: "Adaptativo", fr: "Adaptatif", de: "Adaptiv", it: "Adattivo", pt: "Adaptativo", ja: "自動", ko: "자동", zh: "自适应", ar: "تكيفي", sk: "Adaptívny", cs: "Adaptivní", pl: "Adaptacyjny")
        case .sessionLength:
            return pick(lang, en: "Session length", es: "Duración", fr: "Longueur", de: "Sitzungslänge", it: "Durata", pt: "Duração", ja: "問題数", ko: "세션 길이", zh: "题目数量", ar: "طول الجلسة", sk: "Dĺžka sedenia", cs: "Délka sezení", pl: "Długość sesji")
        case .questionCount:
            return pick(lang, en: "Questions", es: "Preguntas", fr: "Questions", de: "Fragen", it: "Domande", pt: "Perguntas", ja: "問題数", ko: "문제 수", zh: "题数", ar: "الأسئلة", sk: "Počet otázok", cs: "Počet otázek", pl: "Liczba pytań")
        case .endless:
            return pick(lang, en: "Endless", es: "Infinito", fr: "Infini", de: "Endlos", it: "Infinito", pt: "Infinito", ja: "無限", ko: "무한", zh: "无限", ar: "لا نهائي", sk: "Nekonečno", cs: "Nekonečno", pl: "Bez końca")
        case .glassesMode:
            return pick(lang, en: "Glasses Mode", es: "Modo gafas", fr: "Mode lunettes", de: "Brillenmodus", it: "Modalità occhiali", pt: "Modo óculos", ja: "メガネモード", ko: "안경 모드", zh: "眼镜模式", ar: "وضع النظارات", sk: "Režim okuliare", cs: "Režim brýle", pl: "Tryb okularów")
        case .headTolerance:
            return pick(lang, en: "Head movement tolerance", es: "Tolerancia de cabeza", fr: "Tolérance de tête", de: "Kopftoleranz", it: "Tolleranza testa", pt: "Tolerância da cabeça", ja: "頭の動き許容度", ko: "머리 움직임 허용", zh: "头部转动容差", ar: "تسامح حركة الرأس", sk: "Tolerancia pohybu hlavy", cs: "Tolerance pohybu hlavy", pl: "Tolerancja ruchu głowy")
        case .sensorDiagnostics:
            return pick(lang, en: "Sensor diagnostics HUD", es: "HUD de diagnóstico", fr: "HUD diagnostic", de: "Sensor-Diagnose HUD", it: "HUD diagnostica", pt: "HUD de diagnóstico", ja: "センサー診断HUD", ko: "센서 진단 HUD", zh: "传感器诊断 HUD", ar: "تشخيص المستشعر", sk: "Diagnostika senzora (HUD)", cs: "Diagnostika senzoru (HUD)", pl: "Diagnostyka czujnika (HUD)")
        case .zenSounds:
            return pick(lang, en: "Zen sounds", es: "Sonidos zen", fr: "Sons zen", de: "Zen-Klänge", it: "Suoni zen", pt: "Sons zen", ja: "禅サウンド", ko: "젠 사운드", zh: "禅意音效", ar: "أصوات هادئة", sk: "Zen zvuky", cs: "Zen zvuky", pl: "Dźwięki zen")
        case .haptics:
            return pick(lang, en: "Haptic pulses", es: "Vibración háptica", fr: "Vibrations haptiques", de: "Haptik", it: "Feedback aptico", pt: "Vibração háptica", ja: "触覚フィードバック", ko: "햅틱 진동", zh: "触觉反馈", ar: "الاهتزاز اللمسي", sk: "Haptické pulzy", cs: "Haptické pulzy", pl: "Impulsy haptyczne")
        case .mockMode:
            return pick(lang, en: "Mock mode (Touch / Simulator)", es: "Modo simulado (Táctil)", fr: "Mode simulé (Tactile)", de: "Mock-Modus (Touch)", it: "Modalità Mock (Touch)", pt: "Modo simulado (Toque)", ja: "モックモード (タッチ)", ko: "모의 모드 (터치)", zh: "模拟模式 (触控)", ar: "وضع المحاكاة (لمس)", sk: "Mock režim (prst / Simulátor)", cs: "Mock režim (prst / Simulátor)", pl: "Tryb Mock (dotyk / Symulator)")
        case .trueDepthMode:
            return pick(lang, en: "TrueDepth Camera (ARKit)", es: "Cámara TrueDepth (ARKit)", fr: "Caméra TrueDepth (ARKit)", de: "TrueDepth-Kamera (ARKit)", it: "Fotocamera TrueDepth", pt: "Câmera TrueDepth (ARKit)", ja: "TrueDepthカメラ (ARKit)", ko: "TrueDepth 카메라 (ARKit)", zh: "TrueDepth 摄像头 (ARKit)", ar: "كاميرا TrueDepth", sk: "TrueDepth kamera (ARKit)", cs: "TrueDepth kamera (ARKit)", pl: "Kamera TrueDepth (ARKit)")
        case .trueDepthUnavailable:
            return pick(lang, en: "TrueDepth is unavailable on this device", es: "TrueDepth no disponible en este dispositivo", fr: "TrueDepth indisponible sur cet appareil", de: "TrueDepth auf diesem Gerät nicht verfügbar", it: "TrueDepth non disponibile", pt: "TrueDepth indisponível", ja: "この端末ではTrueDepthは利用できません", ko: "이 기기에서는 TrueDepth를 사용할 수 없습니다", zh: "此设备不支持 TrueDepth", ar: "TrueDepth غير متوفر على هذا الجهاز", sk: "TrueDepth nie je na tomto zariadení dostupná", cs: "TrueDepth není na tomto zařízení dostupná", pl: "TrueDepth niedostępna na tym urządzeniu")
        case .questionProgress:
            return pick(lang, en: "Q", es: "P", fr: "Q", de: "F", it: "D", pt: "P", ja: "問", ko: "문제", zh: "题", ar: "س", sk: "Otázka", cs: "Otázka", pl: "Pyt.")
        case .calibrateTitle:
            return pick(lang, en: "Look comfortably at the center", es: "Mira al centro relajadamente", fr: "Regardez calmement au centre", de: "Schau entspannt in die Mitte", it: "Guarda rilassato al centro", pt: "Olhe relaxado para o centro", ja: "中央をリラックスして見てください", ko: "편안하게 중앙을 바라보세요", zh: "请放松看向屏幕中央", ar: "انظر بهدوء إلى المنتصف", sk: "Pozeraj uvoľnene do stredu", cs: "Dívej se uvolněně do středu", pl: "Patrz swobodnie na środek")
        case .calibrateSubtitle:
            return pick(lang, en: "Calibrating center gaze (1.5 s)", es: "Calibrando centro (1,5 s)", fr: "Calibration du centre (1,5 s)", de: "Kalibrierung der Mitte (1,5 s)", it: "Calibrazione centro (1,5 s)", pt: "Calibrando centro (1,5 s)", ja: "中央をキャリブレーション中 (1.5秒)", ko: "중앙 보정 중 (1.5초)", zh: "正在校准中心视线 (1.5秒)", ar: "جارٍ معايرة المنتصف (1.5 ث)", sk: "Kalibrujeme stredový bod (1,5 s)", cs: "Kalibrujeme středový bod (1,5 s)", pl: "Kalibracja punktu środkowego (1,5 s)")
        case .readingHint:
            return pick(lang, en: "Read the question – answer with your eyes after the countdown", es: "Lee la pregunta y responde con la mirada", fr: "Lisez la question, puis répondez du regard", de: "Lies die Frage – antworte nach dem Countdown mit den Augen", it: "Leggi la domanda e rispondi con lo sguardo", pt: "Leia a pergunta e responda com o olhar", ja: "問題を読んで、カウント後に視線で回答してください", ko: "문제를 읽고 카운트다운 후 시선으로 답하세요", zh: "请读题，倒计时结束后用视线作答", ar: "اقرأ السؤال ثم أجب بنظرك بعد العد", sk: "Prečítaj si otázku – po odpočte odpovedz pohľadom", cs: "Přečti si otázku – po odpočtu odpověz pohledem", pl: "Przeczytaj pytanie – po odliczaniu odpowiedz wzrokiem")
        case .lookPrompt:
            return pick(lang, en: "Look LEFT (NO) or RIGHT (YES)!", es: "¡Mira IZQ (NO) o DER (SÍ)!", fr: "Regardez GAUCHE (NON) ou DROITE (OUI) !", de: "Schau LINKS (NEIN) oder RECHTS (JA)!", it: "Guarda SINISTRA (NO) o DESTRA (SÌ)!", pt: "Olhe ESQ (NÃO) ou DIR (SIM)!", ja: "左（いいえ）または右（はい）を見て！", ko: "왼쪽(아니오) 또는 오른쪽(예)을 보세요!", zh: "看向左侧(否)或右侧(是)！", ar: "انظر يساراً (لا) أو يميناً (نعم)!", sk: "Pozri VĽAVO (NIE) alebo VPRAVO (ÁNO)!", cs: "Podívej se VLEVO (NE) nebo VPRAVO (ANO)!", pl: "Spójrz W LEWO (NIE) lub W PRAWO (TAK)!")
        case .holdPrompt:
            return pick(lang, en: "Keep gazing past the phone…", es: "Mantén la mirada fuera del teléfono…", fr: "Gardez le regard hors de l'écran…", de: "Halte den Blick am Handy vorbei…", it: "Mantieni lo sguardo oltre il telefono…", pt: "Mantenha o olhar além do celular…", ja: "画面の外を見続けてください…", ko: "화면 밖 시선을 유지하세요…", zh: "保持视线看向手机外侧…", ar: "حافظ على نظرك خارج الهاتف…", sk: "Drž pohľad mimo telefón do konca odpočtu…", cs: "Drž pohled mimo telefon do konce odpočtu…", pl: "Utrzymaj wzrok poza telefonem…")
        case .straightenHeadBanner:
            return pick(lang, en: "Keep head straight – move only your eyes", es: "Cabeza recta – mueve solo los ojos", fr: "Gardez la tête droite – bougez les yeux", de: "Kopf gerade halten – nur Augen bewegen", it: "Testa dritta – muovi solo gli occhi", pt: "Cabeça reta – mova só os olhos", ja: "頭を動かさず目だけ動かしてください", ko: "고개는 고정하고 눈만 움직이세요", zh: "请保持头部正直，只转动眼球", ar: "أبقِ رأسك مستقيماً وحرّك عينيك فقط", sk: "Narovnaj hlavu – hýb len očami", cs: "Narovnej hlavu – hýbej jen očima", pl: "Wyprostuj głowę – ruszaj tylko oczami")
        case .pausedTitle:
            return pick(lang, en: "Session paused", es: "Sesión en pausa", fr: "Session en pause", de: "Sitzung pausiert", it: "Sessione in pausa", pt: "Sessão pausada", ja: "一時停止中", ko: "일시 정지됨", zh: "已暂停", ar: "الجلسة متوقفة مؤقتاً", sk: "Cvičenie je pozastavené", cs: "Cvičení je pozastaveno", pl: "Ćwiczenie wstrzymane")
        case .resume:
            return pick(lang, en: "Resume", es: "Continuar", fr: "Reprendre", de: "Fortsetzen", it: "Riprendi", pt: "Continuar", ja: "再開", ko: "계속하기", zh: "继续", ar: "استئناف", sk: "Pokračovať", cs: "Pokračovat", pl: "Wznów")
        case .holdPosition:
            return pick(lang, en: "Great, hold steady…", es: "Perfecto, mantén la posición…", fr: "Parfait, ne bougez plus…", de: "Super, Position halten…", it: "Ottimo, mantieni la posizione…", pt: "Ótimo, mantenha a posição…", ja: "そのままキープしてください…", ko: "좋아요, 그대로 유지하세요…", zh: "很好，请保持位置…", ar: "ممتاز، اثبت في مكانك…", sk: "Výborne, drž polohu…", cs: "Výborně, drž polohu…", pl: "Świetnie, utrzymaj pozycję…")
        case .headPausedSubtitle:
            return pick(lang, en: "Quiz is paused and will resume automatically once centered.", es: "El quiz continuará automáticamente al centrar la cabeza.", fr: "Le quiz reprendra automatiquement une fois centré.", de: "Das Quiz läuft automatisch weiter, sobald du zentriert bist.", it: "Il quiz riprenderà automaticamente una volta centrato.", pt: "O quiz retomará automaticamente ao centralizar.", ja: "顔を中央に戻すと自動で再開します。", ko: "얼굴을 중앙에 맞추면 자동으로 재개됩니다.", zh: "头部居中后将自动继续。", ar: "سيتابع الاختبار تلقائياً عند توسيط الرأس.", sk: "Kvíz je pozastavený a automaticky pokračuje po vycentrovaní hlavy.", cs: "Kvíz je pozastaven a automaticky pokračuje po vycentrování hlavy.", pl: "Quiz wznowi się automatycznie po wyśrodkowaniu głowy.")
        case .correctResult:
            return pick(lang, en: "Correct!", es: "¡Correcto!", fr: "Correct !", de: "Richtig!", it: "Corretto!", pt: "Correto!", ja: "正解！", ko: "정답!", zh: "回答正确！", ar: "إجابة صحيحة!", sk: "Správne!", cs: "Správně!", pl: "Dobrze!")
        case .wrongResult:
            return pick(lang, en: "Wrong. Correct answer:", es: "Incorrecto. Respuesta:", fr: "Faux. Bonne réponse :", de: "Falsch. Richtige Antwort:", it: "Errato. Risposta giusta:", pt: "Errado. Resposta certa:", ja: "不正解。正解：", ko: "오답. 정답:", zh: "回答错误。正确答案：", ar: "خطأ. الإجابة الصحيحة:", sk: "Nesprávne. Správna odpoveď:", cs: "Špatně. Správná odpověď:", pl: "Źle. Poprawna odpowiedź:")
        case .timeoutResult:
            return pick(lang, en: "No eye movement. Answer:", es: "Sin movimiento. Respuesta:", fr: "Aucun mouvement. Réponse :", de: "Keine Augenbewegung. Antwort:", it: "Nessun movimento. Risposta:", pt: "Sem movimento. Resposta:", ja: "視線移動なし。正解：", ko: "시선 이동 없음. 정답:", zh: "未检测到眼动。答案：", ar: "لم تتحرك العين. الإجابة:", sk: "Nepohol si očami. Správne:", cs: "Nepohnul jsi očima. Správně:", pl: "Brak ruchu oczu. Odpowiedź:")
        case .pointsPlus1:
            return pick(lang, en: "+1 pt", es: "+1 pto", fr: "+1 pt", de: "+1 Pkt", it: "+1 pt", pt: "+1 pt", ja: "+1点", ko: "+1점", zh: "+1 分", ar: "+1 نقطة", sk: "+1 bod", cs: "+1 bod", pl: "+1 pkt")
        case .pointsZero:
            return pick(lang, en: "0 pts", es: "0 ptos", fr: "0 pt", de: "0 Pkt", it: "0 pt", pt: "0 pt", ja: "0点", ko: "0점", zh: "0 分", ar: "0 نقطة", sk: "0 bodov", cs: "0 bodů", pl: "0 pkt")
        case .pointsMinus1:
            return pick(lang, en: "-1 pt", es: "-1 pto", fr: "-1 pt", de: "-1 Pkt", it: "-1 pt", pt: "-1 pt", ja: "-1点", ko: "-1점", zh: "-1 分", ar: "-1 نقطة", sk: "-1 bod", cs: "-1 bod", pl: "-1 pkt")
        case .summaryTitle:
            return pick(lang, en: "Eye Break Complete", es: "Pausa visual completada", fr: "Pause oculaire terminée", de: "Augenpause beendet", it: "Pausa occhi completata", pt: "Pausa ocular concluída", ja: "目の休憩が完了", ko: "눈 휴식 완료", zh: "护眼休息完成", ar: "اكتملت استراحة العين", sk: "Očná pauza dokončená", cs: "Oční pauza dokončena", pl: "Przerwa zakończona")
        case .summarySubtitle:
            return pick(lang, en: "Your eyes got a refreshing stretch and a smart mental reset.", es: "Tus ojos recibieron un gran descanso y tu mente se despejó.", fr: "Vos yeux se sont reposés et votre esprit s'est aéré.", de: "Deine Augen haben sich entspannt und dein Kopf ist wieder frei.", it: "I tuoi occhi si sono rilassati e la mente si è ricaricata.", pt: "Seus olhos descansaram e sua mente se renovou.", ja: "目の筋肉をほぐし、頭もリフレッシュできました。", ko: "눈의 피로를 풀고 머리도 상쾌해졌습니다.", zh: "眼睛得到了放松，大脑也完成了一次轻盈充电。", ar: "استراحت عيناك وتجدد نشاط ذهنك.", sk: "Tvoje oči si oddýchli a hlava dostala príjemný reset.", cs: "Tvé oči si odpočinuly a hlava dostala příjemný reset.", pl: "Twoje oczy odpoczęły, a umysł zyskał lekki reset.")
        case .scoreLabel:
            return pick(lang, en: "Score", es: "Puntos", fr: "Score", de: "Punkte", it: "Punteggio", pt: "Pontuação", ja: "スコア", ko: "점수", zh: "得分", ar: "النتيجة", sk: "Skóre", cs: "Skóre", pl: "Wynik")
        case .hitsLabel:
            return pick(lang, en: "Correct (+1)", es: "Aciertos (+1)", fr: "Justes (+1)", de: "Richtig (+1)", it: "Esatte (+1)", pt: "Acertos (+1)", ja: "正解 (+1)", ko: "정답 (+1)", zh: "正确 (+1)", ar: "صحيح (+1)", sk: "Správne (+1)", cs: "Správně (+1)", pl: "Dobrze (+1)")
        case .missesLabel:
            return pick(lang, en: "Wrong (0)", es: "Fallos (0)", fr: "Fausses (0)", de: "Falsch (0)", it: "Errate (0)", pt: "Erros (0)", ja: "不正解 (0)", ko: "오답 (0)", zh: "错误 (0)", ar: "خطأ (0)", sk: "Nesprávne (0)", cs: "Špatně (0)", pl: "Źle (0)")
        case .timeoutsLabel:
            return pick(lang, en: "Unanswered (0)", es: "Sin resp. (0)", fr: "Sans rép. (0)", de: "Ohne Antw. (0)", it: "Senza risp. (0)", pt: "Sem resp. (0)", ja: "未回答 (0)", ko: "미응답 (0)", zh: "未作答 (0)", ar: "بدون إجابة (0)", sk: "Bez odpovede (0)", cs: "Bez odpovědi (0)", pl: "Brak odp. (0)")
        case .playAgain:
            return pick(lang, en: "Another Break", es: "Otra pausa", fr: "Nouvelle pause", de: "Noch eine Pause", it: "Nuova pausa", pt: "Nova pausa", ja: "もう一度休む", ko: "한 번 더 휴식", zh: "再来一次", ar: "استراحة أخرى", sk: "Ďalšia pauza", cs: "Další pauza", pl: "Kolejna przerwa")
        case .returnHome:
            return pick(lang, en: "Back to Home", es: "Volver al inicio", fr: "Retour à l'accueil", de: "Zur Startseite", it: "Torna alla home", pt: "Voltar ao início", ja: "ホームに戻る", ko: "홈으로", zh: "返回主页", ar: "العودة للرئيسية", sk: "Späť na úvod", cs: "Zpět na úvod", pl: "Powrót na start")
        case .alignNotVisible:
            return pick(lang, en: "Position your face in front of the camera", es: "Coloca tu rostro frente a la cámara", fr: "Placez votre visage face à la caméra", de: "Halte dein Gesicht vor die Kamera", it: "Posiziona il viso davanti alla fotocamera", pt: "Posicione o rosto em frente à câmera", ja: "顔をカメラの前に合わせてください", ko: "얼굴을 카메라 정면에 맞춰주세요", zh: "请将面部对准前置摄像头", ar: "ضع وجهك أمام الكاميرا", sk: "Umiestni tvár pred prednú kameru", cs: "Umísti tvář před přední kameru", pl: "Ustaw twarz przed przednią kamerą")
        case .alignEyesNotDetected:
            return pick(lang, en: "Eyes not detected – open your eyes toward the camera", es: "Ojos no detectados – mira hacia la cámara", fr: "Yeux non détectés – ouvrez les yeux face à la caméra", de: "Augen nicht erkannt – schau offen in die Kamera", it: "Occhi non rilevati – guarda la fotocamera", pt: "Olhos não detectados – olhe para a câmera", ja: "目が検出できません – カメラを見てください", ko: "눈이 감지되지 않습니다 – 카메라를 바라보세요", zh: "未检测到眼睛 – 请睁眼面向摄像头", ar: "لم يتم رصد العينين – افتح عينيك أمام الكاميرا", sk: "Oči nie sú detekované – otvor oči a pozri na kameru", cs: "Oči nejsou detekovány – otevři oči a podívej se na kameru", pl: "Nie wykryto oczu – otwórz oczy i spójrz na kamerę")
        case .alignLeft:
            return pick(lang, en: "Move your head slightly LEFT", es: "Mueve la cabeza hacia la IZQUIERDA", fr: "Déplacez la tête vers la GAUCHE", de: "Bewege den Kopf leicht nach LINKS", it: "Sposta la testa leggermente a SINISTRA", pt: "Mova a cabeça para a ESQUERDA", ja: "頭を少し左へ動かしてください", ko: "머리를 약간 왼쪽으로 옮기세요", zh: "请将头部稍微向左移动", ar: "حرّك رأسك قليلاً لليسار", sk: "Posuň hlavu mierne VĽAVO", cs: "Posuň hlavu mírně VLEVO", pl: "Przesuń głowę lekko W LEWO")
        case .alignRight:
            return pick(lang, en: "Move your head slightly RIGHT", es: "Mueve la cabeza hacia la DERECHA", fr: "Déplacez la tête vers la DROITE", de: "Bewege den Kopf leicht nach RECHTS", it: "Sposta la testa leggermente a DESTRA", pt: "Mova a cabeça para a DIREITA", ja: "頭を少し右へ動かしてください", ko: "머리를 약간 오른쪽으로 옮기세요", zh: "请将头部稍微向右移动", ar: "حرّك رأسك قليلاً لليمين", sk: "Posuň hlavu mierne VPRAVO", cs: "Posuň hlavu mírně VPRAVO", pl: "Przesuń głowę lekko W PRAWO")
        case .alignUp:
            return pick(lang, en: "Move your head slightly UP", es: "Mueve la cabeza hacia ARRIBA", fr: "Déplacez la tête vers le HAUT", de: "Bewege den Kopf leicht nach OBEN", it: "Sposta la testa leggermente in ALTO", pt: "Mova a cabeça para CIMA", ja: "頭を少し上へ動かしてください", ko: "머리를 약간 위로 옮기세요", zh: "请将头部稍微向上移动", ar: "حرّك رأسك قليلاً للأعلى", sk: "Posuň hlavu mierne HORE", cs: "Posuň hlavu mírně NAHORU", pl: "Przesuń głowę lekko W GÓRĘ")
        case .alignDown:
            return pick(lang, en: "Move your head slightly DOWN", es: "Mueve la cabeza hacia ABAJO", fr: "Déplacez la tête vers le BAS", de: "Bewege den Kopf leicht nach UNTEN", it: "Sposta la testa leggermente in BASSO", pt: "Mova a cabeça para BAIXO", ja: "頭を少し下へ動かしてください", ko: "머리를 약간 아래로 옮기세요", zh: "请将头部稍微向下移动", ar: "حرّك رأسك قليلاً للأسفل", sk: "Posuň hlavu mierne DOLE", cs: "Posuň hlavu mírně DOLŮ", pl: "Przesuń głowę lekko W DÓŁ")
        case .alignCloser:
            return pick(lang, en: "Move the phone slightly CLOSER", es: "Acerca el teléfono un poco más", fr: "Rapprochez légèrement le téléphone", de: "Halte das Handy etwas NÄHER", it: "Avvicina leggermente il telefono", pt: "Aproxime um pouco o celular", ja: "スマホを少し近づけてください", ko: "휴대폰을 조금 더 가까이 대세요", zh: "请将手机稍微拿近一点", ar: "قرّب الهاتف قليلاً", sk: "Priblíž telefón trochu bližšie", cs: "Přibliž telefon trochu blíž", pl: "Przybliż telefon nieco bliżej")
        case .alignFarther:
            return pick(lang, en: "Move the phone slightly FARTHER", es: "Aleja el teléfono un poco más", fr: "Éloignez légèrement le téléphone", de: "Halte das Handy etwas WEITER weg", it: "Allontana leggermente il telefono", pt: "Afaste um pouco o celular", ja: "スマホを少し離してください", ko: "휴대폰을 조금 더 멀리 두세요", zh: "请将手机稍微拿远一点", ar: "أبعد الهاتف قليلاً", sk: "Oddiaľ telefón trochu ďalej", cs: "Oddal telefon trochu dál", pl: "Odsuń telefon nieco dalej")
        case .alignStraighten:
            return pick(lang, en: "Face the screen straight ahead", es: "Mira de frente a la pantalla", fr: "Placez votre tête bien droite", de: "Schau gerade auf den Bildschirm", it: "Rivolgi il viso dritto allo schermo", pt: "Olhe de frente para a tela", ja: "顔を画面にまっすぐ向けてください", ko: "얼굴을 화면 정면으로 향하세요", zh: "请正对屏幕", ar: "وجّه رأسك مباشرة نحو الشاشة", sk: "Otoč hlavu rovno na displej", cs: "Otoč hlavu rovně na displej", pl: "Skieruj głowę prosto na ekran")

        // MARK: - Categories
        case .catScience:
            return pick(lang, en: "Science", es: "Ciencia", fr: "Science", de: "Wissenschaft", it: "Scienza", pt: "Ciência", ja: "科学", ko: "과학", zh: "科学", ar: "العلوم", sk: "Veda", cs: "Věda", pl: "Nauka")
        case .catHistory:
            return pick(lang, en: "History", es: "Historia", fr: "Histoire", de: "Geschichte", it: "Storia", pt: "História", ja: "歴史", ko: "역사", zh: "历史", ar: "التاريخ", sk: "História", cs: "Historie", pl: "Historia")
        case .catNature:
            return pick(lang, en: "Nature", es: "Naturaleza", fr: "Nature", de: "Natur", it: "Natura", pt: "Natureza", ja: "自然", ko: "자연", zh: "自然", ar: "الطبيعة", sk: "Príroda", cs: "Příroda", pl: "Przyroda")
        case .catGeography:
            return pick(lang, en: "Geography", es: "Geografía", fr: "Géographie", de: "Geografie", it: "Geografia", pt: "Geografia", ja: "地理", ko: "지리", zh: "地理", ar: "الجغرافيا", sk: "Geografia", cs: "Geografie", pl: "Geografia")
        case .catMath:
            return pick(lang, en: "Math", es: "Mates", fr: "Maths", de: "Mathe", it: "Mate", pt: "Mat.", ja: "数学", ko: "수학", zh: "数学", ar: "رياضيات", sk: "Matematika", cs: "Matematika", pl: "Matematyka")
        case .categoriesTitle:
            return pick(lang, en: "Topics", es: "Temas", fr: "Thèmes", de: "Themen", it: "Temi", pt: "Temas", ja: "トピック", ko: "주제", zh: "主题", ar: "المواضيع", sk: "Témy otázok", cs: "Témata otázek", pl: "Tematy pytań")

        // MARK: - Onboarding & Privacy
        case .onboardingSampleQuestion:
            return pick(lang, en: "Did Oxford exist before the Aztecs?", es: "¿Existió Oxford antes que los aztecas?", fr: "Oxford existait-il avant les Aztèques ?", de: "Gab es Oxford vor den Azteken?", it: "Oxford esisteva prima degli Aztechi?", pt: "Oxford existiu antes dos astecas?", ja: "オックスフォード大学はアステカ帝国より古い？", ko: "옥스퍼드 대학이 아즈텍 제국보다 오래됐을까?", zh: "牛津大学比阿兹特克帝国更早建立吗？", ar: "هل تأسست أكسفورد قبل إمبراطورية الأزتيك؟", sk: "Existoval Oxford skôr než Aztékovia?", cs: "Existoval Oxford dříve než Aztékové?", pl: "Czy Oxford istniał przed Aztekami?")
        case .onboardingTitle:
            return pick(lang, en: "Answer by Looking Past Your Screen", es: "Responde mirando fuera de la pantalla", fr: "Répondez en regardant hors de l'écran", de: "Antworte mit einem Blick am Display vorbei", it: "Rispondi guardando oltre lo schermo", pt: "Responda olhando além da tela", ja: "画面の外を見て答える目の休憩", ko: "화면 밖을 바라보며 답하는 눈 휴식", zh: "看向屏幕外作答，轻松护眼", ar: "أجب بالنظر خارج الشاشة", sk: "Odpovedaj pohľadom mimo displej", cs: "Odpovídej pohledem mimo displej", pl: "Odpowiadaj wzrokiem poza ekran")
        case .onboardingSubtitle:
            return pick(lang, en: "Look LEFT for NO, RIGHT for YES. A 2-minute eye stretch disguised as smart trivia.", es: "Mira IZQ para NO, DER para SÍ. Un descanso ocular de 2 min con preguntas curiosas.", fr: "Regardez à GAUCHE pour NON, à DROITE pour OUI. Une pause visuelle intelligente de 2 min.", de: "Schau LINKS für NEIN, RECHTS für JA. 2 Minuten Augen-Entspannung als cleveres Quiz.", it: "Guarda a SINISTRA per NO, a DESTRA per SÌ. 2 minuti di pausa occhi con quiz intelligenti.", pt: "Olhe ESQ para NÃO, DIR para SIM. Uma pausa ocular de 2 min com curiosidades.", ja: "左で「いいえ」、右で「はい」。2分間の目のストレッチ×知的好奇心クイズ。", ko: "왼쪽은 아니오, 오른쪽은 예. 똑똑한 퀴즈로 즐기는 2분 눈 스트레칭.", zh: "向左看表示“否”，向右看表示“是”。2分钟趣味问答，轻松放松双眼。", ar: "انظر يساراً لـ لا ويميناً لـ نعم. استراحة ذكية للعينين لمدة دقيقتين.", sk: "Vľavo = NIE, vpravo = ÁNO. 2-minútová očná gymnastika maskovaná ako chytrý kvíz.", cs: "Vlevo = NE, vpravo = ANO. 2minutová oční gymnastika jako chytrý kvíz.", pl: "Lewo = NIE, prawo = TAK. 2-minutowa gimnastyka oczu jako mądry quiz.")
        case .privacyCardTitle:
            return pick(lang, en: "100% On-Device Camera Privacy", es: "Privacidad 100 % en tu dispositivo", fr: "Confidentialité 100 % sur l'appareil", de: "100 % lokal auf deinem iPhone", it: "Privacy 100% sul dispositivo", pt: "Privacidade 100% no dispositivo", ja: "100% 端末内処理で安心プライバシー", ko: "100% 기기 내 처리로 안전한 프라이버시", zh: "100% 本地处理，守护隐私", ar: "خصوصية 100% على جهازك", sk: "100 % súkromie priamo v iPhone", cs: "100 % soukromí přímo v iPhonu", pl: "100% prywatności na Twoim iPhonie")
        case .privacyCardBody:
            return pick(lang, en: "TrueDepth detects only left/right eye direction directly on your iPhone. No video or photos are ever recorded, stored, or sent anywhere.", es: "TrueDepth solo detecta la dirección izquierda/derecha en tu iPhone. Nunca se graba, guarda ni envía ningún vídeo o foto.", fr: "TrueDepth détecte uniquement le regard gauche/droite sur votre iPhone. Aucune vidéo ni photo n'est enregistrée ou envoyée.", de: "TrueDepth erkennt nur deine Blickrichtung direkt auf dem iPhone. Es werden niemals Videos oder Fotos gespeichert oder übertragen.", it: "TrueDepth rileva solo lo sguardo sinistra/destra sul tuo iPhone. Nessun video o foto viene mai registrato o inviato.", pt: "O TrueDepth detecta apenas a direção do olhar no seu iPhone. Nenhum vídeo ou foto é gravado, salvo ou enviado.", ja: "TrueDepthは左右の視線方向のみを端末内で検出します。映像や写真の録画・保存・送信は一切行いません。", ko: "TrueDepth는 기기 내에서 좌우 시선 방향만 감지합니다. 영상이나 사진은 절대 녹화·저장·전송되지 않습니다.", zh: "TrueDepth 仅在本地识别左右视线方向，绝不录制、保存或上传任何视频和照片。", ar: "تكتشف كاميرا TrueDepth اتجاه النظر فقط على جهازك. لا يتم تسجيل أو حفظ أو إرسال أي فيديو أو صور.", sk: "TrueDepth sleduje iba smer pohľadu priamo v tvojom iPhone. Žiadne video ani fotky sa neukladajú ani nikam neodosielajú.", cs: "TrueDepth sleduje pouze směr pohledu přímo ve tvém iPhonu. Žádné video ani fotky se neukládají ani nikam neodesílají.", pl: "TrueDepth wykrywa jedynie kierunek wzroku lokalnie na iPhonie. Żadne wideo ani zdjęcia nie są zapisywane ani wysyłane.")
        case .privacyPillOnDevice:
            return pick(lang, en: "On-Device Only", es: "Solo en dispositivo", fr: "Sur l'appareil", de: "Nur lokal", it: "Solo su iPhone", pt: "Só no aparelho", ja: "端末内処理", ko: "기기 내 처리", zh: "仅限本地", ar: "على الجهاز فقط", sk: "Len v iPhone", cs: "Jen v iPhonu", pl: "Tylko lokalnie")
        case .privacyPillNoVideo:
            return pick(lang, en: "No Video Saved", es: "Sin grabar vídeo", fr: "Aucune vidéo", de: "Kein Video", it: "Nessun video", pt: "Sem vídeo", ja: "録画なし", ko: "녹화 없음", zh: "不录视频", ar: "بدون تسجيل", sk: "Žiadne video", cs: "Žádné video", pl: "Brak nagrań")
        case .privacyBadgeShort:
            return pick(lang, en: "100% On-Device • Zero Video Stored", es: "100 % local • Sin grabar vídeo", fr: "100 % local • Aucune vidéo stockée", de: "100 % lokal • Kein Video gespeichert", it: "100% locale • Nessun video salvato", pt: "100% local • Nenhum vídeo salvo", ja: "100% 端末内処理・録画なし", ko: "100% 기기 내 처리 • 녹화 없음", zh: "100% 本地处理 • 绝不存视频", ar: "100% محلي • لا يُحفظ أي فيديو", sk: "100 % v iPhone • Žiadne video sa neukladá", cs: "100 % v iPhonu • Žádné video se neukládá", pl: "100% lokalnie • Brak zapisu wideo")
        case .cameraDeniedHint:
            return pick(lang, en: "Camera access is turned off. Enable it in iOS Settings to use hands-free eye tracking.", es: "El acceso a la cámara está desactivado. Actívalo en Ajustes de iOS.", fr: "L'accès à la caméra est désactivé. Activez-le dans les Réglages iOS.", de: "Kamerazugriff ist deaktiviert. Aktiviere ihn in den iOS-Einstellungen.", it: "Accesso fotocamera disattivato. Attivalo nelle Impostazioni iOS.", pt: "O acesso à câmera está desativado. Ative nos Ajustes do iOS.", ja: "カメラへのアクセスがオフです。iOSの設定から許可してください。", ko: "카메라 접근이 꺼져 있습니다. iOS 설정에서 허용해 주세요.", zh: "相机权限已关闭，请在 iOS 设置中开启以使用视线追踪。", ar: "تم إيقاف إذن الكاميرا. فعّله من إعدادات iOS.", sk: "Prístup ku kamere je vypnutý. Povoľ ho v Nastaveniach iOS pre sledovanie pohľadu.", cs: "Přístup ke kameře je vypnutý. Povol ho v Nastavení iOS pro sledování pohledu.", pl: "Dostęp do kamery jest wyłączony. Włącz go w Ustawieniach iOS.")
        case .openSettings:
            return pick(lang, en: "Open iOS Settings", es: "Abrir Ajustes de iOS", fr: "Ouvrir Réglages iOS", de: "iOS-Einstellungen öffnen", it: "Apri Impostazioni iOS", pt: "Abrir Ajustes do iOS", ja: "iOS設定を開く", ko: "iOS 설정 열기", zh: "打开 iOS 设置", ar: "فتح إعدادات iOS", sk: "Otvoriť Nastavenia iOS", cs: "Otevřít Nastavení iOS", pl: "Otwórz Ustawienia iOS")
        case .onboardingCTA:
            return pick(lang, en: "Allow Camera & Try First Break", es: "Permitir cámara y empezar", fr: "Autoriser la caméra et essayer", de: "Kamera erlauben & starten", it: "Consenti fotocamera e inizia", pt: "Permitir câmera e começar", ja: "カメラを許可して休憩を始める", ko: "카메라 허용 후 첫 휴식 시작", zh: "允许相机并开始首次护眼", ar: "السماح بالكاميرا وبدء الاستراحة", sk: "Povoliť kameru a skúsiť 1. pauzu", cs: "Povolit kameru a zkusit 1. pauzu", pl: "Zezwól na kamerę i zacznij")
        case .onboardingLater:
            return pick(lang, en: "Explore Home First", es: "Ver inicio primero", fr: "Explorer l'accueil", de: "Erst Startseite ansehen", it: "Esplora prima la home", pt: "Explorar início primeiro", ja: "まずホーム画面を見る", ko: "먼저 홈 화면 둘러보기", zh: "先看看主页", ar: "استكشف الرئيسية أولاً", sk: "Najprv otvoriť úvod", cs: "Nejprve otevřít úvod", pl: "Najpierw zobacz ekran główny")
        case .trueDepthRequiredTitle:
            return pick(lang, en: "Face ID iPhone Required", es: "Requiere iPhone con Face ID", fr: "iPhone avec Face ID requis", de: "iPhone mit Face ID erforderlich", it: "Richiede iPhone con Face ID", pt: "Requer iPhone com Face ID", ja: "Face ID対応iPhoneが必要です", ko: "Face ID 지원 iPhone 필요", zh: "需要配备面容 ID 的 iPhone", ar: "يتطلب iPhone مزود بـ Face ID", sk: "Vyžaduje iPhone s Face ID", cs: "Vyžaduje iPhone s Face ID", pl: "Wymagany iPhone z Face ID")
        case .trueDepthRequiredBody:
            return pick(lang, en: "iLoveEyes uses the front TrueDepth sensor for accurate, 100% on-device eye-gaze detection. Please run it on an iPhone with Face ID.", es: "iLoveEyes utiliza el sensor frontal TrueDepth para detectar tu mirada de forma precisa y 100 % local.", fr: "iLoveEyes utilise le capteur frontal TrueDepth pour une détection précise du regard 100 % locale.", de: "iLoveEyes nutzt den TrueDepth-Sensor für präzise, 100 % lokale Blickerkennung. Bitte auf einem iPhone mit Face ID verwenden.", it: "iLoveEyes usa il sensore frontale TrueDepth per rilevare lo sguardo con precisione e 100% in locale.", pt: "O iLoveEyes usa o sensor frontal TrueDepth para detecção precisa do olhar 100% local.", ja: "iLoveEyesは正確な端末内視線検出のために前面TrueDepthセンサーを使用します。Face ID対応iPhoneでご利用ください。", ko: "iLoveEyes는 정확한 기기 내 시선 감지를 위해 전면 TrueDepth 센서를 사용합니다. Face ID 지원 iPhone에서 이용해 주세요.", zh: "iLoveEyes 使用前置原深感摄像头在本地精准识别视线方向，请在支持面容 ID 的 iPhone 上使用。", ar: "يستخدم iLoveEyes مستشعر TrueDepth الأمامي لاكتشاف النظرات بدقة 100% على الجهاز. يُرجى استخدامه على iPhone يدعم Face ID.", sk: "iLoveEyes používa predný TrueDepth senzor na presné sledovanie pohľadu priamo v zariadení. Spusti aplikáciu na iPhone s Face ID.", cs: "iLoveEyes používá přední TrueDepth senzor pro přesné sledování pohledu přímo v zařízení. Spusť aplikaci na iPhonu s Face ID.", pl: "iLoveEyes używa przedniego czujnika TrueDepth do dokładnego wykrywania wzroku lokalnie. Uruchom aplikację na iPhonie z Face ID.")

        // MARK: - Daily Goal, Streak & Reminders
        case .todayBreaks:
            return pick(lang, en: "Today's breaks", es: "Pausas hoy", fr: "Pauses aujourd'hui", de: "Pausen heute", it: "Pause oggi", pt: "Pausas hoje", ja: "今日の休憩", ko: "오늘의 휴식", zh: "今日护眼", ar: "استراحات اليوم", sk: "Dnešné pauzy", cs: "Dnešní pauzy", pl: "Dzisiejsze przerwy")
        case .workdayStreak:
            return pick(lang, en: "Workday streak", es: "Racha laboral", fr: "Série semaine", de: "Werktags-Serie", it: "Serie lavorativa", pt: "Sequência útil", ja: "平日ストリーク", ko: "평일 연속 기록", zh: "工作日连续", ar: "سلسلة أيام العمل", sk: "Pracovná séria", cs: "Pracovní série", pl: "Seria robocza")
        case .dailyGoalLabel:
            return pick(lang, en: "Daily eye-break goal", es: "Meta diaria de pausas", fr: "Objectif quotidien", de: "Tagesziel (Pausen)", it: "Obiettivo giornaliero", pt: "Meta diária", ja: "1日の休憩目標", ko: "일일 휴식 목표", zh: "每日护眼目标", ar: "هدف الاستراحات اليومي", sk: "Denný cieľ pauz", cs: "Denní cíl pauz", pl: "Dzienny cel przerw")
        case .remindersSection:
            return pick(lang, en: "Break Reminders", es: "Recordatorios", fr: "Rappels de pause", de: "Pausen-Erinnerungen", it: "Promemoria pause", pt: "Lembretes de pausa", ja: "休憩リマインダー", ko: "휴식 알림", zh: "护眼提醒", ar: "تذكيرات الاستراحة", sk: "Pripomienky pauz", cs: "Připomínky pauz", pl: "Przypomnienia o przerwach")
        case .remindersEnable:
            return pick(lang, en: "Remind me during work", es: "Recordar en horario laboral", fr: "Rappeler au travail", de: "Bei der Arbeit erinnern", it: "Ricordamelo al lavoro", pt: "Lembrar no trabalho", ja: "仕事中に通知する", ko: "업무 중 알림 받기", zh: "工作时段定时提醒", ar: "ذكّرني أثناء العمل", sk: "Pripomínať počas práce", cs: "Připomínat během práce", pl: "Przypominaj w pracy")
        case .remindersInterval:
            return pick(lang, en: "Every", es: "Cada", fr: "Toutes les", de: "Alle", it: "Ogni", pt: "A cada", ja: "間隔", ko: "간격", zh: "间隔", ar: "كل", sk: "Interval", cs: "Interval", pl: "Co")
        case .remindersWorkHours:
            return pick(lang, en: "Work hours", es: "Horario laboral", fr: "Heures de travail", de: "Arbeitszeit", it: "Orario di lavoro", pt: "Horário de trabalho", ja: "稼働時間", ko: "업무 시간", zh: "工作时间", ar: "ساعات العمل", sk: "Pracovný čas", cs: "Pracovní doba", pl: "Godziny pracy")
        case .remindersWeekdaysOnly:
            return pick(lang, en: "Weekdays only (Mon–Fri)", es: "Solo lunes a viernes", fr: "Jours ouvrés (Lun–Ven)", de: "Nur werktags (Mo–Fr)", it: "Solo lun–ven", pt: "Apenas seg–sex", ja: "平日のみ（月〜金）", ko: "평일만 (월–금)", zh: "仅工作日（周一至周五）", ar: "أيام العمل فقط", sk: "Len pracovné dni (Po–Pi)", cs: "Jen pracovní dny (Po–Pá)", pl: "Tylko dni robocze (Pn–Pt)")
        case .remindersSnooze10:
            return pick(lang, en: "Snooze next break (+10 min)", es: "Posponer 10 min", fr: "Reporter de 10 min", de: "10 Min. schlummern", it: "Posticipa di 10 min", pt: "Adiar 10 min", ja: "10分スヌーズ", ko: "10분 미루기", zh: "稍后提醒 (+10分钟)", ar: "غفوة 10 دقائق", sk: "Odložiť o 10 min (Snooze)", cs: "Odložit o 10 min (Snooze)", pl: "Drzemka +10 min")
        case .remindersSnoozeConfirmed:
            return pick(lang, en: "Snoozed for 10 min", es: "Pospuesto 10 min", fr: "Reporté de 10 min", de: "Um 10 Min. verschoben", it: "Posticipato di 10 min", pt: "Adiado por 10 min", ja: "10分後に通知します", ko: "10분 뒤로 미뤄졌습니다", zh: "已延后 10 分钟", ar: "تم التأجيل 10 دقائق", sk: "Odložené o 10 minút", cs: "Odloženo o 10 minut", pl: "Przesunięto o 10 min")
        case .notifActionStart:
            return pick(lang, en: "Start 2-Min Break", es: "Iniciar pausa (2 min)", fr: "Lancer la pause (2 min)", de: "2-Min-Pause starten", it: "Avvia pausa (2 min)", pt: "Iniciar pausa (2 min)", ja: "2分間の休憩を開始", ko: "2분 휴식 시작", zh: "开始2分钟护眼", ar: "ابدأ استراحة دقيقتين", sk: "Spustiť 2-min pauzu", cs: "Spustit 2min pauzu", pl: "Rozpocznij 2-min przerwę")
        case .notifActionSnooze10:
            return pick(lang, en: "Snooze 10 min", es: "Posponer 10 min", fr: "Reporter 10 min", de: "10 Min. später", it: "Tra 10 min", pt: "Adiar 10 min", ja: "10分後", ko: "10분 미루기", zh: "10分钟后", ar: "تأجيل 10 د", sk: "Snooze +10 min", cs: "Snooze +10 min", pl: "Drzemka +10 min")
        case .notifActionSnooze30:
            return pick(lang, en: "Snooze 30 min", es: "Posponer 30 min", fr: "Reporter 30 min", de: "30 Min. später", it: "Tra 30 min", pt: "Adiar 30 min", ja: "30分後", ko: "30분 미루기", zh: "30分钟后", ar: "تأجيل 30 د", sk: "Snooze +30 min", cs: "Snooze +30 min", pl: "Drzemka +30 min")
        case .notifTitle:
            return pick(lang, en: "Time for a 2-Min Eye Break", es: "Hora de tu pausa visual", fr: "L'heure de votre pause oculaire", de: "Zeit für eine 2-Min-Augenpause", it: "Ora della pausa per gli occhi", pt: "Hora da sua pausa ocular", ja: "2分間の目の休憩タイム", ko: "2분 눈 휴식 시간입니다", zh: "该让眼睛休息 2 分钟啦", ar: "حان وقت استراحة عينيك", sk: "Čas na 2-min očnú pauzu", cs: "Čas na 2min oční pauzu", pl: "Czas na 2-min przerwę dla oczu")
        case .notifSnoozedTitle:
            return pick(lang, en: "Ready for Your Eye Break?", es: "¿Listo para tu pausa visual?", fr: "Prêt pour votre pause oculaire ?", de: "Bereit für deine Augenpause?", it: "Pronto per la pausa occhi?", pt: "Pronto para sua pausa ocular?", ja: "目の休憩の準備はできましたか？", ko: "눈 휴식할 준비 되셨나요?", zh: "准备好休息双眼了吗？", ar: "هل أنت مستعد لاستراحة عينيك؟", sk: "Pripravený na očnú pauzu?", cs: "Připraven na oční pauzu?", pl: "Gotowy na przerwę dla oczu?")
        case .notifBody:
            return pick(lang, en: "Look away from your monitor and answer 8 smart Yes/No questions with your eyes.", es: "Aparta la vista del monitor y responde 8 preguntas con tus ojos.", fr: "Quittez l'écran des yeux et répondez à 8 questions du regard.", de: "Schau vom Monitor weg und beantworte 8 clevere Fragen mit den Augen.", it: "Stacca gli occhi dal monitor e rispondi a 8 domande con lo sguardo.", pt: "Desvie o olhar do monitor e responda 8 perguntas com os olhos.", ja: "モニターから目を離し、視線で8問のクイズに答えてリフレッシュ。", ko: "모니터에서 눈을 떼고 시선으로 8개의 퀴즈에 답해 보세요.", zh: "离开电脑屏幕，用视线回答 8 道趣味问答放松双眼。", ar: "أبعد نظرك عن الشاشة وأجب عن 8 أسئلة ذكية بعينيك.", sk: "Odtrhni oči od monitora a odpovedz pohľadom na 8 zaujímavých otázok.", cs: "Odtrhni oči od monitoru a odpověz pohledem na 8 zajímavých otázek.", pl: "Oderwij wzrok od monitora i odpowiedz oczami na 8 ciekawych pytań.")

        // MARK: - iLoveRead Cross-Promo
        case .promoSectionTitle:
            return pick(lang, en: "More from Developer", es: "Más del desarrollador", fr: "Plus du développeur", de: "Mehr vom Entwickler", it: "Altro dallo sviluppatore", pt: "Mais do desenvolvedor", ja: "開発者の他のアプリ", ko: "개발자의 다른 앱", zh: "开发者的更多应用", ar: "المزيد من المطور", sk: "Viac od autora", cs: "Více od autora", pl: "Więcej od autora")
        case .promoMoreFromDev:
            return pick(lang, en: "Companion App", es: "App hermana", fr: "App associée", de: "Partner-App", it: "App sorella", pt: "App parceiro", ja: "姉妹アプリ", ko: "자매 앱", zh: "同系列应用", ar: "تطبيق شقيق", sk: "Od autora", cs: "Od autora", pl: "Od autora")
        case .promoILoveReadBody:
            return pick(lang, en: "Rested eyes? Read foreign-language books with instant translation & audio.", es: "¿Ojos descansados? Lee libros en otros idiomas con traducción y audio.", fr: "Yeux reposés ? Lisez des livres en langue étrangère avec traduction et audio.", de: "Augen entspannt? Lies fremdsprachige Bücher mit Übersetzung & Audio.", it: "Occhi riposati? Leggi libri in lingua straniera con traduzione e audio.", pt: "Olhos descansados? Leia livros em outros idiomas com tradução e áudio.", ja: "目がスッキリしたら、翻訳＆音声付きで洋書を快適に読書。", ko: "눈이 편안해졌나요? 번역과 오디오로 원서 읽기를 즐겨보세요.", zh: "双眼放松了？用即时翻译和朗读畅读外语原版书。", ar: "هل استراحت عيناك؟ اقرأ الكتب الأجنبية بترجمة فورية وصوت.", sk: "Oddýchnuté oči? Čítaj cudzojazyčné knihy s prekladom a audiom.", cs: "Odpočinuté oči? Čti cizojazyčné knihy s překladem a audiem.", pl: "Wypoczęte oczy? Czytaj książki w obcych językach z tłumaczeniem i audio.")

        // MARK: - Accessibility
        case .pauseAction:
            return pick(lang, en: "Pause", es: "Pausar", fr: "Pause", de: "Pausieren", it: "Pausa", pt: "Pausar", ja: "一時停止", ko: "일시정지", zh: "暂停", ar: "إيقاف مؤقت", sk: "Pozastaviť", cs: "Pozastavit", pl: "Wstrzymaj")
        case .endSessionAction:
            return pick(lang, en: "End session", es: "Terminar sesión", fr: "Terminer", de: "Sitzung beenden", it: "Termina sessione", pt: "Encerrar sessão", ja: "セッションを終了", ko: "세션 종료", zh: "结束训练", ar: "إنهاء الجلسة", sk: "Ukončiť sedenie", cs: "Ukončit sezení", pl: "Zakończ sesję")

        // MARK: - Animated Tutorial & 5s Live Gaze Test
        case .tutorialDistanceLabel:
            return pick(lang, en: "Focus 2+ m past phone", es: "Enfoca a 2+ m fuera", fr: "Regardez à 2+ m au loin", de: "2+ m am Handy vorbei", it: "Guarda 2+ m oltre", pt: "Foque 2+ m além", ja: "2m以上遠くを見る", ko: "2m 이상 멀리 보기", zh: "看向 2 米外远处", ar: "ركّز على بُعد 2+ متر", sk: "Zaostri 2+ m za mobil", cs: "Zaostři 2+ m za mobil", pl: "Patrz 2+ m za telefon")
        case .tutorialFarFocusCaption:
            return pick(lang, en: "Don't just glance at the screen edge — focus 2+ meters past the phone to relax your eye muscles.", es: "No mires solo el borde: enfoca a 2+ metros más allá del teléfono para relajar los ojos.", fr: "Ne regardez pas le bord : fixez à 2+ mètres au-delà du téléphone pour détendre vos yeux.", de: "Schau nicht nur an den Rand – fokussiere 2+ Meter am Handy vorbei, um deine Augen zu entspannen.", it: "Non guardare il bordo: metti a fuoco 2+ metri oltre il telefono per rilassare gli occhi.", pt: "Não olhe só a borda: foque 2+ metros além do celular para relaxar os músculos oculares.", ja: "画面の端ではなく、スマホの2m以上先を見ることで目の筋肉がほぐれます。", ko: "화면 끝이 아니라 휴대폰 너머 2m 이상 멀리 바라봐야 눈 근육이 풀립니다.", zh: "不要只看屏幕边缘，请将视线聚焦到手机外 2 米以上的远处以放松眼肌。", ar: "لا تنظر لحافة الشاشة فقط — ركّز على بُعد أكثر من مترين خلف الهاتف لإراحة عضلات عينيك.", sk: "Nepozeraj len na okraj displeja — zaostri 2+ metre mimo mobil, nech si oddýchnu zaostrovacie svaly.", cs: "Nedívej se jen na okraj displeje — zaostři 2+ metry mimo mobil, ať si odpočinou zaostřovací svaly.", pl: "Nie patrz na krawędź ekranu — skup wzrok 2+ metry za telefonem, by rozluźnić mięśnie oczu.")
        case .tutorialTipDistance:
            return pick(lang, en: "Focus far past the phone (2+ m) so your ciliary focusing muscles truly release screen tension.", es: "Enfoca lejos del teléfono (2+ m) para liberar la tensión ocular de la pantalla.", fr: "Fixez au loin (2+ m) pour relâcher la tension des muscles d'accommodation.", de: "Fokussiere weit am Handy vorbei (2+ m), damit sich die Augenmuskeln wirklich entspannen.", it: "Metti a fuoco lontano (2+ m) per sciogliere la tensione oculare dello schermo.", pt: "Foque longe do celular (2+ m) para aliviar a tensão ocular da tela.", ja: "2m以上遠くを見ることで、画面によるピント調節筋の緊張をほぐします。", ko: "2m 이상 멀리 바라보면 화면으로 긴장된 눈의 초점 근육이 진정됩니다.", zh: "远眺手机外 2 米以上处，真正放松长期盯屏紧绷的睫状肌。", ar: "التركيز على مسافة تزيد عن مترين يريح عضلات التركيز المجهدة من الشاشة.", sk: "Zaostruj do diaľky (2+ m za mobil), aby sa naozaj uvoľnili zaostrovacie svaly oka.", cs: "Zaostřuj do dálky (2+ m za mobil), aby se skutečně uvolnily zaostřovací svaly oka.", pl: "Skupiaj wzrok w oddali (2+ m za telefonem), aby rozluźnić mięśnie akomodacji.")
        case .try5sGazeTest:
            return pick(lang, en: "Run 5-Second Live Gaze Test", es: "Probar test visual de 5 s", fr: "Tester le regard (5 s)", de: "5-Sekunden-Blicktest starten", it: "Avvia test sguardo (5 s)", pt: "Fazer teste de olhar (5 s)", ja: "5秒ライブ視線テストを試す", ko: "5초 실시간 시선 테스트", zh: "开始 5 秒实时视线测试", ar: "تجربة اختبار النظر (5 ثوانٍ)", sk: "Spustiť 5-sekundový živý test", cs: "Spustit 5sekundový živý test", pl: "Uruchom 5-sekundowy test wzroku")
        case .gazeTestBadge:
            return pick(lang, en: "5-SECOND LIVE TEST", es: "TEST EN VIVO (5 S)", fr: "TEST EN DIRECT (5 S)", de: "5-SEKUNDEN-TEST", it: "TEST RAPIDO (5 S)", pt: "TESTE AO VIVO (5 S)", ja: "5秒ライブテスト", ko: "5초 실시간 테스트", zh: "5 秒实时测试", ar: "اختبار مباشر (5 ثوانٍ)", sk: "5-SEKUNDOVÝ ŽIVÝ TEST", cs: "5SEKUNDOVÝ ŽIVÝ TEST", pl: "5-SEKUNDOWY TEST")
        case .gazeTestLookLeft:
            return pick(lang, en: "Look FAR LEFT past your phone…", es: "Mira LEJOS A LA IZQUIERDA fuera del móvil…", fr: "Regardez LOIN À GAUCHE hors de l'écran…", de: "Schau WEIT LINKS am Handy vorbei…", it: "Guarda LONTANO A SINISTRA oltre il telefono…", pt: "Olhe LONGE À ESQUERDA além do celular…", ja: "スマホの遠く左側を見てください…", ko: "휴대폰 너머 왼쪽 멀리 보세요…", zh: "请看向手机左侧远处…", ar: "انظر بعيداً إلى اليسار خارج الهاتف…", sk: "Pozri ĎALEKO VĽAVO mimo mobil…", cs: "Podívej se DALEKO VLEVO mimo mobil…", pl: "Spójrz DALEKO W LEWO poza telefon…")
        case .gazeTestLookRight:
            return pick(lang, en: "Great! Now look FAR RIGHT past your phone…", es: "¡Genial! Ahora mira LEJOS A LA DERECHA…", fr: "Super ! Maintenant LOIN À DROITE…", de: "Super! Jetzt WEIT RECHTS am Handy vorbei…", it: "Ottimo! Ora guarda LONTANO A DESTRA…", pt: "Ótimo! Agora olhe LONGE À DIREITA…", ja: "バッチリ！次は遠く右側を見てください…", ko: "잘했어요! 이제 오른쪽 멀리 보세요…", zh: "很好！现在看向手机右侧远处…", ar: "رائع! الآن انظر بعيداً إلى اليمين…", sk: "Super! Teraz pozri ĎALEKO VPRAVO mimo mobil…", cs: "Super! Teď se podívej DALEKO VPRAVO mimo mobil…", pl: "Świetnie! Teraz spójrz DALEKO W PRAWO…")
        case .gazeTestDone:
            return pick(lang, en: "All set! Starting your first break…", es: "¡Listo! Iniciando tu primera pausa…", fr: "Parfait ! Lancement de votre pause…", de: "Perfekt! Deine Pause startet gleich…", it: "Tutto pronto! Avvio della pausa…", pt: "Tudo pronto! Iniciando sua pausa…", ja: "準備完了！最初の休憩を始めます…", ko: "준비 완료! 첫 번째 휴식을 시작합니다…", zh: "准备就绪！正在开始你的第一次护眼休息…", ar: "كل شيء جاهز! جارٍ بدء الاستراحة…", sk: "Výborne! Spúšťame tvoju prvú pauzu…", cs: "Výborně! Spouštíme tvou první pauzu…", pl: "Gotowe! Rozpoczynamy pierwszą przerwę…")

        // MARK: - About & Non-Medical Disclaimer
        case .aboutSectionTitle:
            return pick(lang, en: "About & Privacy", es: "Acerca de y Privacidad", fr: "À propos et Confidentialité", de: "Über & Datenschutz", it: "Info e Privacy", pt: "Sobre e Privacidade", ja: "アプリ情報とプライバシー", ko: "정보 및 개인정보 보호", zh: "关于与隐私", ar: "حول التطبيق والخصوصية", sk: "O aplikácii a súkromie", cs: "O aplikaci a soukromí", pl: "O aplikacji i prywatność")
        case .disclaimerText:
            return pick(lang, en: "iLoveEyes is a general wellness and screen-break companion designed to encourage regular breaks from screens. It is not a medical device and does not diagnose, treat, cure, or prevent any eye condition or disease.", es: "iLoveEyes es una app de bienestar y pausas visuales. No es un dispositivo médico ni diagnostica, trata ni previene enfermedades oculares.", fr: "iLoveEyes est une application de bien-être et de pauses visuelles. Ce n'est pas un dispositif médical et elle ne diagnostique ni ne traite aucune pathologie.", de: "iLoveEyes ist ein Wellness- und Bildschirmpausen-Begleiter. Die App ist kein Medizinprodukt und dient nicht der Diagnose, Behandlung oder Vorbeugung von Augenerkrankungen.", it: "iLoveEyes è un'app di benessere per pause dallo schermo. Non è un dispositivo medico e non diagnostica, cura o previene patologie oculari.", pt: "O iLoveEyes é um companheiro de bem-estar para pausas de tela. Não é um dispositivo médico e não diagnostica, trata ou previne doenças oculares.", ja: "iLoveEyesは画面からの休憩を促すウェルネスアプリです。医療機器ではなく、眼疾患の診断・治療・予防を目的としたものではありません。", ko: "iLoveEyes는 화면 휴식을 돕는 일반 웰니스 앱입니다. 의료 기기가 아니며 안과 질환을 진단, 치료 또는 예방하지 않습니다.", zh: "iLoveEyes 是一款促进规律用眼休息的健康伴侣应用，并非医疗器械，不用于诊断、治疗或预防任何眼部疾病。", ar: "iLoveEyes هو تطبيق عافية عام لتشجيع الاستراحة من الشاشات، وليس جهازاً طبياً ولا يهدف لتشخيص أو علاج أي حالة صحية.", sk: "iLoveEyes je wellness a screen-break spoločník na podporu pravidelných prestávok od monitora. Nie je zdravotníckou pomôckou a neslúži na diagnostiku, liečbu ani prevenciu očných ochorení.", cs: "iLoveEyes je wellness a screen-break společník pro podporu pravidelných přestávek od monitoru. Není zdravotnickým prostředkem a neslouží k diagnostice, léčbě ani prevenci očních onemocnění.", pl: "iLoveEyes to aplikacja wellness wspierająca regularne przerwy od ekranu. Nie jest wyrobem medycznym i nie służy do diagnozowania ani leczenia chorób oczu.")
        }
    }

    private static func pick(
        _ lang: AppLanguage,
        en: String, es: String, fr: String, de: String, it: String, pt: String,
        ja: String, ko: String, zh: String, ar: String, sk: String, cs: String, pl: String
    ) -> String {
        switch lang {
        case .en: return en
        case .es: return es
        case .fr: return fr
        case .de: return de
        case .it: return it
        case .pt: return pt
        case .ja: return ja
        case .ko: return ko
        case .zhHans: return zh
        case .ar: return ar
        case .sk: return sk
        case .cs: return cs
        case .pl: return pl
        }
    }
}
