import AVKit
import AVFoundation
import ActivityKit
import SwiftUI
import StoreKit
import UIKit
import SafariServices
import UniformTypeIdentifiers
import UserNotifications
import CoreHaptics

#if canImport(GoogleSignIn)
import GoogleSignIn
#endif

private extension Notification.Name {
    static let levelUpLucyMessageRequested = Notification.Name("levelUpLucyMessageRequested")
}

enum LevelUpLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case spanish = "es"
    case german = "de"
    case french = "fr"
    case czech = "cs"
    case portuguese = "pt"

    static let storageKey = "level_up_selected_language"

    var id: String { rawValue }

    static var defaultLanguage: LevelUpLanguage {
        preferredSystemLanguage ?? .english
    }

    static var storedLanguage: LevelUpLanguage? {
        guard let rawValue = UserDefaults.standard.string(forKey: storageKey) else { return nil }
        return LevelUpLanguage(rawValue: rawValue)
    }

    var localeIdentifier: String {
        switch self {
        case .english: return "en"
        case .spanish: return "es"
        case .german: return "de"
        case .french: return "fr"
        case .czech: return "cs"
        case .portuguese: return "pt"
        }
    }

    var nativeName: String {
        switch self {
        case .english: return "English"
        case .spanish: return "Español"
        case .german: return "Deutsch"
        case .french: return "Français"
        case .czech: return "Čeština"
        case .portuguese: return "Português"
        }
    }

    static var current: LevelUpLanguage {
        storedLanguage ?? defaultLanguage
    }

    private static var preferredSystemLanguage: LevelUpLanguage? {
        for identifier in Locale.preferredLanguages {
            let code = identifier
                .split(whereSeparator: { $0 == "-" || $0 == "_" })
                .first
                .map { String($0).lowercased() }

            if let code, let language = LevelUpLanguage(rawValue: code) {
                return language
            }
        }

        return nil
    }
}

private func L(_ key: String, language: LevelUpLanguage = .current) -> String {
    guard language != .english else { return key }
    return levelUpTranslations[language]?[key] ?? levelUpScreenTranslations[language]?[key] ?? key
}

private func L(_ key: String, _ values: CVarArg...) -> String {
    let language = LevelUpLanguage.current
    return String(format: L(key, language: language), locale: Locale(identifier: language.localeIdentifier), arguments: values)
}

private let levelUpTranslations: [LevelUpLanguage: [String: String]] = [
    .spanish: [
        "Home": "Inicio",
        "Goals": "Metas",
        "Future Me": "Mi yo futuro",
        "Motivate": "Motivar",
        "Lucy": "Lucy",
        "Account": "Cuenta",
        "Notifications": "Notificaciones",
        "Language": "Idioma",
        "About": "Acerca de",
        "Choose the language you want to use in level up.": "Elige el idioma que quieres usar en level up.",
        "Language changed": "Idioma cambiado",
        "level up. will use this language across supported screens.": "level up. usará este idioma en las pantallas compatibles.",
        "Apple sync is ready": "La sincronización con Apple está lista",
        "Google sync is ready": "La sincronización con Google está lista",
        "Sign in to sync your progress": "Inicia sesión para sincronizar tu progreso",
        "Choose Google or Apple to continue": "Elige Google o Apple para continuar",
        "SIGN IN METHOD": "MÉTODO DE INICIO DE SESIÓN",
        "Signed in with Apple": "Sesión iniciada con Apple",
        "Signed in with Google": "Sesión iniciada con Google",
        "Not signed in": "Sin sesión iniciada",
        "Edit name": "Editar nombre",
        "Your name": "Tu nombre",
        "Cancel": "Cancelar",
        "Save": "Guardar",
        "Done": "Listo",
        "Signing in...": "Iniciando sesión...",
        "Sign in with Google": "Iniciar sesión con Google",
        "Sign in with Apple": "Iniciar sesión con Apple",
        "Sign out": "Cerrar sesión",
        "Reset account": "Restablecer cuenta",
        "Delete account": "Eliminar cuenta",
        "Deleting account...": "Eliminando cuenta...",
        "Reset account?": "¿Restablecer cuenta?",
        "Delete account?": "¿Eliminar cuenta?",
        "Reset": "Restablecer",
        "Delete": "Eliminar",
        "This clears your app data locally and in the cloud, but keeps you signed in.": "Esto borra tus datos de la app localmente y en la nube, pero mantiene tu sesión iniciada.",
        "This permanently deletes your signed-in account when possible and clears all level up. data on this device.": "Esto elimina permanentemente tu cuenta cuando sea posible y borra todos los datos de level up. en este dispositivo.",
        "Account deletion failed. Please sign in again, then try deleting the account.": "No se pudo eliminar la cuenta. Inicia sesión de nuevo e inténtalo otra vez.",
        "Choose how Lucy can nudge you.": "Elige cómo Lucy puede darte un pequeño impulso.",
        "Messages from Lucy": "Mensajes de Lucy",
        "Morning Lucy message": "Mensaje matutino de Lucy",
        "Daily reflection reminder": "Recordatorio de reflexión diaria",
        "Vibrations": "Vibraciones",
        "level up. turns visions into goals, daily tasks and calm momentum.": "level up. convierte visiones en metas, tareas diarias e impulso tranquilo.",
        "Lucy helps you keep your future self visible through small daily actions, routines, reflections and progress tracking.": "Lucy te ayuda a mantener visible a tu yo futuro con pequeñas acciones diarias, rutinas, reflexiones y seguimiento del progreso.",
        "Privacy Policy": "Política de privacidad",
        "Today's %@" : "%@ de hoy",
        "Yesterday's %@" : "%@ de ayer",
        "Tomorrow's %@" : "%@ de mañana",
        "%@'s %@" : "%2$@ del %1$@",
        "Progress": "Progreso",
        "Tasks": "Tareas",
        "%d of %d done": "%d de %d hecho",
        "%d of %d tasks done": "%d de %d tareas hechas",
        "%d Day": "%d día",
        "Create a goal to unlock daily tasks": "Crea una meta para desbloquear tareas diarias",
        "You can do this.\nKeep going!": "Puedes hacerlo.\nSigue adelante.",
        "You're on fire 🔥 \nKeep going": "Vas con todo 🔥 \nSigue adelante",
        "Nice work, \nkeep going! 🚀": "Buen trabajo, \nsigue adelante. 🚀",
        "Day": "Día",
        "Streak": "Racha",
        "Week": "Semana",
        "Weekly": "Semanal",
        "Lucy is improving your experience": "Lucy está mejorando tu experiencia",
        "Thank you for being part of the level up. community. Your feedback helps Lucy make the app feel more personal, useful, and motivating.": "Gracias por ser parte de la comunidad de level up. Tu feedback ayuda a Lucy a hacer que la app sea más personal, útil y motivadora.",
        "Tap a star to rate level up.": "Toca una estrella para valorar level up.",
        "What could Lucy improve for you?": "¿Qué podría mejorar Lucy para ti?",
        "Tell Lucy what felt confusing, missing, or not useful.": "Cuéntale a Lucy qué fue confuso, qué faltó o qué no fue útil.",
        "Send feedback": "Enviar feedback",
        "Sending...": "Enviando...",
        "Maybe later": "Quizá más tarde",
        "Continue": "Continuar",
        "Thank you. Your feedback was sent to Lucy.": "Gracias. Tu feedback fue enviado a Lucy.",
        "Thank you. Apple may show the App Store review dialog now.": "Gracias. Apple puede mostrar ahora el diálogo de reseña del App Store.",
        "Thank you.": "Gracias.",
        "Could not send feedback. Please try again.": "No se pudo enviar el feedback. Inténtalo de nuevo.",
        "Shown on signed-in app open %d": "Mostrado al abrir la app con sesión iniciada %d",
        "Open Goals": "Abrir metas",
        "Message from Lucy": "Mensaje de Lucy",
        "Close feedback request": "Cerrar solicitud de feedback",
        "We couldn't restore your data": "No pudimos restaurar tus datos",
        "Your account is connected, but level up. could not load the saved app data yet. Try again before continuing so your goals, tasks, habits and letters stay safe.": "Tu cuenta está conectada, pero level up. aún no pudo cargar los datos guardados. Inténtalo de nuevo antes de continuar para que tus metas, tareas, hábitos y cartas estén a salvo.",
        "Try again": "Intentar de nuevo",
        "Use another account": "Usar otra cuenta",
        "Lucy, your coach": "Lucy, tu coach",
        "Just now": "Ahora mismo",
        "Skip": "Saltar",
        "Hi, I'm Lucy. I'll help you turn your vision into daily action.": "Hola, soy Lucy. Te ayudaré a convertir tu visión en acción diaria.",
        "Choose your\nlife areas.": "Elige tus\náreas de vida.",
        "Pick up to 5 areas you want to grow.": "Elige hasta 5 áreas en las que quieras crecer.",
        "You can always adjust these later.": "Siempre puedes ajustarlas más tarde.",
        "Shape your vision.": "Da forma a tu visión.",
        "Who do you want to become?": "¿En quién quieres convertirte?",
        "Meet ": "Conoce a ",
        "Time to level up.": "Hora de subir de nivel.",
        "Other": "Otro",
        "Other (your own)": "Otro (el tuyo)",
        "By continuing you agree to our": "Al continuar aceptas nuestra",
        "Sign in to": "Inicia sesión en",
        "level up.": "level up.",
        "Turn your vision": "Convierte tu visión",
        "into a": "en un",
        "plan": "plan",
        "Tap anywhere to skip": "Toca en cualquier lugar para saltar",
        "Home section": "Sección de inicio",
        "What do you want to add?": "¿Qué quieres añadir?",
        "Daily task": "Tarea diaria",
        "Routine": "Rutina",
        "Add task or routine": "Añadir tarea o rutina",
        "Add habit": "Añadir hábito",
        "Edit task": "Editar tarea",
        "Task title": "Título de la tarea",
        "Description": "Descripción",
        "Life area": "Área de vida",
        "Goal": "Meta",
        "No goal": "Sin meta",
        "Task start": "Inicio de la tarea",
        "Task end": "Fin de la tarea",
        "Task color": "Color de la tarea",
        "Save task": "Guardar tarea",
        "Routine name": "Nombre de la rutina",
        "First habit (optional)": "Primer hábito (opcional)",
        "Time": "Hora",
        "Routine time": "Hora de la rutina",
        "Habit icon": "Icono del hábito",
        "Save routine": "Guardar rutina",
        "Routine color": "Color de la rutina",
        "Habit name": "Nombre del hábito",
        "Icon": "Icono",
        "Edit habit": "Editar hábito",
        "Card color": "Color de la tarjeta",
        "Save habit": "Guardar hábito",
        "Delete habit": "Eliminar hábito",
        "Act like your best self today.": "Actúa hoy como tu mejor versión.",
        "Open calendar": "Abrir calendario",
        "Hello!": "¡Hola!",
        "Hello, ": "Hola, ",
        "Complete all morning and evening habits to build your 66-day chain.": "Completa todos los hábitos de mañana y noche para construir tu cadena de 66 días.",
        "%d of %d habit done today": "%d de %d hábitos hechos hoy",
        "%d / %d days completed": "%d / %d días completados",
        "%d of %d days": "%d de %d días",
        "Your morning and evening habits have become a visible chain. Take a breath, celebrate the proof, and choose the next small identity you want to build.": "Tus hábitos de mañana y noche se han convertido en una cadena visible. Respira, celebra la prueba y elige la siguiente pequeña identidad que quieres construir.",
        "Challenge complete": "Reto completado",
        "THIS WEEK": "ESTA SEMANA",
        "Level up\n": "Eleva\n",
        "your potential.": "tu potencial.",
        "CHOOSE YOUR PLAN": "ELIGE TU PLAN",
        "Most popular": "Más popular",
        "Read a book": "Leer un libro",
        "Create new goal": "Crear nueva meta",
        "New goal name": "Nombre de la nueva meta",
        "Date": "Fecha",
        "Start time": "Hora de inicio",
        "End time": "Hora de fin",
        "Schedule": "Programa",
        "Ends on": "Termina el",
        "Turn one intention into clear daily action.": "Convierte una intención en una acción diaria clara.",
        "Goal name": "Nombre de la meta",
        "Run 5 km": "Correr 5 km",
        "Deadline": "Fecha límite",
        "Task plan": "Plan de tareas",
        "Add Task": "Añadir tarea",
        "Add another task": "Añadir otra tarea",
        "Task %d": "Tarea %d",
        "Task schedule": "Programación de tarea",
        "Task date": "Fecha de la tarea",
        "Set specific time": "Definir hora específica",
        "Task time": "Hora de la tarea",
        "AI task plan": "Plan de tareas con IA",
        "Lucy will create a draft. You can edit every task before saving.": "Lucy creará un borrador. Puedes editar cada tarea antes de guardar.",
        "TASKS": "TAREAS",
        "No tasks generated yet.": "Aún no se generaron tareas.",
        "Show mood": "Mostrar ánimo",
        "No tasks or deadlines for this day.": "No hay tareas ni fechas límite para este día.",
        "Deadline %@": "Fecha límite %@",
        "Every goal completed is a step toward your best future self.": "Cada meta completada es un paso hacia tu mejor yo futuro.",
        "FUTURE IDENTITY": "IDENTIDAD FUTURA",
        "LIFE AREA VISIONS": "VISIONES DE ÁREAS DE VIDA",
        "Choose icon": "Elegir icono",
        "Delete life area": "Eliminar área de vida",
        "ADD LIFE AREA": "AÑADIR ÁREA DE VIDA",
        "Name": "Nombre",
        "Add life area": "Añadir área de vida",
        "Unlock more life areas": "Desbloquear más áreas de vida",
        "Add image": "Añadir imagen",
        "Tap to choose": "Toca para elegir",
        "GOAL PATH": "CAMINO DE META",
        "FUTURE JOURNAL": "DIARIO FUTURO",
        "Write a letter to\nyour future self": "Escribe una carta a\ntu yo futuro",
        "Capture your dreams and remind Future %@ who she is becoming.": "Captura tus sueños y recuerda a la %@ futura en quién se está convirtiendo.",
        "Letter to your future self": "Carta a tu yo futuro",
        "Write to Future %@. Choose when she should read it.": "Escribe a la %@ futura. Elige cuándo debería leerlo.",
        "Dear future me...": "Querido yo futuro...",
        "DELIVERY": "ENTREGA",
        "Remind me on": "Recuérdame el",
        "Saved letter": "Carta guardada",
        "TIMELINE": "CRONOLOGÍA",
        "Profile": "Perfil"

    ],
    .german: [
        "Home": "Home",
        "Goals": "Ziele",
        "Future Me": "Zukunfts-Ich",
        "Motivate": "Motivation",
        "Lucy": "Lucy",
        "Account": "Konto",
        "Notifications": "Benachrichtigungen",
        "Language": "Sprache",
        "About": "Über",
        "Choose the language you want to use in level up.": "Wähle die Sprache, die du in level up. verwenden möchtest.",
        "Language changed": "Sprache geändert",
        "level up. will use this language across supported screens.": "level up. verwendet diese Sprache auf unterstützten Bildschirmen.",
        "Apple sync is ready": "Apple-Sync ist bereit",
        "Google sync is ready": "Google-Sync ist bereit",
        "Sign in to sync your progress": "Melde dich an, um deinen Fortschritt zu synchronisieren",
        "Choose Google or Apple to continue": "Wähle Google oder Apple, um fortzufahren",
        "SIGN IN METHOD": "ANMELDEMETHODE",
        "Signed in with Apple": "Mit Apple angemeldet",
        "Signed in with Google": "Mit Google angemeldet",
        "Not signed in": "Nicht angemeldet",
        "Edit name": "Namen bearbeiten",
        "Your name": "Dein Name",
        "Cancel": "Abbrechen",
        "Save": "Speichern",
        "Done": "Fertig",
        "Signing in...": "Anmeldung läuft...",
        "Sign in with Google": "Mit Google anmelden",
        "Sign in with Apple": "Mit Apple anmelden",
        "Sign out": "Abmelden",
        "Reset account": "Konto zurücksetzen",
        "Delete account": "Konto löschen",
        "Deleting account...": "Konto wird gelöscht...",
        "Reset account?": "Konto zurücksetzen?",
        "Delete account?": "Konto löschen?",
        "Reset": "Zurücksetzen",
        "Delete": "Löschen",
        "This clears your app data locally and in the cloud, but keeps you signed in.": "Dadurch werden deine App-Daten lokal und in der Cloud gelöscht, du bleibst aber angemeldet.",
        "This permanently deletes your signed-in account when possible and clears all level up. data on this device.": "Dadurch wird dein angemeldetes Konto, wenn möglich, dauerhaft gelöscht und alle level up.-Daten auf diesem Gerät werden entfernt.",
        "Account deletion failed. Please sign in again, then try deleting the account.": "Das Löschen des Kontos ist fehlgeschlagen. Bitte melde dich erneut an und versuche es noch einmal.",
        "Choose how Lucy can nudge you.": "Wähle, wie Lucy dich sanft erinnern darf.",
        "Messages from Lucy": "Nachrichten von Lucy",
        "Morning Lucy message": "Morgendliche Lucy-Nachricht",
        "Daily reflection reminder": "Erinnerung an die tägliche Reflexion",
        "Vibrations": "Vibrationen",
        "level up. turns visions into goals, daily tasks and calm momentum.": "level up. verwandelt Visionen in Ziele, tägliche Aufgaben und ruhigen Schwung.",
        "Lucy helps you keep your future self visible through small daily actions, routines, reflections and progress tracking.": "Lucy hilft dir, dein zukünftiges Ich durch kleine tägliche Schritte, Routinen, Reflexionen und Fortschritt sichtbar zu halten.",
        "Privacy Policy": "Datenschutzrichtlinie",
        "Today's %@" : "Heutige %@",
        "Yesterday's %@" : "Gestrige %@",
        "Tomorrow's %@" : "Morgige %@",
        "%@'s %@" : "%2$@ am %1$@",
        "Progress": "Fortschritt",
        "Tasks": "Aufgaben",
        "%d of %d done": "%d von %d erledigt",
        "%d of %d tasks done": "%d von %d Aufgaben erledigt",
        "%d Day": "%d Tag",
        "Create a goal to unlock daily tasks": "Erstelle ein Ziel, um tägliche Aufgaben freizuschalten",
        "You can do this.\nKeep going!": "Du schaffst das.\nBleib dran.",
        "You're on fire 🔥 \nKeep going": "Du bist richtig im Flow 🔥 \nBleib dran",
        "Nice work, \nkeep going! 🚀": "Gut gemacht, \nbleib dran. 🚀",
        "Day": "Tag",
        "Streak": "Serie",
        "Week": "Woche",
        "Weekly": "Wöchentlich",
        "Lucy is improving your experience": "Lucy verbessert deine Erfahrung",
        "Thank you for being part of the level up. community. Your feedback helps Lucy make the app feel more personal, useful, and motivating.": "Danke, dass du Teil der level up.-Community bist. Dein Feedback hilft Lucy, die App persönlicher, nützlicher und motivierender zu machen.",
        "Tap a star to rate level up.": "Tippe auf einen Stern, um level up. zu bewerten.",
        "What could Lucy improve for you?": "Was könnte Lucy für dich verbessern?",
        "Tell Lucy what felt confusing, missing, or not useful.": "Sag Lucy, was verwirrend war, gefehlt hat oder nicht hilfreich war.",
        "Send feedback": "Feedback senden",
        "Sending...": "Wird gesendet...",
        "Maybe later": "Vielleicht später",
        "Continue": "Weiter",
        "Thank you. Your feedback was sent to Lucy.": "Danke. Dein Feedback wurde an Lucy gesendet.",
        "Thank you. Apple may show the App Store review dialog now.": "Danke. Apple kann jetzt den App Store-Bewertungsdialog anzeigen.",
        "Thank you.": "Danke.",
        "Could not send feedback. Please try again.": "Feedback konnte nicht gesendet werden. Bitte versuche es erneut.",
        "Shown on signed-in app open %d": "Angezeigt beim %d. Öffnen der angemeldeten App",
        "Open Goals": "Ziele öffnen",
        "Message from Lucy": "Nachricht von Lucy",
        "Close feedback request": "Feedback-Anfrage schließen",
        "We couldn't restore your data": "Wir konnten deine Daten nicht wiederherstellen",
        "Your account is connected, but level up. could not load the saved app data yet. Try again before continuing so your goals, tasks, habits and letters stay safe.": "Dein Konto ist verbunden, aber level up. konnte die gespeicherten App-Daten noch nicht laden. Versuche es erneut, bevor du fortfährst, damit deine Ziele, Aufgaben, Gewohnheiten und Briefe sicher bleiben.",
        "Try again": "Erneut versuchen",
        "Use another account": "Anderes Konto verwenden",
        "Lucy, your coach": "Lucy, dein Coach",
        "Just now": "Gerade eben",
        "Skip": "Überspringen",
        "Hi, I'm Lucy. I'll help you turn your vision into daily action.": "Hi, ich bin Lucy. Ich helfe dir, deine Vision in tägliches Handeln zu verwandeln.",
        "Choose your\nlife areas.": "Wähle deine\nLebensbereiche.",
        "Pick up to 5 areas you want to grow.": "Wähle bis zu 5 Bereiche, in denen du wachsen möchtest.",
        "You can always adjust these later.": "Du kannst sie später jederzeit anpassen.",
        "Shape your vision.": "Forme deine Vision.",
        "Who do you want to become?": "Wer möchtest du werden?",
        "Meet ": "Lerne ",
        "Time to level up.": "Zeit für dein Level-up.",
        "Other": "Andere",
        "Other (your own)": "Andere (eigene)",
        "By continuing you agree to our": "Wenn du fortfährst, stimmst du unserer",
        "Sign in to": "Melde dich an bei",
        "level up.": "level up.",
        "Turn your vision": "Verwandle deine Vision",
        "into a": "in einen",
        "plan": "Plan",
        "Tap anywhere to skip": "Tippe irgendwo, um zu überspringen",
        "Home section": "Home-Bereich",
        "What do you want to add?": "Was möchtest du hinzufügen?",
        "Daily task": "Tägliche Aufgabe",
        "Routine": "Routine",
        "Add task or routine": "Aufgabe oder Routine hinzufügen",
        "Add habit": "Gewohnheit hinzufügen",
        "Edit task": "Aufgabe bearbeiten",
        "Task title": "Aufgabentitel",
        "Description": "Beschreibung",
        "Life area": "Lebensbereich",
        "Goal": "Ziel",
        "No goal": "Kein Ziel",
        "Task start": "Aufgabenbeginn",
        "Task end": "Aufgabenende",
        "Task color": "Aufgabenfarbe",
        "Save task": "Aufgabe speichern",
        "Routine name": "Routinename",
        "First habit (optional)": "Erste Gewohnheit (optional)",
        "Time": "Zeit",
        "Routine time": "Routinezeit",
        "Habit icon": "Gewohnheitssymbol",
        "Save routine": "Routine speichern",
        "Routine color": "Routinenfarbe",
        "Habit name": "Gewohnheitsname",
        "Icon": "Symbol",
        "Edit habit": "Gewohnheit bearbeiten",
        "Card color": "Kartenfarbe",
        "Save habit": "Gewohnheit speichern",
        "Delete habit": "Gewohnheit löschen",
        "Act like your best self today.": "Handle heute wie dein bestes Ich.",
        "Open calendar": "Kalender öffnen",
        "Hello!": "Hallo!",
        "Hello, ": "Hallo, ",
        "Complete all morning and evening habits to build your 66-day chain.": "Schließe alle Morgen- und Abendgewohnheiten ab, um deine 66-Tage-Kette aufzubauen.",
        "%d of %d habit done today": "%d von %d Gewohnheiten heute erledigt",
        "%d / %d days completed": "%d / %d Tage abgeschlossen",
        "%d of %d days": "%d von %d Tagen",
        "Your morning and evening habits have become a visible chain. Take a breath, celebrate the proof, and choose the next small identity you want to build.": "Deine Morgen- und Abendgewohnheiten sind zu einer sichtbaren Kette geworden. Atme durch, feiere den Beweis und wähle die nächste kleine Identität, die du aufbauen willst.",
        "Challenge complete": "Challenge abgeschlossen",
        "THIS WEEK": "DIESE WOCHE",
        "Level up\n": "Level up\n",
        "your potential.": "dein Potenzial.",
        "CHOOSE YOUR PLAN": "WÄHLE DEINEN PLAN",
        "Most popular": "Am beliebtesten",
        "Read a book": "Ein Buch lesen",
        "Create new goal": "Neues Ziel erstellen",
        "New goal name": "Name des neuen Ziels",
        "Date": "Datum",
        "Start time": "Startzeit",
        "End time": "Endzeit",
        "Schedule": "Zeitplan",
        "Ends on": "Endet am",
        "Turn one intention into clear daily action.": "Verwandle eine Absicht in klares tägliches Handeln.",
        "Goal name": "Zielname",
        "Run 5 km": "5 km laufen",
        "Deadline": "Deadline",
        "Task plan": "Aufgabenplan",
        "Add Task": "Aufgabe hinzufügen",
        "Add another task": "Weitere Aufgabe hinzufügen",
        "Task %d": "Aufgabe %d",
        "Task schedule": "Aufgabenplanung",
        "Task date": "Aufgabendatum",
        "Set specific time": "Bestimmte Uhrzeit festlegen",
        "Task time": "Aufgabenzeit",
        "AI task plan": "KI-Aufgabenplan",
        "Lucy will create a draft. You can edit every task before saving.": "Lucy erstellt einen Entwurf. Du kannst jede Aufgabe vor dem Speichern bearbeiten.",
        "TASKS": "AUFGABEN",
        "No tasks generated yet.": "Noch keine Aufgaben generiert.",
        "Show mood": "Stimmung anzeigen",
        "No tasks or deadlines for this day.": "Keine Aufgaben oder Deadlines für diesen Tag.",
        "Deadline %@": "Deadline %@",
        "Every goal completed is a step toward your best future self.": "Jedes abgeschlossene Ziel ist ein Schritt zu deinem besten zukünftigen Ich.",
        "FUTURE IDENTITY": "ZUKÜNFTIGE IDENTITÄT",
        "LIFE AREA VISIONS": "VISIONEN DER LEBENSBEREICHE",
        "Choose icon": "Symbol wählen",
        "Delete life area": "Lebensbereich löschen",
        "ADD LIFE AREA": "LEBENSBEREICH HINZUFÜGEN",
        "Name": "Name",
        "Add life area": "Lebensbereich hinzufügen",
        "Unlock more life areas": "Mehr Lebensbereiche freischalten",
        "Add image": "Bild hinzufügen",
        "Tap to choose": "Tippen zum Auswählen",
        "GOAL PATH": "ZIELPFAD",
        "FUTURE JOURNAL": "ZUKUNFTSJOURNAL",
        "Write a letter to\nyour future self": "Schreibe einen Brief an\ndein zukünftiges Ich",
        "Capture your dreams and remind Future %@ who she is becoming.": "Halte deine Träume fest und erinnere Zukunfts-%@ daran, wer sie wird.",
        "Letter to your future self": "Brief an dein zukünftiges Ich",
        "Write to Future %@. Choose when she should read it.": "Schreibe an Zukunfts-%@. Wähle, wann sie es lesen soll.",
        "Dear future me...": "Liebes zukünftiges Ich...",
        "DELIVERY": "ZUSTELLUNG",
        "Remind me on": "Erinnere mich am",
        "Saved letter": "Brief gespeichert",
        "TIMELINE": "ZEITLEISTE",
        "Profile": "Profil"

    ],
    .french: [
        "Home": "Accueil",
        "Goals": "Objectifs",
        "Future Me": "Moi futur",
        "Motivate": "Motivation",
        "Lucy": "Lucy",
        "Account": "Compte",
        "Notifications": "Notifications",
        "Language": "Langue",
        "About": "À propos",
        "Choose the language you want to use in level up.": "Choisis la langue que tu veux utiliser dans level up.",
        "Language changed": "Langue modifiée",
        "level up. will use this language across supported screens.": "level up. utilisera cette langue sur les écrans pris en charge.",
        "Apple sync is ready": "La synchronisation Apple est prête",
        "Google sync is ready": "La synchronisation Google est prête",
        "Sign in to sync your progress": "Connecte-toi pour synchroniser tes progrès",
        "Choose Google or Apple to continue": "Choisis Google ou Apple pour continuer",
        "SIGN IN METHOD": "MÉTHODE DE CONNEXION",
        "Signed in with Apple": "Connecté avec Apple",
        "Signed in with Google": "Connecté avec Google",
        "Not signed in": "Non connecté",
        "Edit name": "Modifier le nom",
        "Your name": "Ton nom",
        "Cancel": "Annuler",
        "Save": "Enregistrer",
        "Done": "Terminé",
        "Signing in...": "Connexion...",
        "Sign in with Google": "Se connecter avec Google",
        "Sign in with Apple": "Se connecter avec Apple",
        "Sign out": "Se déconnecter",
        "Reset account": "Réinitialiser le compte",
        "Delete account": "Supprimer le compte",
        "Deleting account...": "Suppression du compte...",
        "Reset account?": "Réinitialiser le compte ?",
        "Delete account?": "Supprimer le compte ?",
        "Reset": "Réinitialiser",
        "Delete": "Supprimer",
        "This clears your app data locally and in the cloud, but keeps you signed in.": "Cela efface tes données localement et dans le cloud, mais tu restes connecté.",
        "This permanently deletes your signed-in account when possible and clears all level up. data on this device.": "Cela supprime définitivement ton compte connecté si possible et efface toutes les données level up. de cet appareil.",
        "Account deletion failed. Please sign in again, then try deleting the account.": "La suppression du compte a échoué. Reconnecte-toi, puis réessaie.",
        "Choose how Lucy can nudge you.": "Choisis comment Lucy peut te guider doucement.",
        "Messages from Lucy": "Messages de Lucy",
        "Morning Lucy message": "Message matinal de Lucy",
        "Daily reflection reminder": "Rappel de réflexion quotidienne",
        "Vibrations": "Vibrations",
        "level up. turns visions into goals, daily tasks and calm momentum.": "level up. transforme les visions en objectifs, tâches quotidiennes et élan calme.",
        "Lucy helps you keep your future self visible through small daily actions, routines, reflections and progress tracking.": "Lucy t'aide à garder ton futur toi visible grâce à de petites actions quotidiennes, des routines, des réflexions et le suivi de tes progrès.",
        "Privacy Policy": "Politique de confidentialité",
        "Today's %@" : "%@ d’aujourd’hui",
        "Yesterday's %@" : "%@ d’hier",
        "Tomorrow's %@" : "%@ de demain",
        "%@'s %@" : "%2$@ de %1$@",
        "Progress": "Progrès",
        "Tasks": "Tâches",
        "%d of %d done": "%d sur %d fait",
        "%d of %d tasks done": "%d tâche(s) sur %d terminée(s)",
        "%d Day": "%d jour",
        "Create a goal to unlock daily tasks": "Crée un objectif pour débloquer des tâches quotidiennes",
        "You can do this.\nKeep going!": "Tu peux le faire.\nContinue.",
        "You're on fire 🔥 \nKeep going": "Tu es lancé 🔥 \nContinue",
        "Nice work, \nkeep going! 🚀": "Beau travail, \ncontinue. 🚀",
        "Day": "Jour",
        "Streak": "Série",
        "Week": "Semaine",
        "Weekly": "Hebdo",
        "Lucy is improving your experience": "Lucy améliore ton expérience",
        "Thank you for being part of the level up. community. Your feedback helps Lucy make the app feel more personal, useful, and motivating.": "Merci de faire partie de la communauté level up. Ton retour aide Lucy à rendre l’app plus personnelle, utile et motivante.",
        "Tap a star to rate level up.": "Touche une étoile pour noter level up.",
        "What could Lucy improve for you?": "Que pourrait améliorer Lucy pour toi ?",
        "Tell Lucy what felt confusing, missing, or not useful.": "Dis à Lucy ce qui était confus, manquant ou peu utile.",
        "Send feedback": "Envoyer le retour",
        "Sending...": "Envoi...",
        "Maybe later": "Plus tard",
        "Continue": "Continuer",
        "Thank you. Your feedback was sent to Lucy.": "Merci. Ton retour a été envoyé à Lucy.",
        "Thank you. Apple may show the App Store review dialog now.": "Merci. Apple peut maintenant afficher la fenêtre d’avis de l’App Store.",
        "Thank you.": "Merci.",
        "Could not send feedback. Please try again.": "Impossible d’envoyer le retour. Réessaie.",
        "Shown on signed-in app open %d": "Affiché à l’ouverture connectée n° %d",
        "Open Goals": "Ouvrir les objectifs",
        "Message from Lucy": "Message de Lucy",
        "Close feedback request": "Fermer la demande de retour",
        "We couldn't restore your data": "Nous n’avons pas pu restaurer tes données",
        "Your account is connected, but level up. could not load the saved app data yet. Try again before continuing so your goals, tasks, habits and letters stay safe.": "Ton compte est connecté, mais level up. n’a pas encore pu charger les données enregistrées. Réessaie avant de continuer afin de garder tes objectifs, tâches, habitudes et lettres en sécurité.",
        "Try again": "Réessayer",
        "Use another account": "Utiliser un autre compte",
        "Lucy, your coach": "Lucy, ton coach",
        "Just now": "À l’instant",
        "Skip": "Passer",
        "Hi, I'm Lucy. I'll help you turn your vision into daily action.": "Salut, je suis Lucy. Je vais t’aider à transformer ta vision en actions quotidiennes.",
        "Choose your\nlife areas.": "Choisis tes\ndomaines de vie.",
        "Pick up to 5 areas you want to grow.": "Choisis jusqu’à 5 domaines dans lesquels tu veux grandir.",
        "You can always adjust these later.": "Tu pourras toujours les ajuster plus tard.",
        "Shape your vision.": "Donne forme à ta vision.",
        "Who do you want to become?": "Qui veux-tu devenir ?",
        "Meet ": "Voici ",
        "Time to level up.": "Il est temps de passer au niveau supérieur.",
        "Other": "Autre",
        "Other (your own)": "Autre (à toi)",
        "By continuing you agree to our": "En continuant, tu acceptes notre",
        "Sign in to": "Connecte-toi à",
        "level up.": "level up.",
        "Turn your vision": "Transforme ta vision",
        "into a": "en",
        "plan": "plan",
        "Tap anywhere to skip": "Touche n’importe où pour passer",
        "Home section": "Section accueil",
        "What do you want to add?": "Que veux-tu ajouter ?",
        "Daily task": "Tâche quotidienne",
        "Routine": "Routine",
        "Add task or routine": "Ajouter une tâche ou routine",
        "Add habit": "Ajouter une habitude",
        "Edit task": "Modifier la tâche",
        "Task title": "Titre de la tâche",
        "Description": "Description",
        "Life area": "Domaine de vie",
        "Goal": "Objectif",
        "No goal": "Aucun objectif",
        "Task start": "Début de la tâche",
        "Task end": "Fin de la tâche",
        "Task color": "Couleur de la tâche",
        "Save task": "Enregistrer la tâche",
        "Routine name": "Nom de la routine",
        "First habit (optional)": "Première habitude (facultatif)",
        "Time": "Heure",
        "Routine time": "Heure de la routine",
        "Habit icon": "Icône de l’habitude",
        "Save routine": "Enregistrer la routine",
        "Routine color": "Couleur de la routine",
        "Habit name": "Nom de l’habitude",
        "Icon": "Icône",
        "Edit habit": "Modifier l’habitude",
        "Card color": "Couleur de la carte",
        "Save habit": "Enregistrer l’habitude",
        "Delete habit": "Supprimer l’habitude",
        "Act like your best self today.": "Agis aujourd’hui comme ta meilleure version.",
        "Open calendar": "Ouvrir le calendrier",
        "Hello!": "Salut !",
        "Hello, ": "Salut, ",
        "Complete all morning and evening habits to build your 66-day chain.": "Termine toutes tes habitudes du matin et du soir pour construire ta chaîne de 66 jours.",
        "%d of %d habit done today": "%d habitude(s) sur %d terminée(s) aujourd’hui",
        "%d / %d days completed": "%d / %d jours terminés",
        "%d of %d days": "%d sur %d jours",
        "Your morning and evening habits have become a visible chain. Take a breath, celebrate the proof, and choose the next small identity you want to build.": "Tes habitudes du matin et du soir sont devenues une chaîne visible. Respire, célèbre cette preuve et choisis la prochaine petite identité que tu veux construire.",
        "Challenge complete": "Défi terminé",
        "THIS WEEK": "CETTE SEMAINE",
        "Level up\n": "Révèle\n",
        "your potential.": "ton potentiel.",
        "CHOOSE YOUR PLAN": "CHOISIS TON PLAN",
        "Most popular": "Le plus populaire",
        "Read a book": "Lire un livre",
        "Create new goal": "Créer un nouvel objectif",
        "New goal name": "Nom du nouvel objectif",
        "Date": "Date",
        "Start time": "Heure de début",
        "End time": "Heure de fin",
        "Schedule": "Planning",
        "Ends on": "Se termine le",
        "Turn one intention into clear daily action.": "Transforme une intention en action quotidienne claire.",
        "Goal name": "Nom de l’objectif",
        "Run 5 km": "Courir 5 km",
        "Deadline": "Échéance",
        "Task plan": "Plan de tâches",
        "Add Task": "Ajouter une tâche",
        "Add another task": "Ajouter une autre tâche",
        "Task %d": "Tâche %d",
        "Task schedule": "Planning de la tâche",
        "Task date": "Date de la tâche",
        "Set specific time": "Définir une heure précise",
        "Task time": "Heure de la tâche",
        "AI task plan": "Plan de tâches IA",
        "Lucy will create a draft. You can edit every task before saving.": "Lucy va créer un brouillon. Tu peux modifier chaque tâche avant d’enregistrer.",
        "TASKS": "TÂCHES",
        "No tasks generated yet.": "Aucune tâche générée pour l’instant.",
        "Show mood": "Afficher l’humeur",
        "No tasks or deadlines for this day.": "Aucune tâche ni échéance pour ce jour.",
        "Deadline %@": "Échéance %@",
        "Every goal completed is a step toward your best future self.": "Chaque objectif terminé est un pas vers ta meilleure version future.",
        "FUTURE IDENTITY": "IDENTITÉ FUTURE",
        "LIFE AREA VISIONS": "VISIONS DES DOMAINES DE VIE",
        "Choose icon": "Choisir une icône",
        "Delete life area": "Supprimer le domaine de vie",
        "ADD LIFE AREA": "AJOUTER UN DOMAINE DE VIE",
        "Name": "Nom",
        "Add life area": "Ajouter un domaine de vie",
        "Unlock more life areas": "Débloquer plus de domaines de vie",
        "Add image": "Ajouter une image",
        "Tap to choose": "Touche pour choisir",
        "GOAL PATH": "CHEMIN DE L’OBJECTIF",
        "FUTURE JOURNAL": "JOURNAL FUTUR",
        "Write a letter to\nyour future self": "Écris une lettre à\nton futur toi",
        "Capture your dreams and remind Future %@ who she is becoming.": "Capture tes rêves et rappelle à Future %@ qui elle est en train de devenir.",
        "Letter to your future self": "Lettre à ton futur toi",
        "Write to Future %@. Choose when she should read it.": "Écris à Future %@. Choisis quand elle devrait la lire.",
        "Dear future me...": "Cher futur moi...",
        "DELIVERY": "ENVOI",
        "Remind me on": "Me le rappeler le",
        "Saved letter": "Lettre enregistrée",
        "TIMELINE": "FRISE",
        "Profile": "Profil"

    ],
    .czech: [
        "Home": "Domů",
        "Goals": "Cíle",
        "Future Me": "Budoucí já",
        "Motivate": "Motivace",
        "Lucy": "Lucy",
        "Account": "Účet",
        "Notifications": "Upozornění",
        "Language": "Jazyk",
        "About": "O aplikaci",
        "Choose the language you want to use in level up.": "Vyber jazyk, který chceš v level up. používat.",
        "Language changed": "Jazyk změněn",
        "level up. will use this language across supported screens.": "level up. bude tento jazyk používat na podporovaných obrazovkách.",
        "Apple sync is ready": "Apple synchronizace je připravená",
        "Google sync is ready": "Google synchronizace je připravená",
        "Sign in to sync your progress": "Přihlas se pro synchronizaci pokroku",
        "Choose Google or Apple to continue": "Pokračuj přes Google nebo Apple",
        "SIGN IN METHOD": "ZPŮSOB PŘIHLÁŠENÍ",
        "Signed in with Apple": "Přihlášeno přes Apple",
        "Signed in with Google": "Přihlášeno přes Google",
        "Not signed in": "Nepřihlášeno",
        "Edit name": "Upravit jméno",
        "Your name": "Tvoje jméno",
        "Cancel": "Zrušit",
        "Save": "Uložit",
        "Done": "Hotovo",
        "Signing in...": "Přihlašování...",
        "Sign in with Google": "Přihlásit přes Google",
        "Sign in with Apple": "Přihlásit přes Apple",
        "Sign out": "Odhlásit se",
        "Reset account": "Resetovat účet",
        "Delete account": "Smazat účet",
        "Deleting account...": "Mazání účtu...",
        "Reset account?": "Resetovat účet?",
        "Delete account?": "Smazat účet?",
        "Reset": "Resetovat",
        "Delete": "Smazat",
        "This clears your app data locally and in the cloud, but keeps you signed in.": "Tím se smažou data aplikace lokálně i v cloudu, ale zůstaneš přihlášený.",
        "This permanently deletes your signed-in account when possible and clears all level up. data on this device.": "Tím se, pokud to půjde, trvale smaže tvůj přihlášený účet a všechna level up. data na tomto zařízení.",
        "Account deletion failed. Please sign in again, then try deleting the account.": "Smazání účtu se nepovedlo. Přihlas se prosím znovu a zkus to ještě jednou.",
        "Choose how Lucy can nudge you.": "Vyber, jak tě Lucy může jemně popostrčit.",
        "Messages from Lucy": "Zprávy od Lucy",
        "Morning Lucy message": "Ranní zpráva od Lucy",
        "Daily reflection reminder": "Připomínka denní reflexe",
        "Vibrations": "Vibrace",
        "level up. turns visions into goals, daily tasks and calm momentum.": "level up. mění vize na cíle, denní úkoly a klidný tah vpřed.",
        "Lucy helps you keep your future self visible through small daily actions, routines, reflections and progress tracking.": "Lucy ti pomáhá udržet budoucí já na očích skrze malé denní kroky, rutiny, reflexe a sledování pokroku.",
        "Privacy Policy": "Zásady soukromí",
        "Today's %@" : "Dnešní %@",
        "Yesterday's %@" : "Včerejší %@",
        "Tomorrow's %@" : "Zítřejší %@",
        "%@'s %@" : "%2$@ na %1$@",
        "Progress": "pokrok",
        "Tasks": "úkoly",
        "%d of %d done": "%d z %d hotovo",
        "%d of %d tasks done": "%d z %d úkolů hotovo",
        "%d Day": "%d den",
        "Create a goal to unlock daily tasks": "Vytvoř si cíl a odemkni denní úkoly",
        "You can do this.\nKeep going!": "Tohle zvládneš.\nPokračuj.",
        "You're on fire 🔥 \nKeep going": "Jedeš skvěle 🔥 \nPokračuj",
        "Nice work, \nkeep going! 🚀": "Dobrá práce, \npokračuj. 🚀",
        "Day": "Den",
        "Streak": "Série",
        "Week": "Týden",
        "Weekly": "Týdně",
        "Lucy is improving your experience": "Lucy zlepšuje tvůj zážitek",
        "Thank you for being part of the level up. community. Your feedback helps Lucy make the app feel more personal, useful, and motivating.": "Děkujeme, že jsi součástí level up. community. Tvoje zpětná vazba pomáhá Lucy dělat appku osobnější, užitečnější a víc motivující.",
        "Tap a star to rate level up.": "Klepni na hvězdu a ohodnoť level up.",
        "What could Lucy improve for you?": "Co by pro tebe mohla Lucy zlepšit?",
        "Tell Lucy what felt confusing, missing, or not useful.": "Napiš Lucy, co bylo matoucí, co chybělo nebo co nebylo užitečné.",
        "Send feedback": "Odeslat feedback",
        "Sending...": "Odesílání...",
        "Maybe later": "Možná později",
        "Continue": "Pokračovat",
        "Thank you. Your feedback was sent to Lucy.": "Děkujeme. Tvůj feedback byl odeslán Lucy.",
        "Thank you. Apple may show the App Store review dialog now.": "Děkujeme. Apple teď může zobrazit dialog pro hodnocení v App Storu.",
        "Thank you.": "Děkujeme.",
        "Could not send feedback. Please try again.": "Feedback se nepodařilo odeslat. Zkus to prosím znovu.",
        "Shown on signed-in app open %d": "Zobrazeno při %d. otevření appky po přihlášení",
        "Open Goals": "Otevřít cíle",
        "Message from Lucy": "Zpráva od Lucy",
        "Close feedback request": "Zavřít žádost o feedback",
        "We couldn't restore your data": "Nepodařilo se obnovit tvoje data",
        "Your account is connected, but level up. could not load the saved app data yet. Try again before continuing so your goals, tasks, habits and letters stay safe.": "Tvůj účet je připojený, ale level up. zatím nedokázal načíst uložená data aplikace. Zkus to znovu před pokračováním, aby tvoje cíle, úkoly, návyky a dopisy zůstaly v bezpečí.",
        "Try again": "Zkusit znovu",
        "Use another account": "Použít jiný účet",
        "Lucy, your coach": "Lucy, tvoje koučka",
        "Just now": "Právě teď",
        "Skip": "Přeskočit",
        "Hi, I'm Lucy. I'll help you turn your vision into daily action.": "Ahoj, jsem Lucy. Pomůžu ti proměnit tvoji vizi v každodenní akci.",
        "Choose your\nlife areas.": "Vyber si své\nživotní oblasti.",
        "Pick up to 5 areas you want to grow.": "Vyber až 5 oblastí, ve kterých chceš růst.",
        "You can always adjust these later.": "Později je můžeš kdykoli upravit.",
        "Shape your vision.": "Vytvaruj svou vizi.",
        "Who do you want to become?": "Kým se chceš stát?",
        "Meet ": "Seznam se s ",
        "Time to level up.": "Čas posunout se dál.",
        "Other": "Jiné",
        "Other (your own)": "Jiné (vlastní)",
        "By continuing you agree to our": "Pokračováním souhlasíš s našimi",
        "Sign in to": "Přihlas se do",
        "level up.": "level up.",
        "Turn your vision": "Proměň svou vizi",
        "into a": "v",
        "plan": "plán",
        "Tap anywhere to skip": "Klepni kamkoli pro přeskočení",
        "Home section": "Sekce Domů",
        "What do you want to add?": "Co chceš přidat?",
        "Daily task": "Denní úkol",
        "Routine": "Rutina",
        "Add task or routine": "Přidat úkol nebo rutinu",
        "Add habit": "Přidat návyk",
        "Edit task": "Upravit úkol",
        "Task title": "Název úkolu",
        "Description": "Popis",
        "Life area": "Životní oblast",
        "Goal": "Cíl",
        "No goal": "Bez cíle",
        "Task start": "Začátek úkolu",
        "Task end": "Konec úkolu",
        "Task color": "Barva úkolu",
        "Save task": "Uložit úkol",
        "Routine name": "Název rutiny",
        "First habit (optional)": "První návyk (volitelné)",
        "Time": "Čas",
        "Routine time": "Čas rutiny",
        "Habit icon": "Ikona návyku",
        "Save routine": "Uložit rutinu",
        "Routine color": "Barva rutiny",
        "Habit name": "Název návyku",
        "Icon": "Ikona",
        "Edit habit": "Upravit návyk",
        "Card color": "Barva karty",
        "Save habit": "Uložit návyk",
        "Delete habit": "Smazat návyk",
        "Act like your best self today.": "Jednej dnes jako svoje nejlepší já.",
        "Open calendar": "Otevřít kalendář",
        "Hello!": "Ahoj!",
        "Hello, ": "Ahoj, ",
        "Complete all morning and evening habits to build your 66-day chain.": "Dokonči všechny ranní a večerní návyky a buduj svůj 66denní řetěz.",
        "%d of %d habit done today": "%d z %d návyků dnes hotovo",
        "%d / %d days completed": "%d / %d dní dokončeno",
        "%d of %d days": "%d z %d dní",
        "Your morning and evening habits have become a visible chain. Take a breath, celebrate the proof, and choose the next small identity you want to build.": "Tvoje ranní a večerní návyky se proměnily ve viditelný řetěz. Nadechni se, oslav důkaz a vyber další malou identitu, kterou chceš budovat.",
        "Challenge complete": "Výzva dokončena",
        "THIS WEEK": "TENTO TÝDEN",
        "Level up\n": "Posuň\n",
        "your potential.": "svůj potenciál.",
        "CHOOSE YOUR PLAN": "VYBER SI PLÁN",
        "Most popular": "Nejoblíbenější",
        "Read a book": "Přečíst knihu",
        "Create new goal": "Vytvořit nový cíl",
        "New goal name": "Název nového cíle",
        "Date": "Datum",
        "Start time": "Čas začátku",
        "End time": "Čas konce",
        "Schedule": "Plánování",
        "Ends on": "Končí dne",
        "Turn one intention into clear daily action.": "Proměň jeden záměr v jasnou každodenní akci.",
        "Goal name": "Název cíle",
        "Run 5 km": "Uběhnout 5 km",
        "Deadline": "Deadline",
        "Task plan": "Plán úkolů",
        "Add Task": "Přidat úkol",
        "Add another task": "Přidat další úkol",
        "Task %d": "Úkol %d",
        "Task schedule": "Plánování úkolu",
        "Task date": "Datum úkolu",
        "Set specific time": "Nastavit konkrétní čas",
        "Task time": "Čas úkolu",
        "AI task plan": "AI plán úkolů",
        "Lucy will create a draft. You can edit every task before saving.": "Lucy vytvoří návrh. Před uložením můžeš každý úkol upravit.",
        "TASKS": "ÚKOLY",
        "No tasks generated yet.": "Zatím nejsou vygenerované žádné úkoly.",
        "Show mood": "Zobrazit náladu",
        "No tasks or deadlines for this day.": "Pro tento den nejsou žádné úkoly ani deadliny.",
        "Deadline %@": "Deadline %@",
        "Every goal completed is a step toward your best future self.": "Každý dokončený cíl je krok k tvému nejlepšímu budoucímu já.",
        "FUTURE IDENTITY": "BUDOUCÍ IDENTITA",
        "LIFE AREA VISIONS": "VIZE ŽIVOTNÍCH OBLASTÍ",
        "Choose icon": "Vybrat ikonu",
        "Delete life area": "Smazat životní oblast",
        "ADD LIFE AREA": "PŘIDAT ŽIVOTNÍ OBLAST",
        "Name": "Název",
        "Add life area": "Přidat životní oblast",
        "Unlock more life areas": "Odemknout další životní oblasti",
        "Add image": "Přidat obrázek",
        "Tap to choose": "Klepni pro výběr",
        "GOAL PATH": "CESTA K CÍLI",
        "FUTURE JOURNAL": "BUDOUCÍ DENÍK",
        "Write a letter to\nyour future self": "Napiš dopis\nsvému budoucímu já",
        "Capture your dreams and remind Future %@ who she is becoming.": "Zachyť své sny a připomeň budoucí %@, kým se stává.",
        "Letter to your future self": "Dopis tvému budoucímu já",
        "Write to Future %@. Choose when she should read it.": "Napiš budoucí %@. Vyber, kdy si ho má přečíst.",
        "Dear future me...": "Milé budoucí já...",
        "DELIVERY": "DORUČENÍ",
        "Remind me on": "Připomeň mi dne",
        "Saved letter": "Dopis uložen",
        "TIMELINE": "ČASOVÁ OSA",
        "Profile": "Profil"

    ],
    .portuguese: [
        "Home": "Início",
        "Goals": "Metas",
        "Future Me": "Eu futuro",
        "Motivate": "Motivar",
        "Lucy": "Lucy",
        "Account": "Conta",
        "Notifications": "Notificações",
        "Language": "Idioma",
        "About": "Sobre",
        "Choose the language you want to use in level up.": "Escolhe o idioma que queres usar no level up.",
        "Language changed": "Idioma alterado",
        "level up. will use this language across supported screens.": "O level up. vai usar este idioma nos ecrãs suportados.",
        "Apple sync is ready": "A sincronização com Apple está pronta",
        "Google sync is ready": "A sincronização com Google está pronta",
        "Sign in to sync your progress": "Inicia sessão para sincronizar o teu progresso",
        "Choose Google or Apple to continue": "Escolhe Google ou Apple para continuar",
        "SIGN IN METHOD": "MÉTODO DE INÍCIO DE SESSÃO",
        "Signed in with Apple": "Sessão iniciada com Apple",
        "Signed in with Google": "Sessão iniciada com Google",
        "Not signed in": "Sem sessão iniciada",
        "Edit name": "Editar nome",
        "Your name": "O teu nome",
        "Cancel": "Cancelar",
        "Save": "Guardar",
        "Done": "Concluído",
        "Signing in...": "A iniciar sessão...",
        "Sign in with Google": "Iniciar sessão com Google",
        "Sign in with Apple": "Iniciar sessão com Apple",
        "Sign out": "Terminar sessão",
        "Reset account": "Repor conta",
        "Delete account": "Eliminar conta",
        "Deleting account...": "A eliminar conta...",
        "Reset account?": "Repor conta?",
        "Delete account?": "Eliminar conta?",
        "Reset": "Repor",
        "Delete": "Eliminar",
        "This clears your app data locally and in the cloud, but keeps you signed in.": "Isto apaga os dados da app localmente e na cloud, mas mantém a tua sessão iniciada.",
        "This permanently deletes your signed-in account when possible and clears all level up. data on this device.": "Isto elimina permanentemente a tua conta, quando possível, e apaga todos os dados do level up. neste dispositivo.",
        "Account deletion failed. Please sign in again, then try deleting the account.": "Não foi possível eliminar a conta. Inicia sessão novamente e tenta outra vez.",
        "Choose how Lucy can nudge you.": "Escolhe como a Lucy te pode dar um pequeno impulso.",
        "Messages from Lucy": "Mensagens da Lucy",
        "Morning Lucy message": "Mensagem matinal da Lucy",
        "Daily reflection reminder": "Lembrete de reflexão diária",
        "Vibrations": "Vibrações",
        "level up. turns visions into goals, daily tasks and calm momentum.": "O level up. transforma visões em metas, tarefas diárias e impulso tranquilo.",
        "Lucy helps you keep your future self visible through small daily actions, routines, reflections and progress tracking.": "A Lucy ajuda-te a manter o teu eu futuro visível através de pequenas ações diárias, rotinas, reflexões e acompanhamento do progresso.",
        "Privacy Policy": "Política de privacidade",
        "Today's %@" : "%@ de hoje",
        "Yesterday's %@" : "%@ de ontem",
        "Tomorrow's %@" : "%@ de amanhã",
        "%@'s %@" : "%2$@ de %1$@",
        "Progress": "Progresso",
        "Tasks": "Tarefas",
        "%d of %d done": "%d de %d feito",
        "%d of %d tasks done": "%d de %d tarefas concluídas",
        "%d Day": "%d dia",
        "Create a goal to unlock daily tasks": "Cria uma meta para desbloquear tarefas diárias",
        "You can do this.\nKeep going!": "Tu consegues.\nContinua.",
        "You're on fire 🔥 \nKeep going": "Estás em grande 🔥 \nContinua",
        "Nice work, \nkeep going! 🚀": "Bom trabalho, \ncontinua. 🚀",
        "Day": "Dia",
        "Streak": "Série",
        "Week": "Semana",
        "Weekly": "Semanal",
        "Lucy is improving your experience": "A Lucy está a melhorar a tua experiência",
        "Thank you for being part of the level up. community. Your feedback helps Lucy make the app feel more personal, useful, and motivating.": "Obrigado por fazeres parte da comunidade level up. O teu feedback ajuda a Lucy a tornar a app mais pessoal, útil e motivadora.",
        "Tap a star to rate level up.": "Toca numa estrela para avaliar o level up.",
        "What could Lucy improve for you?": "O que poderia a Lucy melhorar para ti?",
        "Tell Lucy what felt confusing, missing, or not useful.": "Diz à Lucy o que foi confuso, o que faltou ou o que não foi útil.",
        "Send feedback": "Enviar feedback",
        "Sending...": "A enviar...",
        "Maybe later": "Talvez mais tarde",
        "Continue": "Continuar",
        "Thank you. Your feedback was sent to Lucy.": "Obrigado. O teu feedback foi enviado à Lucy.",
        "Thank you. Apple may show the App Store review dialog now.": "Obrigado. A Apple pode mostrar agora o diálogo de avaliação da App Store.",
        "Thank you.": "Obrigado.",
        "Could not send feedback. Please try again.": "Não foi possível enviar o feedback. Tenta novamente.",
        "Shown on signed-in app open %d": "Mostrado ao abrir a app com sessão iniciada %d",
        "Open Goals": "Abrir metas",
        "Message from Lucy": "Mensagem da Lucy",
        "Close feedback request": "Fechar pedido de feedback",
        "We couldn't restore your data": "Não conseguimos restaurar os teus dados",
        "Your account is connected, but level up. could not load the saved app data yet. Try again before continuing so your goals, tasks, habits and letters stay safe.": "A tua conta está ligada, mas a level up. ainda não conseguiu carregar os dados guardados. Tenta novamente antes de continuar para manter metas, tarefas, hábitos e cartas em segurança.",
        "Try again": "Tentar novamente",
        "Use another account": "Usar outra conta",
        "Lucy, your coach": "Lucy, a tua coach",
        "Just now": "Agora mesmo",
        "Skip": "Saltar",
        "Hi, I'm Lucy. I'll help you turn your vision into daily action.": "Olá, sou a Lucy. Vou ajudar-te a transformar a tua visão em ação diária.",
        "Choose your\nlife areas.": "Escolhe as tuas\náreas de vida.",
        "Pick up to 5 areas you want to grow.": "Escolhe até 5 áreas onde queres crescer.",
        "You can always adjust these later.": "Podes ajustá-las mais tarde.",
        "Shape your vision.": "Dá forma à tua visão.",
        "Who do you want to become?": "Em quem te queres tornar?",
        "Meet ": "Conhece a ",
        "Time to level up.": "Está na hora de evoluir.",
        "Other": "Outro",
        "Other (your own)": "Outro (teu)",
        "By continuing you agree to our": "Ao continuar, aceitas a nossa",
        "Sign in to": "Inicia sessão em",
        "level up.": "level up.",
        "Turn your vision": "Transforma a tua visão",
        "into a": "num",
        "plan": "plano",
        "Tap anywhere to skip": "Toca em qualquer lugar para saltar",
        "Home section": "Secção Início",
        "What do you want to add?": "O que queres adicionar?",
        "Daily task": "Tarefa diária",
        "Routine": "Rotina",
        "Add task or routine": "Adicionar tarefa ou rotina",
        "Add habit": "Adicionar hábito",
        "Edit task": "Editar tarefa",
        "Task title": "Título da tarefa",
        "Description": "Descrição",
        "Life area": "Área de vida",
        "Goal": "Meta",
        "No goal": "Sem meta",
        "Task start": "Início da tarefa",
        "Task end": "Fim da tarefa",
        "Task color": "Cor da tarefa",
        "Save task": "Guardar tarefa",
        "Routine name": "Nome da rotina",
        "First habit (optional)": "Primeiro hábito (opcional)",
        "Time": "Hora",
        "Routine time": "Hora da rotina",
        "Habit icon": "Ícone do hábito",
        "Save routine": "Guardar rotina",
        "Routine color": "Cor da rotina",
        "Habit name": "Nome do hábito",
        "Icon": "Ícone",
        "Edit habit": "Editar hábito",
        "Card color": "Cor do cartão",
        "Save habit": "Guardar hábito",
        "Delete habit": "Eliminar hábito",
        "Act like your best self today.": "Age hoje como a tua melhor versão.",
        "Open calendar": "Abrir calendário",
        "Hello!": "Olá!",
        "Hello, ": "Olá, ",
        "Complete all morning and evening habits to build your 66-day chain.": "Conclui todos os hábitos da manhã e da noite para construir a tua corrente de 66 dias.",
        "%d of %d habit done today": "%d de %d hábitos feitos hoje",
        "%d / %d days completed": "%d / %d dias concluídos",
        "%d of %d days": "%d de %d dias",
        "Your morning and evening habits have become a visible chain. Take a breath, celebrate the proof, and choose the next small identity you want to build.": "Os teus hábitos da manhã e da noite tornaram-se uma corrente visível. Respira, celebra a prova e escolhe a próxima pequena identidade que queres construir.",
        "Challenge complete": "Desafio concluído",
        "THIS WEEK": "ESTA SEMANA",
        "Level up\n": "Evolui\n",
        "your potential.": "o teu potencial.",
        "CHOOSE YOUR PLAN": "ESCOLHE O TEU PLANO",
        "Most popular": "Mais popular",
        "Read a book": "Ler um livro",
        "Create new goal": "Criar nova meta",
        "New goal name": "Nome da nova meta",
        "Date": "Data",
        "Start time": "Hora de início",
        "End time": "Hora de fim",
        "Schedule": "Agenda",
        "Ends on": "Termina em",
        "Turn one intention into clear daily action.": "Transforma uma intenção em ação diária clara.",
        "Goal name": "Nome da meta",
        "Run 5 km": "Correr 5 km",
        "Deadline": "Prazo",
        "Task plan": "Plano de tarefas",
        "Add Task": "Adicionar tarefa",
        "Add another task": "Adicionar outra tarefa",
        "Task %d": "Tarefa %d",
        "Task schedule": "Agenda da tarefa",
        "Task date": "Data da tarefa",
        "Set specific time": "Definir hora específica",
        "Task time": "Hora da tarefa",
        "AI task plan": "Plano de tarefas com IA",
        "Lucy will create a draft. You can edit every task before saving.": "A Lucy vai criar um rascunho. Podes editar cada tarefa antes de guardar.",
        "TASKS": "TAREFAS",
        "No tasks generated yet.": "Ainda não há tarefas geradas.",
        "Show mood": "Mostrar humor",
        "No tasks or deadlines for this day.": "Não há tarefas nem prazos para este dia.",
        "Deadline %@": "Prazo %@",
        "Every goal completed is a step toward your best future self.": "Cada meta concluída é um passo em direção ao teu melhor eu futuro.",
        "FUTURE IDENTITY": "IDENTIDADE FUTURA",
        "LIFE AREA VISIONS": "VISÕES DAS ÁREAS DE VIDA",
        "Choose icon": "Escolher ícone",
        "Delete life area": "Eliminar área de vida",
        "ADD LIFE AREA": "ADICIONAR ÁREA DE VIDA",
        "Name": "Nome",
        "Add life area": "Adicionar área de vida",
        "Unlock more life areas": "Desbloquear mais áreas de vida",
        "Add image": "Adicionar imagem",
        "Tap to choose": "Toca para escolher",
        "GOAL PATH": "CAMINHO DA META",
        "FUTURE JOURNAL": "DIÁRIO FUTURO",
        "Write a letter to\nyour future self": "Escreve uma carta ao\nteu eu futuro",
        "Capture your dreams and remind Future %@ who she is becoming.": "Regista os teus sonhos e lembra à %@ futura em quem se está a tornar.",
        "Letter to your future self": "Carta ao teu eu futuro",
        "Write to Future %@. Choose when she should read it.": "Escreve à %@ futura. Escolhe quando ela deve ler.",
        "Dear future me...": "Querido eu futuro...",
        "DELIVERY": "ENTREGA",
        "Remind me on": "Lembra-me em",
        "Saved letter": "Carta guardada",
        "TIMELINE": "LINHA DO TEMPO",
        "Profile": "Perfil"

    ]
]

private let levelUpScreenTranslations: [LevelUpLanguage: [String: String]] = [
    .spanish: [
        "Your Goals": "Tus metas",
        "Level up. Day by day.": "Mejora. Día a día.",
        "Goal status": "Estado de la meta",
        "No active goals yet": "Aún no hay metas activas",
        "No completed goals yet": "Aún no hay metas completadas",
        "Create a goal to turn your future vision into clear steps.": "Crea una meta para convertir tu visión futura en pasos claros.",
        "Completed goals will appear here.": "Las metas completadas aparecerán aquí.",
        "Add new goal": "Añadir nueva meta",
        "No deadline": "Sin fecha límite",
        "Design the life you want.": "Diseña la vida que quieres.",
        "Future identity snapshot": "Instantánea de identidad futura",
        "Edit": "Editar",
        "Edit Future Me": "Editar mi yo futuro",
        "Edit visions": "Editar visiones",
        "Choose current image": "Elegir imagen actual",
        "Choose future visualization": "Elegir visualización futura",
        "Remove current image": "Eliminar imagen actual",
        "Remove future visualization": "Eliminar visualización futura",
        "WHO AM I BECOMING?": "¿EN QUIÉN ME ESTOY CONVIRTIENDO?",
        "MY IDENTITY PILLARS": "MIS PILARES DE IDENTIDAD",
        "Stay motivated": "Mantén la motivación",
        "Your daily fuel to stay motivated.": "Tu impulso diario para seguir motivado.",
        "More videos are coming soon.": "Pronto llegarán más videos.",
        "All": "Todo",
        "Mindset": "Mentalidad",
        "Discipline": "Disciplina",
        "Growth": "Crecimiento",
        "Motivation": "Motivación",
        "%d MIN FOCUS SESSION": "SESIÓN DE FOCO DE %d MIN",
        "Focus Session": "Sesión de foco",
        "Short focused sessions boost productivity\nand reduce stress.": "Las sesiones cortas de foco aumentan la productividad\ny reducen el estrés.",
        "Focus time": "Tiempo de foco",
        "Set focus time": "Define el tiempo de foco",
        "%d min": "%d min",
        "Pause Focus Session": "Pausar sesión de foco",
        "Start Focus Session": "Iniciar sesión de foco",
        "Focus complete": "Foco completado",
        "%d min focus": "Foco de %d min",
        "Nice work. Take one breath before you return.": "Buen trabajo. Respira una vez antes de volver.",
        "5-4-3-2-1 RESET": "RESET 5-4-3-2-1",
        "5-4-3-2-1": "5-4-3-2-1",
        "5-4-3-2-1 Reset": "Reset 5-4-3-2-1",
        "Ground yourself through your senses.": "Vuelve al presente a través de tus sentidos.",
        "Saved reset": "Reset guardado",
        "Today": "Hoy",
        "Things you can see": "Cosas que puedes ver",
        "Look around and name five visible details.": "Mira a tu alrededor y nombra cinco detalles visibles.",
        "Things you can touch": "Cosas que puedes tocar",
        "Notice textures, temperature, pressure or weight.": "Nota texturas, temperatura, presión o peso.",
        "Things you can hear": "Cosas que puedes oír",
        "Listen for three sounds near or far.": "Escucha tres sonidos cercanos o lejanos.",
        "Things you can smell": "Cosas que puedes oler",
        "Find two scents, even very subtle ones.": "Encuentra dos olores, aunque sean muy sutiles.",
        "Thing you can taste": "Algo que puedes saborear",
        "Notice one taste or sensation in your mouth.": "Nota un sabor o una sensación en tu boca.",
        "Write here": "Escribe aquí",
        "IKIGAI": "IKIGAI",
        "Find what pulls you forward.": "Encuentra lo que te impulsa.",
        "FROM LUCY": "DE LUCY",
        "Ikigai": "Ikigai",
        "Explore Ikigai, a Japanese concept that means \"a reason for being.\" It is the intersection of what you love, what you are good at, what the world needs, and what you can be paid for.": "Explora Ikigai, un concepto japonés que significa \"una razón de ser\". Es la intersección entre lo que amas, lo que se te da bien, lo que el mundo necesita y aquello por lo que te pueden pagar.",
        "Reset through your senses.": "Reinicia a través de tus sentidos.",
        "Let your attention land on the world around you.": "Deja que tu atención vuelva al mundo que te rodea.",
        "Clear": "Borrar",
        "Daily reflection": "Reflexión diaria",
        "Reflect. Learn. Grow.": "Reflexiona. Aprende. Crece.",
        "Save reflection": "Guardar reflexión",
        "Reflection calendar": "Calendario de reflexión",
        "How did you feel today?": "¿Cómo te sentiste hoy?",
        "SCIENCE BASED": "BASADO EN CIENCIA",
        "Why it helps": "Por qué ayuda",
        "Source": "Fuente",
        "Read the study": "Leer el estudio",
        "Box breathing": "Respiración cuadrada",
        "Box Breathing": "Respiración cuadrada",
        "Reset. Focus. Breathe.": "Reinicia. Enfócate. Respira.",
        "Breathe in sync.\nFollow the light around\nthe square.": "Respira al ritmo.\nSigue la luz alrededor\ndel cuadrado.",
        "End session": "Terminar sesión",
        "Session complete. Your nervous system got a reset.": "Sesión completada. Tu sistema nervioso recibió un reset.",
        "Inhale\n4 sec": "Inhala\n4 s",
        "Exhale\n4 sec": "Exhala\n4 s",
        "Hold\n4 sec": "Mantén\n4 s",
        "4s": "4 s",
        "Complete": "Completo",
        "%d of %d rounds": "%d de %d rondas",
        "Breathe in": "Inhala",
        "Breathe out": "Exhala",
        "Hold": "Mantén",
        "Restart": "Reiniciar",
        "Resume": "Reanudar",
        "Pause": "Pausar",
        "Swipe up for more from Lucy": "Desliza hacia arriba para ver más de Lucy",
        "Close video": "Cerrar video"
    ],
    .german: [
        "Your Goals": "Deine Ziele",
        "Level up. Day by day.": "Wachse. Tag für Tag.",
        "Goal status": "Zielstatus",
        "No active goals yet": "Noch keine aktiven Ziele",
        "No completed goals yet": "Noch keine abgeschlossenen Ziele",
        "Create a goal to turn your future vision into clear steps.": "Erstelle ein Ziel, um deine Zukunftsvision in klare Schritte zu verwandeln.",
        "Completed goals will appear here.": "Abgeschlossene Ziele erscheinen hier.",
        "Add new goal": "Neues Ziel hinzufügen",
        "No deadline": "Keine Deadline",
        "Design the life you want.": "Gestalte das Leben, das du willst.",
        "Future identity snapshot": "Momentaufnahme deiner zukünftigen Identität",
        "Edit": "Bearbeiten",
        "Edit Future Me": "Zukunfts-Ich bearbeiten",
        "Edit visions": "Visionen bearbeiten",
        "Choose current image": "Aktuelles Bild wählen",
        "Choose future visualization": "Zukunftsvisualisierung wählen",
        "Remove current image": "Aktuelles Bild entfernen",
        "Remove future visualization": "Zukunftsvisualisierung entfernen",
        "WHO AM I BECOMING?": "WER WERDE ICH?",
        "MY IDENTITY PILLARS": "MEINE IDENTITÄTSSÄULEN",
        "Stay motivated": "Bleib motiviert",
        "Your daily fuel to stay motivated.": "Dein täglicher Antrieb, um motiviert zu bleiben.",
        "More videos are coming soon.": "Weitere Videos kommen bald.",
        "All": "Alle",
        "Mindset": "Mindset",
        "Discipline": "Disziplin",
        "Growth": "Wachstum",
        "Motivation": "Motivation",
        "%d MIN FOCUS SESSION": "%d MIN FOKUSSESSION",
        "Focus Session": "Fokussession",
        "Short focused sessions boost productivity\nand reduce stress.": "Kurze Fokussessions steigern die Produktivität\nund reduzieren Stress.",
        "Focus time": "Fokuszeit",
        "Set focus time": "Fokuszeit einstellen",
        "%d min": "%d Min.",
        "Pause Focus Session": "Fokussession pausieren",
        "Start Focus Session": "Fokussession starten",
        "Focus complete": "Fokus abgeschlossen",
        "%d min focus": "%d Min. Fokus",
        "Nice work. Take one breath before you return.": "Gut gemacht. Atme einmal durch, bevor du zurückkehrst.",
        "5-4-3-2-1 RESET": "5-4-3-2-1 RESET",
        "5-4-3-2-1": "5-4-3-2-1",
        "5-4-3-2-1 Reset": "5-4-3-2-1 Reset",
        "Ground yourself through your senses.": "Verankere dich über deine Sinne.",
        "Saved reset": "Reset gespeichert",
        "Today": "Heute",
        "Things you can see": "Dinge, die du sehen kannst",
        "Look around and name five visible details.": "Schau dich um und nenne fünf sichtbare Details.",
        "Things you can touch": "Dinge, die du berühren kannst",
        "Notice textures, temperature, pressure or weight.": "Achte auf Texturen, Temperatur, Druck oder Gewicht.",
        "Things you can hear": "Dinge, die du hören kannst",
        "Listen for three sounds near or far.": "Höre auf drei Geräusche in der Nähe oder Ferne.",
        "Things you can smell": "Dinge, die du riechen kannst",
        "Find two scents, even very subtle ones.": "Finde zwei Gerüche, auch wenn sie sehr fein sind.",
        "Thing you can taste": "Etwas, das du schmecken kannst",
        "Notice one taste or sensation in your mouth.": "Nimm einen Geschmack oder ein Gefühl in deinem Mund wahr.",
        "Write here": "Hier schreiben",
        "IKIGAI": "IKIGAI",
        "Find what pulls you forward.": "Finde, was dich nach vorn zieht.",
        "FROM LUCY": "VON LUCY",
        "Ikigai": "Ikigai",
        "Explore Ikigai, a Japanese concept that means \"a reason for being.\" It is the intersection of what you love, what you are good at, what the world needs, and what you can be paid for.": "Erkunde Ikigai, ein japanisches Konzept, das \"ein Grund zu sein\" bedeutet. Es liegt dort, wo sich das, was du liebst, was du gut kannst, was die Welt braucht und wofür du bezahlt werden kannst, überschneiden.",
        "Reset through your senses.": "Reset über deine Sinne.",
        "Let your attention land on the world around you.": "Lass deine Aufmerksamkeit in der Welt um dich herum landen.",
        "Clear": "Leeren",
        "Daily reflection": "Tägliche Reflexion",
        "Reflect. Learn. Grow.": "Reflektieren. Lernen. Wachsen.",
        "Save reflection": "Reflexion speichern",
        "Reflection calendar": "Reflexionskalender",
        "How did you feel today?": "Wie hast du dich heute gefühlt?",
        "SCIENCE BASED": "WISSENSCHAFTLICH",
        "Why it helps": "Warum es hilft",
        "Source": "Quelle",
        "Read the study": "Studie lesen",
        "Box breathing": "Box Breathing",
        "Box Breathing": "Box Breathing",
        "Reset. Focus. Breathe.": "Reset. Fokus. Atmen.",
        "Breathe in sync.\nFollow the light around\nthe square.": "Atme im Rhythmus.\nFolge dem Licht um\ndas Quadrat.",
        "End session": "Session beenden",
        "Session complete. Your nervous system got a reset.": "Session abgeschlossen. Dein Nervensystem hat einen Reset bekommen.",
        "Inhale\n4 sec": "Einatmen\n4 Sek.",
        "Exhale\n4 sec": "Ausatmen\n4 Sek.",
        "Hold\n4 sec": "Halten\n4 Sek.",
        "4s": "4 s",
        "Complete": "Abgeschlossen",
        "%d of %d rounds": "%d von %d Runden",
        "Breathe in": "Einatmen",
        "Breathe out": "Ausatmen",
        "Hold": "Halten",
        "Restart": "Neu starten",
        "Resume": "Fortsetzen",
        "Pause": "Pausieren",
        "Swipe up for more from Lucy": "Wische nach oben für mehr von Lucy",
        "Close video": "Video schließen"
    ],
    .french: [
        "Your Goals": "Tes objectifs",
        "Level up. Day by day.": "Un pas après l’autre.",
        "Goal status": "Statut de l’objectif",
        "No active goals yet": "Aucun objectif actif pour l’instant",
        "No completed goals yet": "Aucun objectif terminé pour l’instant",
        "Create a goal to turn your future vision into clear steps.": "Crée un objectif pour transformer ta vision future en étapes claires.",
        "Completed goals will appear here.": "Les objectifs terminés apparaîtront ici.",
        "Add new goal": "Ajouter un objectif",
        "No deadline": "Pas d’échéance",
        "Design the life you want.": "Dessine la vie que tu veux.",
        "Future identity snapshot": "Aperçu de ton identité future",
        "Edit": "Modifier",
        "Edit Future Me": "Modifier Moi futur",
        "Edit visions": "Modifier les visions",
        "Choose current image": "Choisir l’image actuelle",
        "Choose future visualization": "Choisir la visualisation future",
        "Remove current image": "Supprimer l’image actuelle",
        "Remove future visualization": "Supprimer la visualisation future",
        "WHO AM I BECOMING?": "QUI SUIS-JE EN TRAIN DE DEVENIR ?",
        "MY IDENTITY PILLARS": "MES PILIERS D’IDENTITÉ",
        "Stay motivated": "Reste motivé",
        "Your daily fuel to stay motivated.": "Ton élan quotidien pour rester motivé.",
        "More videos are coming soon.": "D’autres vidéos arrivent bientôt.",
        "All": "Tout",
        "Mindset": "État d’esprit",
        "Discipline": "Discipline",
        "Growth": "Croissance",
        "Motivation": "Motivation",
        "%d MIN FOCUS SESSION": "SESSION DE FOCUS DE %d MIN",
        "Focus Session": "Session de focus",
        "Short focused sessions boost productivity\nand reduce stress.": "Les courtes sessions de focus boostent la productivité\net réduisent le stress.",
        "Focus time": "Temps de focus",
        "Set focus time": "Définir le temps de focus",
        "%d min": "%d min",
        "Pause Focus Session": "Mettre la session en pause",
        "Start Focus Session": "Démarrer la session de focus",
        "Focus complete": "Focus terminé",
        "%d min focus": "%d min de focus",
        "Nice work. Take one breath before you return.": "Beau travail. Prends une respiration avant de revenir.",
        "5-4-3-2-1 RESET": "RESET 5-4-3-2-1",
        "5-4-3-2-1": "5-4-3-2-1",
        "5-4-3-2-1 Reset": "Reset 5-4-3-2-1",
        "Ground yourself through your senses.": "Ancre-toi grâce à tes sens.",
        "Saved reset": "Reset enregistré",
        "Today": "Aujourd’hui",
        "Things you can see": "Choses que tu peux voir",
        "Look around and name five visible details.": "Regarde autour de toi et nomme cinq détails visibles.",
        "Things you can touch": "Choses que tu peux toucher",
        "Notice textures, temperature, pressure or weight.": "Remarque les textures, la température, la pression ou le poids.",
        "Things you can hear": "Choses que tu peux entendre",
        "Listen for three sounds near or far.": "Écoute trois sons proches ou lointains.",
        "Things you can smell": "Choses que tu peux sentir",
        "Find two scents, even very subtle ones.": "Trouve deux odeurs, même très subtiles.",
        "Thing you can taste": "Une chose que tu peux goûter",
        "Notice one taste or sensation in your mouth.": "Remarque un goût ou une sensation dans ta bouche.",
        "Write here": "Écris ici",
        "IKIGAI": "IKIGAI",
        "Find what pulls you forward.": "Trouve ce qui te tire vers l’avant.",
        "FROM LUCY": "DE LUCY",
        "Ikigai": "Ikigai",
        "Explore Ikigai, a Japanese concept that means \"a reason for being.\" It is the intersection of what you love, what you are good at, what the world needs, and what you can be paid for.": "Explore l’Ikigai, un concept japonais qui signifie \"une raison d’être\". C’est le croisement entre ce que tu aimes, ce que tu fais bien, ce dont le monde a besoin et ce pour quoi tu peux être rémunéré.",
        "Reset through your senses.": "Reviens à toi grâce à tes sens.",
        "Let your attention land on the world around you.": "Laisse ton attention se poser sur le monde autour de toi.",
        "Clear": "Effacer",
        "Daily reflection": "Réflexion quotidienne",
        "Reflect. Learn. Grow.": "Réfléchis. Apprends. Grandis.",
        "Save reflection": "Enregistrer la réflexion",
        "Reflection calendar": "Calendrier de réflexion",
        "How did you feel today?": "Comment t’es-tu senti aujourd’hui ?",
        "SCIENCE BASED": "BASÉ SUR LA SCIENCE",
        "Why it helps": "Pourquoi ça aide",
        "Source": "Source",
        "Read the study": "Lire l’étude",
        "Box breathing": "Respiration carrée",
        "Box Breathing": "Respiration carrée",
        "Reset. Focus. Breathe.": "Reviens. Concentre-toi. Respire.",
        "Breathe in sync.\nFollow the light around\nthe square.": "Respire au rythme.\nSuis la lumière autour\ndu carré.",
        "End session": "Terminer la session",
        "Session complete. Your nervous system got a reset.": "Session terminée. Ton système nerveux a eu son reset.",
        "Inhale\n4 sec": "Inspire\n4 s",
        "Exhale\n4 sec": "Expire\n4 s",
        "Hold\n4 sec": "Retiens\n4 s",
        "4s": "4 s",
        "Complete": "Terminé",
        "%d of %d rounds": "%d sur %d cycles",
        "Breathe in": "Inspire",
        "Breathe out": "Expire",
        "Hold": "Retiens",
        "Restart": "Redémarrer",
        "Resume": "Reprendre",
        "Pause": "Pause",
        "Swipe up for more from Lucy": "Glisse vers le haut pour plus de Lucy",
        "Close video": "Fermer la vidéo"
    ],
    .czech: [
        "Your Goals": "Tvoje cíle",
        "Level up. Day by day.": "Level up. Den za dnem.",
        "Goal status": "Stav cíle",
        "No active goals yet": "Zatím žádné aktivní cíle",
        "No completed goals yet": "Zatím žádné dokončené cíle",
        "Create a goal to turn your future vision into clear steps.": "Vytvoř si cíl a proměň svou budoucí vizi v jasné kroky.",
        "Completed goals will appear here.": "Dokončené cíle se objeví tady.",
        "Add new goal": "Přidat nový cíl",
        "No deadline": "Bez deadlinu",
        "Design the life you want.": "Navrhni život, který chceš žít.",
        "Future identity snapshot": "Momentka budoucí identity",
        "Edit": "Upravit",
        "Edit Future Me": "Upravit Budoucí já",
        "Edit visions": "Upravit vize",
        "Choose current image": "Vybrat aktuální fotku",
        "Choose future visualization": "Vybrat budoucí vizualizaci",
        "Remove current image": "Odebrat aktuální fotku",
        "Remove future visualization": "Odebrat budoucí vizualizaci",
        "WHO AM I BECOMING?": "KÝM SE STÁVÁM?",
        "MY IDENTITY PILLARS": "MOJE PILÍŘE IDENTITY",
        "Stay motivated": "Zůstaň motivovaný",
        "Your daily fuel to stay motivated.": "Tvoje denní palivo pro motivaci.",
        "More videos are coming soon.": "Další videa brzy přibudou.",
        "All": "Vše",
        "Mindset": "Mindset",
        "Discipline": "Disciplína",
        "Growth": "Růst",
        "Motivation": "Motivace",
        "%d MIN FOCUS SESSION": "%d MIN FOCUS SESSION",
        "Focus Session": "Focus session",
        "Short focused sessions boost productivity\nand reduce stress.": "Krátké soustředěné bloky zvyšují produktivitu\na snižují stres.",
        "Focus time": "Čas soustředění",
        "Set focus time": "Nastav čas soustředění",
        "%d min": "%d min",
        "Pause Focus Session": "Pozastavit focus session",
        "Start Focus Session": "Spustit focus session",
        "Focus complete": "Focus dokončen",
        "%d min focus": "%d min focus",
        "Nice work. Take one breath before you return.": "Dobrá práce. Než se vrátíš, jednou se nadechni.",
        "5-4-3-2-1 RESET": "5-4-3-2-1 RESET",
        "5-4-3-2-1": "5-4-3-2-1",
        "5-4-3-2-1 Reset": "5-4-3-2-1 Reset",
        "Ground yourself through your senses.": "Uzemni se skrze své smysly.",
        "Saved reset": "Uložený reset",
        "Today": "Dnes",
        "Things you can see": "Věci, které vidíš",
        "Look around and name five visible details.": "Rozhlédni se a pojmenuj pět viditelných detailů.",
        "Things you can touch": "Věci, kterých se můžeš dotknout",
        "Notice textures, temperature, pressure or weight.": "Všimni si textur, teploty, tlaku nebo váhy.",
        "Things you can hear": "Věci, které slyšíš",
        "Listen for three sounds near or far.": "Najdi tři zvuky blízko nebo daleko.",
        "Things you can smell": "Věci, které cítíš",
        "Find two scents, even very subtle ones.": "Najdi dvě vůně, i kdyby byly úplně jemné.",
        "Thing you can taste": "Jedna chuť, kterou vnímáš",
        "Notice one taste or sensation in your mouth.": "Všimni si jedné chuti nebo pocitu v ústech.",
        "Write here": "Napiš sem",
        "IKIGAI": "IKIGAI",
        "Find what pulls you forward.": "Najdi, co tě táhne dopředu.",
        "FROM LUCY": "OD LUCY",
        "Ikigai": "Ikigai",
        "Explore Ikigai, a Japanese concept that means \"a reason for being.\" It is the intersection of what you love, what you are good at, what the world needs, and what you can be paid for.": "Prozkoumej Ikigai, japonský koncept, který znamená \"důvod bytí\". Je to průnik toho, co miluješ, v čem jsi dobrý, co svět potřebuje a za co ti lidé mohou zaplatit.",
        "Reset through your senses.": "Resetuj se skrze své smysly.",
        "Let your attention land on the world around you.": "Nech svou pozornost dopadnout na svět kolem sebe.",
        "Clear": "Vymazat",
        "Daily reflection": "Denní reflexe",
        "Reflect. Learn. Grow.": "Reflektuj. Uč se. Rost.",
        "Save reflection": "Uložit reflexi",
        "Reflection calendar": "Kalendář reflexí",
        "How did you feel today?": "Jak ses dnes cítil?",
        "SCIENCE BASED": "VĚDECKY PODLOŽENO",
        "Why it helps": "Proč to pomáhá",
        "Source": "Zdroj",
        "Read the study": "Přečíst studii",
        "Box breathing": "Box breathing",
        "Box Breathing": "Box breathing",
        "Reset. Focus. Breathe.": "Reset. Fokus. Nádech.",
        "Breathe in sync.\nFollow the light around\nthe square.": "Dýchej v rytmu.\nSleduj světlo kolem\nčtverce.",
        "End session": "Ukončit session",
        "Session complete. Your nervous system got a reset.": "Session hotová. Tvůj nervový systém dostal reset.",
        "Inhale\n4 sec": "Nádech\n4 s",
        "Exhale\n4 sec": "Výdech\n4 s",
        "Hold\n4 sec": "Zadrž\n4 s",
        "4s": "4 s",
        "Complete": "Hotovo",
        "%d of %d rounds": "%d z %d kol",
        "Breathe in": "Nádech",
        "Breathe out": "Výdech",
        "Hold": "Zadrž",
        "Restart": "Restartovat",
        "Resume": "Pokračovat",
        "Pause": "Pauza",
        "Swipe up for more from Lucy": "Přejeď nahoru pro víc od Lucy",
        "Close video": "Zavřít video"
    ],
    .portuguese: [
        "Your Goals": "As tuas metas",
        "Level up. Day by day.": "Evolui. Dia após dia.",
        "Goal status": "Estado da meta",
        "No active goals yet": "Ainda não há metas ativas",
        "No completed goals yet": "Ainda não há metas concluídas",
        "Create a goal to turn your future vision into clear steps.": "Cria uma meta para transformar a tua visão futura em passos claros.",
        "Completed goals will appear here.": "As metas concluídas vão aparecer aqui.",
        "Add new goal": "Adicionar nova meta",
        "No deadline": "Sem prazo",
        "Design the life you want.": "Desenha a vida que queres.",
        "Future identity snapshot": "Retrato da tua identidade futura",
        "Edit": "Editar",
        "Edit Future Me": "Editar Eu futuro",
        "Edit visions": "Editar visões",
        "Choose current image": "Escolher imagem atual",
        "Choose future visualization": "Escolher visualização futura",
        "Remove current image": "Remover imagem atual",
        "Remove future visualization": "Remover visualização futura",
        "WHO AM I BECOMING?": "EM QUEM ME ESTOU A TORNAR?",
        "MY IDENTITY PILLARS": "OS MEUS PILARES DE IDENTIDADE",
        "Stay motivated": "Mantém-te motivado",
        "Your daily fuel to stay motivated.": "O teu impulso diário para continuar motivado.",
        "More videos are coming soon.": "Mais vídeos chegam em breve.",
        "All": "Tudo",
        "Mindset": "Mentalidade",
        "Discipline": "Disciplina",
        "Growth": "Crescimento",
        "Motivation": "Motivação",
        "%d MIN FOCUS SESSION": "SESSÃO DE FOCO DE %d MIN",
        "Focus Session": "Sessão de foco",
        "Short focused sessions boost productivity\nand reduce stress.": "Sessões curtas de foco aumentam a produtividade\ne reduzem o stress.",
        "Focus time": "Tempo de foco",
        "Set focus time": "Definir tempo de foco",
        "%d min": "%d min",
        "Pause Focus Session": "Pausar sessão de foco",
        "Start Focus Session": "Iniciar sessão de foco",
        "Focus complete": "Foco concluído",
        "%d min focus": "%d min de foco",
        "Nice work. Take one breath before you return.": "Bom trabalho. Respira uma vez antes de voltares.",
        "5-4-3-2-1 RESET": "RESET 5-4-3-2-1",
        "5-4-3-2-1": "5-4-3-2-1",
        "5-4-3-2-1 Reset": "Reset 5-4-3-2-1",
        "Ground yourself through your senses.": "Aterra-te através dos teus sentidos.",
        "Saved reset": "Reset guardado",
        "Today": "Hoje",
        "Things you can see": "Coisas que consegues ver",
        "Look around and name five visible details.": "Olha à tua volta e nomeia cinco detalhes visíveis.",
        "Things you can touch": "Coisas em que podes tocar",
        "Notice textures, temperature, pressure or weight.": "Repara em texturas, temperatura, pressão ou peso.",
        "Things you can hear": "Coisas que consegues ouvir",
        "Listen for three sounds near or far.": "Escuta três sons perto ou longe.",
        "Things you can smell": "Coisas que consegues cheirar",
        "Find two scents, even very subtle ones.": "Encontra dois cheiros, mesmo que sejam muito subtis.",
        "Thing you can taste": "Algo que consegues saborear",
        "Notice one taste or sensation in your mouth.": "Repara num sabor ou sensação na tua boca.",
        "Write here": "Escreve aqui",
        "IKIGAI": "IKIGAI",
        "Find what pulls you forward.": "Encontra o que te puxa para a frente.",
        "FROM LUCY": "DA LUCY",
        "Ikigai": "Ikigai",
        "Explore Ikigai, a Japanese concept that means \"a reason for being.\" It is the intersection of what you love, what you are good at, what the world needs, and what you can be paid for.": "Explora Ikigai, um conceito japonês que significa \"uma razão de ser\". É a interseção entre o que amas, aquilo em que és bom, o que o mundo precisa e aquilo pelo qual podes ser pago.",
        "Reset through your senses.": "Faz reset através dos teus sentidos.",
        "Let your attention land on the world around you.": "Deixa a tua atenção pousar no mundo à tua volta.",
        "Clear": "Limpar",
        "Daily reflection": "Reflexão diária",
        "Reflect. Learn. Grow.": "Reflete. Aprende. Cresce.",
        "Save reflection": "Guardar reflexão",
        "Reflection calendar": "Calendário de reflexão",
        "How did you feel today?": "Como te sentiste hoje?",
        "SCIENCE BASED": "BASEADO EM CIÊNCIA",
        "Why it helps": "Porque ajuda",
        "Source": "Fonte",
        "Read the study": "Ler o estudo",
        "Box breathing": "Respiração em caixa",
        "Box Breathing": "Respiração em caixa",
        "Reset. Focus. Breathe.": "Reset. Foco. Respira.",
        "Breathe in sync.\nFollow the light around\nthe square.": "Respira ao ritmo.\nSegue a luz à volta\ndo quadrado.",
        "End session": "Terminar sessão",
        "Session complete. Your nervous system got a reset.": "Sessão concluída. O teu sistema nervoso recebeu um reset.",
        "Inhale\n4 sec": "Inspira\n4 s",
        "Exhale\n4 sec": "Expira\n4 s",
        "Hold\n4 sec": "Segura\n4 s",
        "4s": "4 s",
        "Complete": "Concluído",
        "%d of %d rounds": "%d de %d rondas",
        "Breathe in": "Inspira",
        "Breathe out": "Expira",
        "Hold": "Segura",
        "Restart": "Reiniciar",
        "Resume": "Retomar",
        "Pause": "Pausar",
        "Swipe up for more from Lucy": "Desliza para cima para ver mais da Lucy",
        "Close video": "Fechar vídeo"
    ]
]


private let levelUpStoreKitPaywallEnabled = true
private let levelUpTestPromoCode = "FREE"
private let levelUpAnnualProductId = LevelUpStoreKitService.annualProductId
private let levelUpMonthlyProductId = LevelUpStoreKitService.monthlyProductId
private let levelUpAppStoreReviewURL: URL? = nil
private let homeRoutineTaskSpacing: CGFloat = 7
private let homeRoutineRoutineSpacing: CGFloat = 10
private let homeEveningRoutineTopSpacing: CGFloat = homeRoutineTaskSpacing
private let homeTaskSpacing: CGFloat = 22
private let homeRoutineRowHeight: CGFloat = 112
private let goalCardGridSpacing: CGFloat = 10
private let habitTitleCharacterLimit = 20

private struct LevelUpCardColorOption: Identifiable {
    let id: String
    let name: String
    let hex: Int?
    let color: Color
}

private let levelUpCardColorOptions: [LevelUpCardColorOption] = [
    LevelUpCardColorOption(id: "white", name: "White", hex: nil, color: .white),
    LevelUpCardColorOption(id: "beige", name: "Beige", hex: 0xECE7E0, color: Color(hex: 0xECE7E0)),
    LevelUpCardColorOption(id: "gray", name: "Gray", hex: 0xBDB8B2, color: Color(hex: 0xBDB8B2)),
    LevelUpCardColorOption(id: "charcoal", name: "Charcoal gray", hex: 0x373737, color: Color(hex: 0x373737)),
    LevelUpCardColorOption(id: "black", name: "Black", hex: 0x000000, color: .black),
    LevelUpCardColorOption(id: "deepSage", name: "Deep Sage", hex: 0x4F6A3F, color: Color(hex: 0x4F6A3F)),
    LevelUpCardColorOption(id: "forest", name: "Forest", hex: 0x2F5D50, color: Color(hex: 0x2F5D50)),
    LevelUpCardColorOption(id: "olive", name: "Olive", hex: 0x7A7F45, color: Color(hex: 0x7A7F45)),
    LevelUpCardColorOption(id: "deepClay", name: "Deep Clay", hex: 0x8F4938, color: Color(hex: 0x8F4938)),
    LevelUpCardColorOption(id: "terracotta", name: "Terracotta", hex: 0xC06F45, color: Color(hex: 0xC06F45)),
    LevelUpCardColorOption(id: "gold", name: "Gold", hex: 0xD69B32, color: Color(hex: 0xD69B32)),
    LevelUpCardColorOption(id: "insightBlue", name: "Insight Blue", hex: 0x5B7894, color: Color(hex: 0x5B7894)),
    LevelUpCardColorOption(id: "deepTeal", name: "Deep Teal", hex: 0x3F7771, color: Color(hex: 0x3F7771)),
    LevelUpCardColorOption(id: "futurePlum", name: "Future Plum", hex: 0x8E6F97, color: Color(hex: 0x8E6F97)),
    LevelUpCardColorOption(id: "dustyRose", name: "Dusty Rose", hex: 0xB47C79, color: Color(hex: 0xB47C79)),
    LevelUpCardColorOption(id: "lavenderGray", name: "Lavender Gray", hex: 0xA9A1B8, color: Color(hex: 0xA9A1B8))
]

private let levelUpCardColorSwatchSize: CGFloat = 30
private let levelUpCardColorGridSpacing: CGFloat = 8
private let levelUpCardColorGridColumns = Array(
    repeating: GridItem(.flexible(minimum: levelUpCardColorSwatchSize), spacing: levelUpCardColorGridSpacing, alignment: .center),
    count: 8
)

private func isTintSelected(_ optionHex: Int?, _ selectedHex: Int?) -> Bool {
    optionHex == selectedHex || (optionHex == nil && selectedHex == 0xFFFFFF)
}

private func isLightTint(_ hex: Int?) -> Bool {
    hex == nil || hex == 0xFFFFFF || hex == 0xECE7E0 || hex == 0xBDB8B2 || hex == 0xD69B32 || hex == 0xA9A1B8
}

private let levelUpLifeAreaIconOptions = [
    "sparkles", "pencil", "heart", "dumbbell", "briefcase", "chart.line.uptrend.xyaxis", "dollarsign.circle",
    "leaf", "brain.head.profile", "figure.walk", "book", "paintpalette",
    "globe", "lightbulb", "house", "star", "camera",
    "moon", "sun.max", "flame", "bolt", "mountain.2", "person.2",
    "graduationcap", "fork.knife", "airplane", "shower", "drop", "figure.run", "calendar"
]

private func defaultLifeAreaIcon(_ area: String, customIcons: [String: String] = [:]) -> String {
    if let customIcon = customIcons[area] { return customIcon }
    switch area {
    case "Relationships": return "heart"
    case "Health": return "dumbbell"
    case "Fitness": return "dumbbell"
    case "Mindset": return "brain.head.profile"
    case "Finance": return "dollarsign.circle"
    case "Personal": return "person"
    case "Personal growth": return "leaf"
    case "Adventure": return "mountain.2"
    case "Career": return "briefcase"
    default: return "sparkles"
    }
}

private func keyboardDoneButton(action: @escaping () -> Void) -> some View {
    Button(action: action) {
        Text(L("Done"))
            .font(LevelUpFont.body1Emphasized())
            .foregroundStyle(.black)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .frame(width: 72, height: 38)
            .background(.white, in: Capsule(style: .continuous))
    }
    .buttonStyle(.plain)
    .accessibilityLabel(L("Done"))
}

private func levelUpFirstName(_ name: String, fallback: String = "there") -> String {
    name
        .trimmingCharacters(in: .whitespacesAndNewlines)
        .split(whereSeparator: { $0.isWhitespace })
        .first
        .map(String.init) ?? fallback
}

private func levelUpResolvedFirstName(userName: String, accountName: String?, fallback: String = "") -> String {
    let trimmedUserName = userName.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmedUserName.isEmpty == false {
        return levelUpFirstName(trimmedUserName, fallback: fallback)
    }

    let trimmedAccountName = accountName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    if trimmedAccountName.isEmpty == false {
        return levelUpFirstName(trimmedAccountName, fallback: fallback)
    }

    return fallback
}

private func levelUpMoodColor(for mood: Int) -> Color {
    switch mood {
    case 0: return Color(red: 0.68, green: 0.86, blue: 0.64)
    case 1: return Color(red: 0.78, green: 0.84, blue: 0.62)
    case 2: return Color(red: 0.92, green: 0.80, blue: 0.42)
    case 3: return Color(red: 0.88, green: 0.56, blue: 0.42)
    default: return Color(red: 0.80, green: 0.34, blue: 0.32)
    }
}

struct FocusSessionActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var endDate: Date
        var isPaused: Bool
        var title: String
    }

    var title: String
}

private extension String {
    func withTrailingSentencePeriod() -> String {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else { return trimmed }
        if let last = trimmed.last, ".!?".contains(last) {
            return trimmed
        }
        return trimmed + "."
    }
}

private enum LevelUpHaptics {
    static let enabledKey = "level_up_haptics_enabled"

    static func tapIfEnabled() {
        guard UserDefaults.standard.object(forKey: enabledKey) as? Bool ?? true else {
            return
        }

        UIImpactFeedbackGenerator(style: .light)
            .impactOccurred()
    }

    // MARK: - Onboarding typing

    @MainActor
    static func typingTickIfEnabled() {
        guard UserDefaults.standard.object(forKey: enabledKey) as? Bool ?? true else {
            return
        }

        let generator = UIImpactFeedbackGenerator(style: .light)

        generator.prepare()

        generator.impactOccurred(
            intensity: 0.32
        )
    }

    // MARK: - Onboarding final logo

    @MainActor
    static func launchVideoPatternIfEnabled() async {
        guard UserDefaults.standard.object(forKey: enabledKey) as? Bool ?? true else {
            return
        }

        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else {
            return
        }

        do {
            let engine = try CHHapticEngine()
            try await engine.start()

            let firstPulse = CHHapticEvent(
                eventType: .hapticContinuous,
                parameters: [
                    CHHapticEventParameter(
                        parameterID: .hapticIntensity,
                        value: 0.8
                    ),
                    CHHapticEventParameter(
                        parameterID: .hapticSharpness,
                        value: 0.5
                    )
                ],
                relativeTime: 0.0,
                duration: 0.3
            )

            let secondPulse = CHHapticEvent(
                eventType: .hapticContinuous,
                parameters: [
                    CHHapticEventParameter(
                        parameterID: .hapticIntensity,
                        value: 1.0
                    ),
                    CHHapticEventParameter(
                        parameterID: .hapticSharpness,
                        value: 0.6
                    )
                ],
                relativeTime: 0.4,
                duration: 0.6
            )

            let pattern = try CHHapticPattern(
                events: [
                    firstPulse,
                    secondPulse
                ],
                parameters: []
            )

            let player = try engine.makePlayer(with: pattern)

            try player.start(atTime: 0)

            // Keep the engine alive for the full pattern.
            try? await Task.sleep(
                nanoseconds: 1_100_000_000
            )

            try? await engine.stop()

        } catch {
            print("Haptic pattern failed: \(error)")
        }
    }
}

// MARK: - App Shell

struct LevelUpRootView: View {
    @EnvironmentObject private var state: LevelUpAppState
    @AppStorage(LevelUpColor.darkTextModeKey) private var darkTextMode = true
    @AppStorage("level_up_pending_future_letter_open") private var shouldOpenFutureLetter = false
    @State private var showLaunchVideo = true
    @State private var isShowingFutureLetterReadOnly = false
    @State private var hasPreparedLaunchVideoForCurrentOpen = false

    private var launchVideoURL: URL? {
        bundledVideoURL(named: "launch_screen")
    }

    var body: some View {
        ZStack {
            Color(hex: 0x807974)
                .ignoresSafeArea()

            LevelUpAppBackground()
                .ignoresSafeArea()

            if state.didRecentlyDeleteAccount {
                LevelUpSignedOutFarewellView(
                    iconName: "checkmark.circle",
                    title: "Account deleted",
                    message: "Your level up. account data was deleted and you are now signed out."
                ) {
                    state.dismissAccountDeletedMessage()
                }
            } else if state.didRecentlySignOut {
                LevelUpSignedOutFarewellView {
                    state.dismissSignOutMessage()
                }
            } else if state.hasFinishedInitialLoad == false && state.authSession?.isSignedIn == true {
                LevelUpAppBackground()
                    .ignoresSafeArea()
            } else if state.hasFinishedInitialLoad == false {
                LevelUpOnboardingView()
            } else if state.user.onboardingCompleted && state.authSession?.isSignedIn == true {
                MainShellView()
                    .id(darkTextMode)
            } else {
                LevelUpOnboardingView()
            }

            if showLaunchVideo, shouldShowLaunchVideo, let launchVideoURL {
                LevelUpStartupVideoView(
    url: launchVideoURL,
    hapticDelay: 0,
    showsSkipHint: false
) {
    withAnimation(.easeOut(duration: 0.18)) {
        showLaunchVideo = false
    }
}
                .transition(.opacity)
                .zIndex(20)
            }
        }
        .simultaneousGesture(TapGesture().onEnded {
            LevelUpHaptics.tapIfEnabled()
        })
        .onAppear {
            prepareLaunchVideoForCurrentOpen()
            handleFutureLetterRouteRequest()
            LevelUpAnalytics.screen("root", class: "LevelUpRootView")
        }
        .onChange(of: state.hasFinishedInitialLoad) { _, _ in
            prepareLaunchVideoForCurrentOpen()
        }
        .onChange(of: shouldOpenFutureLetter) { _, newValue in
            if newValue {
                handleFutureLetterRouteRequest()
            }
        }
        .onChange(of: showLaunchVideo) { _, _ in
            handleFutureLetterRouteRequest()
        }
        .onChange(of: state.user.onboardingCompleted) { _, _ in
            handleFutureLetterRouteRequest()
        }
        .onChange(of: state.authSession?.userId) { _, _ in
            handleFutureLetterRouteRequest()
        }
        .onReceive(NotificationCenter.default.publisher(for: .levelUpFutureLetterRequested)) { _ in
            shouldOpenFutureLetter = true
            handleFutureLetterRouteRequest()
        }
        .fullScreenCover(isPresented: communityFeedbackPromptBinding) {
            LucyCommunityFeedbackScreen(
                appOpenCount: state.signedInAppOpenCount,
                onRate: { rating in
                    state.recordCommunityFeedbackRating(
                        rating,
                        appStoreURLAvailable: rating >= 4 || levelUpAppStoreReviewURL != nil,
                        usesNativeReviewPrompt: rating >= 4
                    )
                },
                onSubmitFeedback: { rating, message in
                    await state.submitCommunityFeedback(rating: rating, message: message)
                },
                onClose: { source in
                    state.dismissCommunityFeedbackPrompt(source: source)
                }
            )
        }
        .fullScreenCover(isPresented: $isShowingFutureLetterReadOnly) {
            FutureLetterReadOnlyScreen(userName: levelUpResolvedFirstName(userName: state.user.name, accountName: state.authSession?.displayName))
        }
    }

    private var communityFeedbackPromptBinding: Binding<Bool> {
        Binding(
            get: {
                state.shouldShowCommunityFeedbackPrompt &&
                showLaunchVideo == false &&
                isShowingFutureLetterReadOnly == false &&
                state.authSession?.isSignedIn == true
            },
            set: { isPresented in
                if isPresented == false {
                    state.dismissCommunityFeedbackPrompt(source: "system")
                }
            }
        )
    }

    private var shouldShowLaunchVideo: Bool {
        state.didRecentlySignOut == false &&
        state.authSession?.isSignedIn == true &&
        (state.hasFinishedInitialLoad == false || state.user.onboardingCompleted)
    }

    private func prepareLaunchVideoForCurrentOpen() {
        guard hasPreparedLaunchVideoForCurrentOpen == false,
              state.hasFinishedInitialLoad,
              shouldShowLaunchVideo else { return }
        hasPreparedLaunchVideoForCurrentOpen = true
        showLaunchVideo = true
    }

    private func handleFutureLetterRouteRequest() {
        guard shouldOpenFutureLetter else { return }
        if showLaunchVideo {
            showLaunchVideo = false
        }
        guard state.user.onboardingCompleted,
              state.authSession?.isSignedIn == true,
              showLaunchVideo == false else { return }
        guard isShowingFutureLetterReadOnly == false else { return }
        shouldOpenFutureLetter = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
            guard state.user.onboardingCompleted,
                  state.authSession?.isSignedIn == true,
                  isShowingFutureLetterReadOnly == false else { return }
            isShowingFutureLetterReadOnly = true
        }
    }
}

struct MainShellView: View {
    @EnvironmentObject private var state: LevelUpAppState
    @Environment(\.scenePhase) private var scenePhase
    @State private var isShowingLucyMessage = false
    @State private var lucyMessage = "\"Identity precedes behaviour. Every small step is not just building habits, you are becoming someone who does these things.\""
    @State private var tabResetToken = UUID()
    @State private var didEnterBackground = false
    @AppStorage("level_up_show_first_goal_lucy_message") private var shouldShowFirstGoalLucyMessage = false
    @AppStorage("level_up_first_goal_guidance_step") private var firstGoalGuidanceStep = 0
    @AppStorage("level_up_lucy_message_unread") private var hasUnreadLucyMessage = true

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color(hex: 0x807974)
                .ignoresSafeArea()

            LevelUpAppBackground()
                .ignoresSafeArea()

            tabs

            firstGoalGuidanceOverlay

            if isShowingLucyMessage {
                Color.black.opacity(0.001)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.spring(response: 0.24, dampingFraction: 0.9)) {
                            isShowingLucyMessage = false
                        }
                    }

                LucyCoachMessage(message: lucyMessage)
                    .padding(.trailing, 18)
                    .padding(.top, 106)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(2)
            }
        }
        .background(LevelUpAppBackground().ignoresSafeArea())
        .onAppear {
            LevelUpAnalytics.screen(state.selectedTab.rawValue, class: "MainShellView")
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.tabViewed, [
                "tab": state.selectedTab.rawValue
            ])
            if shouldShowFirstGoalLucyMessage {
                shouldShowFirstGoalLucyMessage = false
                firstGoalGuidanceStep = max(firstGoalGuidanceStep, 1)
                lucyMessage = "\"Welcome to level up. Your vision is saved. Now create your first goal, and I will help you turn it into daily steps.\""
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                    openLucyMessage()
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .levelUpLucyMessageRequested)) { _ in
            openLucyMessage()
        }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .background:
                didEnterBackground = true
                state.saveCurrentAccountSnapshot()
            case .active:
                if didEnterBackground {
                    didEnterBackground = false
                    state.selectedTab = .home
                }
            case .inactive:
                state.saveCurrentAccountSnapshot()
            @unknown default:
                break
            }
        }
    }

    @ViewBuilder private var firstGoalGuidanceOverlay: some View {
        if firstGoalGuidanceStep == 1 && state.selectedTab != .goals {
            VStack {
                Spacer()

                Button {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                        state.selectedTab = .goals
                        firstGoalGuidanceStep = 2
                    }
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "arrow.down")
                            .font(.system(size: 16, weight: .bold))
                        Text(L("Open Goals"))
                            .font(LevelUpFont.captionEmphasized())
                    }
                    .foregroundStyle(.black)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(.white, in: Capsule(style: .continuous))
                    .shadow(color: .white.opacity(0.42), radius: 18, y: 0)
                }
                .buttonStyle(.plain)
                .padding(.bottom, 104)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .allowsHitTesting(true)
            .zIndex(1)
        }
    }

    private var tabs: some View {
        TabView(selection: $state.selectedTab) {
            Tab(L(MainTab.home.rawValue), systemImage: iconName(for: .home), value: MainTab.home) {
                HomePlaceholderView()
                    .id(tabResetToken)
            }

            Tab(L(MainTab.goals.rawValue), systemImage: iconName(for: .goals), value: MainTab.goals) {
                GoalsPlaceholderView()
                    .id(tabResetToken)
            }

            Tab(L(MainTab.futureMe.rawValue), systemImage: iconName(for: .futureMe), value: MainTab.futureMe) {
                FutureMePlaceholderView()
                    .id(tabResetToken)
            }

            Tab(L(MainTab.motivate.rawValue), systemImage: iconName(for: .motivate), value: MainTab.motivate) {
                MotivatePlaceholderView()
                    .id(tabResetToken)
            }
        }
        .tint(LevelUpColor.ink)
        .toolbar(.visible, for: .tabBar)
        .toolbarBackground(.ultraThinMaterial, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .toolbarColorScheme(.dark, for: .tabBar)
        .background(LevelUpAppBackground().ignoresSafeArea(edges: .bottom))
        .padding(.bottom, 18)
        .onChange(of: state.selectedTab) { _, newTab in
            tabResetToken = UUID()
            LevelUpAnalytics.screen(newTab.rawValue, class: "MainShellView")
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.tabViewed, [
                "tab": newTab.rawValue
            ])
        }
    }

    private func openLucyMessage() {
        if lucyMessage.isEmpty {
            lucyMessage = "\"Identity precedes behaviour. Every small step is not just building habits, you are becoming someone who does these things.\""
        }
        hasUnreadLucyMessage = false
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.lucyMessageOpened, [
            "source": "floating_button"
        ])
        withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
            isShowingLucyMessage = true
        }
    }

    private func iconName(for tab: MainTab) -> String {
        switch tab {
        case .home: return "house"
        case .goals: return "scope"
        case .futureMe: return "sparkles"
        case .motivate: return "safari"
        case .lucy: return "person.crop.circle"
        }
    }
}

private struct LevelUpBottomTabBar: View {
    @Binding var selectedTab: MainTab

    private let tabs: [(tab: MainTab, icon: String, title: String)] = [
        (.home, "house", "Home"),
        (.goals, "scope", "Goals"),
        (.futureMe, "sparkles", "Future Me"),
        (.motivate, "safari", "Motivate")
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs, id: \.tab) { item in
                Button {
                    selectedTab = item.tab
                } label: {
                    VStack(spacing: 5) {
                        Image(systemName: item.icon)
                            .font(.system(size: 23, weight: .regular))
                        Text(L(item.title))
                            .font(LevelUpFont.captionEmphasized())
                    }
                    .foregroundStyle(selectedTab == item.tab ? .white : LevelUpColor.ink)
                    .frame(maxWidth: .infinity)
                    .frame(height: 62)
                    .background(
                        Group {
                            if selectedTab == item.tab {
                                Capsule(style: .continuous)
                                    .fill(.white.opacity(0.22))
                            }
                        }
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(6)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial, in: Capsule(style: .continuous))
        .background(.white.opacity(0.18), in: Capsule(style: .continuous))
        .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.72), lineWidth: 1))
        .shadow(color: .black.opacity(0.14), radius: 22, x: 0, y: 10)
    }
}

private struct LucyFloatingButton: View {
    @AppStorage("level_up_lucy_message_unread") private var hasUnreadMessage = true
    var size: CGFloat = 54
    let action: () -> Void

    var body: some View {
        Button {
            hasUnreadMessage = false
            action()
        } label: {
            ZStack(alignment: .topTrailing) {
                BundledImage(name: "lucy_portrait", contentMode: .fill)
                    .frame(width: size, height: size)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(.white.opacity(0.70), lineWidth: 1))
                    .shadow(color: .black.opacity(0.16), radius: 16, y: 8)

                if hasUnreadMessage {
                    Circle()
                        .fill(LevelUpColor.clay)
                        .frame(width: size * 0.26, height: size * 0.26)
                        .overlay(Circle().stroke(.white.opacity(0.9), lineWidth: 2))
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(L("Message from Lucy"))
    }
}

private struct LevelUpAccountLoadingView: View {
    var isRestoringAccount = false

    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .tint(LevelUpColor.ink)
                .scaleEffect(1.05)

            Text(isRestoringAccount ? "Restoring your account" : "Loading level up.")
                .font(LevelUpFont.body1Emphasized())
                .foregroundStyle(LevelUpColor.ink)

            Text(isRestoringAccount ? "Checking your saved data." : "Preparing your experience.")
                .font(LevelUpFont.caption())
                .foregroundStyle(LevelUpColor.muted)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct LevelUpSignedOutFarewellView: View {
    var iconName = "heart"
    var title = "We are sorry to see you go"
    var message = "Your account has been signed out. Sign in again whenever you want to continue with level up."
    let onContinue: () -> Void

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            VStack(spacing: 18) {
                Spacer()

                VStack(spacing: 12) {
                    Image(systemName: iconName)
                        .font(.system(size: 36, weight: .semibold))
                        .foregroundStyle(LevelUpColor.ink)

                    Text(title)
                        .font(LevelUpFont.heading4Emphasized())
                        .multilineTextAlignment(.center)
                        .foregroundStyle(LevelUpColor.ink)

                    Text(message)
                        .font(LevelUpFont.body1())
                        .multilineTextAlignment(.center)
                        .foregroundStyle(LevelUpColor.muted)
                        .padding(.horizontal, 16)
                }

                Spacer()

                Button(action: onContinue) {
                    Text(L("Continue"))
                        .font(LevelUpFont.bodyStrong())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(LevelUpColor.ink, in: Capsule(style: .continuous))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 28)
                .padding(.bottom, 36)
            }
        }
    }
}

private struct LucyCommunityFeedbackScreen: View {
    let appOpenCount: Int
    let onRate: (Int) -> Void
    let onSubmitFeedback: (Int, String) async -> Bool
    let onClose: (String) -> Void

    @Environment(\.requestReview) private var requestReview
    @State private var selectedRating = 0
    @State private var feedbackText = ""
    @State private var isSubmittingFeedback = false
    @State private var didSubmitFeedback = false
    @State private var submitError = ""
    @State private var didRequestNativeReview = false

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Spacer()

                    Button {
                        onClose("close_button")
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(LevelUpColor.ink)
                            .frame(width: 44, height: 44)
                            .background(.white.opacity(0.36), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(L("Close feedback request"))
                }
                .padding(.horizontal, 22)
                .padding(.top, 18)

                Spacer(minLength: 24)

                VStack(spacing: 22) {
                    BundledImage(name: "lucy_portrait", contentMode: .fill)
                        .frame(width: 94, height: 94)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(.white.opacity(0.72), lineWidth: 1.2))
                        .shadow(color: .black.opacity(0.18), radius: 20, y: 10)

                    VStack(spacing: 12) {
                        Text(L("Lucy is improving your experience"))
                            .font(LevelUpFont.heading3Emphasized())
                            .foregroundStyle(LevelUpColor.ink)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .minimumScaleFactor(0.82)

                        Text(L("Thank you for being part of the level up. community. Your feedback helps Lucy make the app feel more personal, useful, and motivating."))
                            .font(LevelUpFont.body1())
                            .foregroundStyle(LevelUpColor.muted)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                    }

                    VStack(spacing: 14) {
                        HStack(spacing: 9) {
                            ForEach(1...5, id: \.self) { rating in
                                Button {
                                    selectRating(rating)
                                } label: {
                                    Image(systemName: rating <= selectedRating ? "star.fill" : "star")
                                        .font(.system(size: 34, weight: .semibold))
                                        .foregroundStyle(rating <= selectedRating ? LevelUpColor.gold : LevelUpColor.ink.opacity(0.36))
                                        .frame(width: 46, height: 46)
                                        .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("\(rating) star rating")
                            }
                        }

                        Text(helperText)
                            .font(LevelUpFont.caption())
                            .foregroundStyle(LevelUpColor.muted)
                            .multilineTextAlignment(.center)
                            .frame(minHeight: 36)
                    }
                    .padding(.top, 2)

                    if shouldShowFeedbackForm {
                        feedbackForm
                    }

                    actionButton
                }
                .padding(24)
                .frame(maxWidth: 410)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                .background(.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(.white.opacity(0.28), lineWidth: 0.8)
                )
                .shadow(color: .black.opacity(0.16), radius: 28, y: 16)
                .padding(.horizontal, 22)

                Spacer(minLength: 30)

                Text(L("Shown on signed-in app open %d", max(appOpenCount, 3)))
                    .font(LevelUpFont.caption())
                    .foregroundStyle(LevelUpColor.ink.opacity(0.45))
                    .padding(.bottom, 22)
            }
        }
        .onAppear {
            LevelUpAnalytics.screen("community_feedback", class: "LucyCommunityFeedbackScreen", parameters: [
                "signed_in_app_open_count": appOpenCount
            ])
        }
    }

    private var shouldShowFeedbackForm: Bool {
        selectedRating > 0 && selectedRating <= 3 && didSubmitFeedback == false
    }

    private var helperText: String {
        if didSubmitFeedback {
            return L("Thank you. Your feedback was sent to Lucy.")
        }
        if didRequestNativeReview {
            return L("Thank you. Apple may show the App Store review dialog now.")
        }
        if shouldShowFeedbackForm {
            return L("What could Lucy improve for you?")
        }
        return selectedRating == 0 ? L("Tap a star to rate level up.") : L("Thank you.")
    }

    private var feedbackForm: some View {
        VStack(alignment: .leading, spacing: 10) {
            TextEditor(text: $feedbackText)
                .font(LevelUpFont.body1())
                .foregroundStyle(LevelUpColor.ink)
                .scrollContentBackground(.hidden)
                .padding(12)
                .frame(minHeight: 126)
                .background(.white.opacity(0.34), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(.white.opacity(0.32), lineWidth: 0.8)
                )
                .overlay(alignment: .topLeading) {
                    if feedbackText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text(L("Tell Lucy what felt confusing, missing, or not useful."))
                            .font(LevelUpFont.body1())
                            .foregroundStyle(LevelUpColor.muted.opacity(0.68))
                            .padding(.horizontal, 18)
                            .padding(.vertical, 20)
                            .allowsHitTesting(false)
                    }
                }

            if submitError.isEmpty == false {
                Text(submitError)
                    .font(LevelUpFont.caption())
                    .foregroundStyle(LevelUpColor.destructive)
            }
        }
        .transition(.opacity.combined(with: .move(edge: .bottom)))
    }

    private var actionButton: some View {
        Button(action: primaryAction) {
            HStack(spacing: 10) {
                if isSubmittingFeedback {
                    ProgressView()
                        .tint(.white)
                }
                Text(primaryButtonTitle)
                    .font(LevelUpFont.bodyStrong())
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(primaryButtonEnabled ? LevelUpColor.ink : LevelUpColor.ink.opacity(0.42), in: Capsule(style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(primaryButtonEnabled == false)
        .padding(.top, 2)
    }

    private var primaryButtonTitle: String {
        if isSubmittingFeedback { return L("Sending...") }
        if shouldShowFeedbackForm { return L("Send feedback") }
        if selectedRating == 0 { return L("Maybe later") }
        return L("Continue")
    }

    private var primaryButtonEnabled: Bool {
        if isSubmittingFeedback { return false }
        if shouldShowFeedbackForm {
            return feedbackText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
        }
        return true
    }

    private func selectRating(_ rating: Int) {
        selectedRating = rating
        submitError = ""
        didSubmitFeedback = false
        didRequestNativeReview = false
        LevelUpHaptics.tapIfEnabled()
        onRate(rating)
        guard rating >= 4 else { return }
        didRequestNativeReview = true
        requestReview()
    }

    private func primaryAction() {
        if shouldShowFeedbackForm {
            submitFeedback()
            return
        }
        onClose(selectedRating == 0 ? "maybe_later" : "continue_button")
    }

    private func submitFeedback() {
        guard primaryButtonEnabled else { return }
        isSubmittingFeedback = true
        submitError = ""
        Task {
            let success = await onSubmitFeedback(selectedRating, feedbackText)
            await MainActor.run {
                isSubmittingFeedback = false
                if success {
                    didSubmitFeedback = true
                } else {
                    submitError = L("Could not send feedback. Please try again.")
                }
            }
        }
    }
}

private struct LevelUpAccountRestoreBlockedView: View {
    let onRetry: () -> Void
    let onSignOut: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Spacer()

            VStack(spacing: 12) {
                Image(systemName: "icloud.and.arrow.down")
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(LevelUpColor.ink)

                Text(L("We couldn't restore your data"))
                    .font(LevelUpFont.heading4Emphasized())
                    .multilineTextAlignment(.center)
                    .foregroundStyle(LevelUpColor.ink)

                Text(L("Your account is connected, but level up. could not load the saved app data yet. Try again before continuing so your goals, tasks, habits and letters stay safe."))
                    .font(LevelUpFont.body1())
                    .lineSpacing(4)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(LevelUpColor.muted)
                    .padding(.horizontal, 10)
            }

            VStack(spacing: 10) {
                Button(action: onRetry) {
                    Text(L("Try again"))
                        .font(LevelUpFont.bodyStrong())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(.black, in: Capsule(style: .continuous))
                }
                .buttonStyle(.plain)

                Button(action: onSignOut) {
                    Text(L("Use another account"))
                        .font(LevelUpFont.bodyStrong())
                        .foregroundStyle(LevelUpColor.ink)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(.white.opacity(0.36), in: Capsule(style: .continuous))
                }
                .buttonStyle(.plain)
            }
            .padding(.top, 12)

            Spacer()
        }
        .padding(.horizontal, 28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct LucyCoachMessage: View {
    var message = "\"Identity precedes behaviour. Every small step is not just building habits, you are becoming someone who does these things.\""

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(L("Lucy, your coach"))
                .font(LevelUpFont.heading5Emphasized())
                .foregroundStyle(LevelUpColor.ink)

            Text(message)
                .font(LevelUpFont.body1())
                .lineSpacing(5)
                .foregroundStyle(LevelUpColor.ink)
                .fixedSize(horizontal: false, vertical: true)

            Text(L("Just now"))
                .font(LevelUpFont.captionEmphasized())
                .foregroundStyle(LevelUpColor.muted)
                .padding(.top, 6)
            }
        .padding(20)
        .frame(width: min(UIScreen.main.bounds.width - 32, 372), alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .background(.white.opacity(0.56), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(.white.opacity(0.76), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.10), radius: 22, y: 12)
    }
}

private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

private struct DashedVerticalLine: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        return path
    }
}

struct OnboardingPlaceholderView: View {
    @EnvironmentObject private var state: LevelUpAppState
    private let totalPages = 6
    private let lifeAreas = ["Health", "Finance", "Relationships", "Personal", "Career"]

    @AppStorage("level_up_onboarding_page") private var page = 0
    @State private var name = ""
    @State private var areaVisions = [
        "Health": "Run a half marathon",
        "Finance": "Build financial freedom",
        "Relationships": "Build deeper relationships",
        "Personal": "Become disciplined and calm",
        "Career": "Build my own mobile app"
    ]
    @State private var validationMessage = ""
    @State private var accountMessage = ""
    @State private var isSubmitting = false
    @FocusState private var focusedField: String?

    private var onboardingIntroVideoURL: URL? {
        return bundledVideoURL(named: "onboarding_video")
            ?? bundledVideoURL(named: "onboarding-video")
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()
                .ignoresSafeArea()

            VStack(spacing: 0) {
                onboardingProgress

                TabView(selection: $page) {
                    welcomeStep.tag(0)
                    nameStep.tag(1)
                    accountStep.tag(2)
                    lifeAreaStep.tag(3)
                    visionGoalTaskStep.tag(4)
                    readyStep.tag(5)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeOut(duration: 0.25), value: page)

                Button(action: next) {
                    HStack(spacing: 8) {
                        Image(systemName: page >= totalPages - 1 ? "checkmark.circle" : "arrow.right.circle")
                        Text(isSubmitting ? "Preparing..." : page >= totalPages - 1 ? "Create first goals" : "Continue")
                    }
                    .font(LevelUpFont.body1Emphasized())
                    .foregroundStyle(LevelUpColor.glassText)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(LevelUpColor.clay, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .disabled(isSubmitting)
                .buttonStyle(.plain)
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .padding(.top, 8)
        }
        .simultaneousGesture(TapGesture().onEnded { dismissKeyboard() })
    }

    private var onboardingProgress: some View {
        HStack(spacing: 12) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule().fill(.white.opacity(0.48))
                    Capsule()
                        .fill(.white.opacity(0.92))
                        .frame(width: geometry.size.width * CGFloat(page + 1) / CGFloat(totalPages))
                }
            }
            .frame(height: 7)

            Text("\(page + 1)/\(totalPages)")
                .font(LevelUpFont.caption())
                .foregroundStyle(LevelUpColor.muted)

            Button(action: skipOnboarding) {
                Text(L("Skip"))
                    .font(LevelUpFont.captionEmphasized())
                    .foregroundStyle(LevelUpColor.ink)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(.white.opacity(0.28), in: Capsule(style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 24)
        .padding(.top, 18)
        .padding(.bottom, 8)
    }

    private var welcomeStep: some View {
        OnboardingStepShell(
            eyebrow: "LEVEL UP",
            title: "Become the person you want to be.",
            subtitle: "Tiny actions. Visible progress. A future self you can actually move toward."
        ) {
            VStack(spacing: 18) {
                BundledImage(name: "onboarding_1", contentMode: .fit)
                    .frame(maxWidth: .infinity)
                    .frame(maxHeight: 290)
                    .saturation(0)
                    .contrast(1.06)

                ZStack(alignment: .bottomTrailing) {
                    GlassPanel {
                        Text(L("Hi, I'm Lucy. I'll help you turn your vision into daily action."))
                            .font(LevelUpFont.bodyStrong())
                            .foregroundStyle(LevelUpColor.glassText)
                            .padding(.trailing, 46)
                    }

                    BundledImage(name: "lucy_portrait", contentMode: .fill)
                        .frame(width: 58, height: 58)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(.white.opacity(0.84), lineWidth: 2))
                        .offset(x: -14, y: 24)
                }
                .padding(.bottom, 8)
            }
        }
    }

    private var nameStep: some View {
        OnboardingStepShell(
            eyebrow: "PERSONALIZE",
            title: "What should we call you?",
            subtitle: "Lucy will personalize your journey and make the app feel like it was built for you."
        ) {
            GlassPanel {
                VStack(alignment: .leading, spacing: 10) {
                    onboardingTextField("Your name", text: $name, placeholder: "Emma", fieldId: "name")
                    if validationMessage.isEmpty == false {
                        Text(validationMessage)
                            .font(LevelUpFont.captionEmphasized())
                            .foregroundStyle(LevelUpColor.destructive)
                    }
                }
            }
        }
    }

    private var accountStep: some View {
        OnboardingStepShell(
            eyebrow: "ACCOUNT",
            title: "Save your progress when you are ready.",
            subtitle: "Sign in with Google or Apple so your goals stay connected to your account."
        ) {
            VStack(spacing: 12) {
                LevelUpFrostedGlassCard(
                    cornerRadius: 26,
                    contentPadding: 18,
                    glassOverlayOpacity: 0.10
                ) {
                    HStack(spacing: 14) {
                        Image(systemName: state.authSession?.isSignedIn == true ? "checkmark.seal.fill" : "person.crop.circle")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundStyle(LevelUpColor.glassText)
                            .frame(width: 48, height: 48)
                            .background(.white.opacity(0.18), in: Circle())

                        VStack(alignment: .leading, spacing: 3) {
                            Text(state.authSession?.isSignedIn == true ? "Signed in" : "Account required")
                                .font(LevelUpFont.body1Emphasized())
                                .foregroundStyle(LevelUpColor.ink)
                            Text((state.authSession?.displayName.isEmpty == false) ? levelUpFirstName(state.authSession?.displayName ?? "", fallback: state.authSession?.displayName ?? "") : "Choose Google or Apple to continue.")
                                .font(LevelUpFont.caption())
                                .foregroundStyle(LevelUpColor.muted)
                        }
                    }
                }

                if state.authSession?.isSignedIn != true {
                    Button(action: signInWithGoogle) {
                        onboardingActionLabel(icon: "person.crop.circle.badge.checkmark", text: "Continue with Google", strong: true)
                    }
                    .buttonStyle(.plain)
                }

                if state.authSession?.isSignedIn != true {
                    Button(action: signInWithApple) {
                        onboardingActionLabel(icon: "apple.logo", text: "Continue with Apple", strong: true)
                    }
                    .buttonStyle(.plain)
                }

                Button(action: next) {
                    onboardingActionLabel(icon: "arrow.right.circle", text: "Continue", strong: false)
                }
                .buttonStyle(.plain)

                if accountMessage.isEmpty == false {
                    Text(accountMessage)
                        .font(LevelUpFont.captionEmphasized())
                        .foregroundStyle(LevelUpColor.muted)
                }
            }
        }
    }

    private var lifeAreaStep: some View {
        OnboardingStepShell(
            eyebrow: "FUTURE IDENTITY",
            title: "Who do you want to become?",
            subtitle: "Write a simple vision for each life area. You can edit these later in Future Me."
        ) {
            GlassPanel {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(lifeAreas, id: \.self) { area in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(area)
                                .font(.system(size: 16, weight: .heavy, design: .default))
                                .foregroundStyle(LevelUpColor.ink)

                            TextField(
                                    defaultVision(for: area),
                                    text: binding(for: area),
                                    axis: .vertical
                                )
                                .lineLimit(2...2)
                                .textInputAutocapitalization(.sentences)
                                .focused($focusedField, equals: area)
                                .onTapGesture {
                                    if areaVisions[area] == defaultVision(for: area) {
                                        areaVisions[area] = ""
                                    }
                                }
                                .padding(.horizontal, 13)
                                .padding(.vertical, 12)
                                .background(.white.opacity(0.48), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        }
                        .offset(y: -80)
                    }

                    if validationMessage.isEmpty == false {
                        Text(validationMessage)
                            .font(LevelUpFont.captionEmphasized())
                            .foregroundStyle(LevelUpColor.destructive)
                    }
                }
            }
        }
    }

    private var visionGoalTaskStep: some View {
        OnboardingStepShell(
            eyebrow: "HOW LEVEL UP WORKS",
            title: "Your future becomes real through steps.",
            subtitle: "Before we build your journey, here is the simple relationship between vision, goals and daily tasks."
        ) {
            GlassPanel {
                BundledImage(name: "vision_goals_tasks_nested", contentMode: .fit)
                    .saturation(0)
                    .contrast(1.06)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            }
        }
    }

    private var readyStep: some View {
        OnboardingStepShell(
            eyebrow: "READY",
            title: "Welcome, \(cleanName.isEmpty ? "there" : cleanName).",
            subtitle: "Your journey begins with one visible step today."
        ) {
            GlassPanel {
                VStack(spacing: 10) {
                    checklistItem("Vision created", done: true)
                    checklistItem("Goals created", done: false)
                    checklistItem("First task ready", done: false)
                }
            }
        }
    }

    private var cleanName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func next() {
        dismissKeyboard()
        validationMessage = ""

        if page == 1 && cleanName.isEmpty {
            validationMessage = "Add your name first."
            return
        }

        if page == 2 && state.authSession?.isSignedIn != true {
            validationMessage = "Choose Google or Apple to continue."
            return
        }

        if page == 3 && cleanedAreaVisions.values.allSatisfy(\.isEmpty) {
            validationMessage = "Add at least one life area vision."
            return
        }

        if page >= totalPages - 1 {
            completeOnboarding()
            return
        }

        page += 1
    }

    private func skipOnboarding() {
        dismissKeyboard()
        completeOnboarding()
    }

    private func completeOnboarding() {
        guard isSubmitting == false else { return }
        guard state.authSession?.isSignedIn == true else {
            validationMessage = "Choose Google or Apple to continue."
            return
        }
        isSubmitting = true

        Task {
            var updated = state.user
            updated.name = cleanName.isEmpty ? "Emma" : cleanName
            updated.areaVisions = cleanedAreaVisions
            updated.vision = ""
            updated.onboardingCompleted = true
            await state.saveUserAndFlush(updated)

            await state.addGoal(firstGoal(), generateTasks: false)
            state.selectedTab = .goals
            isSubmitting = false
        }
    }

    private var cleanedAreaVisions: [String: String] {
        Dictionary(uniqueKeysWithValues: lifeAreas.map { area in
            (area, (areaVisions[area] ?? "").trimmingCharacters(in: .whitespacesAndNewlines))
        })
    }

    private func firstGoal() -> Goal {
        let deadline = Calendar.current.date(byAdding: .day, value: 30, to: Date()) ?? Date()
        let healthVision = cleanedAreaVisions["Health"]?.isEmpty == false
            ? cleanedAreaVisions["Health"]!
            : defaultVision(for: "Health")

        return Goal(
            id: "goal_\(Int(Date().timeIntervalSince1970 * 1000))",
            category: "Health",
            title: "Run 5 km without stopping",
            detail: "Build the first running milestone",
            progress: 0.05,
            vision: healthVision,
            timeline: deadline.formatted(date: .abbreviated, time: .omitted),
            completed: false,
            milestones: [
                Milestone(
                    id: "milestone_first_run",
                    title: "Run 1 km",
                    subtitle: "Build an easy running rhythm",
                    completed: false,
                    dueDate: deadline,
                    repeatsDaily: false,
                    repeatWeekdays: [2, 4, 6]
                )
            ],
            startedAt: Date(),
            completedAt: nil,
            paused: false
        )
    }

    private func signInWithGoogle() {
        Task {
            do {
                try await state.signInWithGoogle()
                accountMessage = "Google account connected."
                next()
            } catch {
                accountMessage = "Google sign in is not available right now. Please try again."
            }
        }
    }

    private func signInWithApple() {
        Task {
            do {
                try await state.signInWithApple()
                accountMessage = "Apple account connected."
                next()
            } catch {
                accountMessage = "Apple sign in is not available right now. Please try again."
            }
        }
    }

    private func defaultVision(for area: String) -> String {
        switch area {
        case "Finance": return "Build financial freedom"
        case "Relationships": return "Build deeper relationships"
        case "Personal": return "Become disciplined and calm"
        case "Career": return "Build my own mobile app"
        default: return "Run a half marathon"
        }
    }

    private func binding(for area: String) -> Binding<String> {
        Binding(
            get: { areaVisions[area] ?? "" },
            set: { areaVisions[area] = $0 }
        )
    }

    private func dismissKeyboard() {
        focusedField = nil
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private func onboardingTextField(_ label: String, text: Binding<String>, placeholder: String, fieldId: String) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(label)
                .font(LevelUpFont.eyebrow())
                .tracking(1.2)
                .foregroundStyle(LevelUpColor.muted)
            TextField(placeholder, text: text)
                .font(LevelUpFont.body1())
                .textInputAutocapitalization(.words)
                .focused($focusedField, equals: fieldId)
                .padding(14)
                .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    private func onboardingActionLabel(icon: String, text: String, strong: Bool) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
            Text(text)
        }
        .font(LevelUpFont.body1Emphasized())
        .foregroundStyle(strong ? .white : LevelUpColor.ink)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 15)
        .background(strong ? LevelUpColor.clay : .white.opacity(0.34), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func checklistItem(_ text: String, done: Bool) -> some View {
        HStack(spacing: 10) {
            Image(systemName: done ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(done ? LevelUpColor.sage : LevelUpColor.muted)
            Text(text)
                .font(LevelUpFont.bodyStrong())
                .foregroundStyle(LevelUpColor.ink)
            Spacer()
        }
    }
}

private struct OnboardingStepShell<Content: View>: View {
    let eyebrow: String
    let title: String
    let subtitle: String?
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(eyebrow)
                    .font(LevelUpFont.eyebrow())
                    .tracking(2)
                    .foregroundStyle(LevelUpColor.muted)
                    .padding(.top, 22)

                Text(title)
                    .font(LevelUpFont.heading2())
                    .tracking(-1.2)
                    .foregroundStyle(LevelUpColor.ink)
                    .padding(.top, 14)

                if let subtitle {
                    Text(subtitle)
                        .font(LevelUpFont.body())
                        .foregroundStyle(LevelUpColor.muted)
                        .padding(.top, 12)
                }

                content
                    .padding(.top, 28)
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
    }
}

private extension Array {
    func chunked(into size: Int) -> [[Element]] {
        guard size > 0 else { return [] }
        return stride(from: 0, to: count, by: size).map { index in
            Array(self[index..<Swift.min(index + size, count)])
        }
    }
}

// MARK: - Onboarding

private enum OnboardingFocusAreaCell: Hashable {
    case area(String)
    case customEntry
}

// A non-scrolling two-line UIKit text view used by the onboarding vision field.
// SwiftUI's vertical TextField is backed by a scrolling text control and can
// shift its content even when only two visual lines are present. This view
// keeps the text pinned to the top and never scrolls internally.
private struct OnboardingTwoLineTextView: UIViewRepresentable {
    @Binding var text: String
    @Binding var isFocused: Bool

    let fontSize: CGFloat
    let lineSpacing: CGFloat

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.delegate = context.coordinator
        textView.backgroundColor = .clear
        textView.isScrollEnabled = false
        textView.showsVerticalScrollIndicator = false
        textView.showsHorizontalScrollIndicator = false
        textView.contentInset = .zero
        textView.textContainerInset = .zero
        textView.textContainer.lineFragmentPadding = 0
        textView.textContainer.maximumNumberOfLines = 2
        textView.textContainer.lineBreakMode = .byWordWrapping
        textView.textAlignment = .left
        textView.keyboardDismissMode = .none
        textView.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        applyTextStyle(to: textView)
        textView.text = text

        return textView
    }

    func updateUIView(_ textView: UITextView, context: Context) {
        context.coordinator.parent = self

        // While the user is typing, UITextView owns its text and first-responder
        // state. Re-applying attributed text or resigning here on every SwiftUI
        // render can make iOS tear down the keyboard after each character.
        if textView.isFirstResponder == false, textView.text != text {
            textView.text = text
            applyTextStyle(to: textView)
        }

        textView.tintColor = text.isEmpty ? .clear : .systemBlue

        // Focus is one-way here: SwiftUI may request focus, but losing a transient
        // FocusState value must not force the UIKit control to resign. Explicit
        // dismissKeyboard()/Return still resign the responder normally.
        if isFocused, textView.isFirstResponder == false {
            DispatchQueue.main.async {
                guard textView.window != nil else { return }
                textView.becomeFirstResponder()
            }
        }
    }

    private func applyTextStyle(to textView: UITextView) {
        let font = UIFont.systemFont(ofSize: fontSize, weight: .medium)
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = lineSpacing
        paragraph.lineBreakMode = .byWordWrapping

        textView.font = font
        textView.textColor = UIColor.label
        textView.typingAttributes = [
            .font: font,
            .foregroundColor: UIColor.label,
            .paragraphStyle: paragraph
        ]

        if textView.text.isEmpty == false {
            let selection = textView.selectedRange
            textView.textStorage.setAttributes(
                [
                    .font: font,
                    .foregroundColor: UIColor.label,
                    .paragraphStyle: paragraph
                ],
                range: NSRange(location: 0, length: textView.textStorage.length)
            )
            textView.selectedRange = selection
        }
    }

    final class Coordinator: NSObject, UITextViewDelegate {
        var parent: OnboardingTwoLineTextView

        init(parent: OnboardingTwoLineTextView) {
            self.parent = parent
        }

        func textViewDidBeginEditing(_ textView: UITextView) {
            if parent.isFocused == false {
                parent.isFocused = true
            }
        }

        func textViewDidEndEditing(_ textView: UITextView) {
            if parent.isFocused {
                parent.isFocused = false
            }
        }

        func textViewDidChange(_ textView: UITextView) {
            parent.text = textView.text
        }

        func textView(
            _ textView: UITextView,
            shouldChangeTextIn range: NSRange,
            replacementText replacement: String
        ) -> Bool {
            // Keep the vision answer to at most two *visual* lines. This is
            // width-aware, so long text that wraps onto a third line is rejected
            // even when the user never presses Return.
            guard let swiftRange = Range(range, in: textView.text) else { return false }
            let candidate = textView.text.replacingCharacters(in: swiftRange, with: replacement)

            if replacement == "\n" {
                return false
            }

            let font = UIFont.systemFont(ofSize: parent.fontSize, weight: .medium)
            let paragraph = NSMutableParagraphStyle()
            paragraph.lineSpacing = parent.lineSpacing
            paragraph.lineBreakMode = .byWordWrapping
            let attributes: [NSAttributedString.Key: Any] = [
                .font: font,
                .paragraphStyle: paragraph
            ]
            let attributed = NSAttributedString(string: candidate, attributes: attributes)
            let layoutManager = NSLayoutManager()
            let textContainer = NSTextContainer(size: CGSize(width: textView.textContainer.size.width, height: .greatestFiniteMagnitude))
            textContainer.lineFragmentPadding = 0
            layoutManager.addTextContainer(textContainer)
            let storage = NSTextStorage(attributedString: attributed)
            storage.addLayoutManager(layoutManager)
            layoutManager.ensureLayout(for: textContainer)

            var lineCount = 0
            var glyphIndex = 0
            while glyphIndex < layoutManager.numberOfGlyphs {
                var lineRange = NSRange()
                layoutManager.lineFragmentRect(forGlyphAt: glyphIndex, effectiveRange: &lineRange)
                lineCount += 1
                if lineCount > 2 { return false }
                glyphIndex = NSMaxRange(lineRange)
            }
            return true
        }
    }
}

private struct LevelUpOnboardingView: View {
    @EnvironmentObject private var state: LevelUpAppState

    // ONBOARDING MAP
    // - Change `totalPages` whenever you add/remove an onboarding screen.
    // - Change screen order in `currentOnboardingStep` below.
    // - Change each screen's copy/images inside its `...Step` view.
    // - Change shared layout, spacing, button style, and progress dots in
    //   `onboardingCard`, `cardHeader`, and `onboardingBottomButton`.
    private let totalPages = 5

    // Default life areas offered during onboarding. Add/remove/reorder these
    // when you want to change the default selectable areas.
    private let coreLifeAreas = ["Health", "Finance", "Personal", "Career", "Relationships"]

    @AppStorage("level_up_onboarding_intro_video_seen") private var hasSeenIntroVideo = false
    @State private var showIntroVideo: Bool
    @State private var page: Int
    @State private var name = ""
    @State private var selectedAreas: Set<String> = ["Health", "Finance", "Personal", "Career", "Relationships"]
    @State private var customAreas: [String] = []
    @State private var newAreaName = ""
    @State private var selectedCustomAreaIcon = "sparkles"
    @State private var isChoosingCustomAreaIcon = false
    @State private var iconPickerArea: String?
    @State private var editingCustomArea: String?
    @State private var editingCustomAreaName = ""
    @State private var customAreaIcons: [String: String] = [:]
    @State private var areaVisions: [String: String] = [:]
    @State private var becomingVision = ""
    @State private var validationMessage = ""
    @State private var accountMessage = ""
    @State private var didChooseAccount = false
    @State private var isSubmitting = false
    @State private var isRequestingNotifications = false
    @State private var onboardingCaretVisible = true
    @FocusState private var focusedField: String?

    init() {
        let debugPage = Self.debugInitialOnboardingPage
        _showIntroVideo = State(initialValue: debugPage == nil)
        _page = State(initialValue: debugPage ?? 0)
    }

    private var onboardingIntroVideoURL: URL? {
        return bundledVideoURL(named: "onboarding_video")
            ?? bundledVideoURL(named: "onboarding-video")
    }

    private var shouldShowIntroVideo: Bool {
        showIntroVideo && hasSeenIntroVideo == false && onboardingIntroVideoURL != nil
    }

    private static var debugInitialOnboardingPage: Int? {
        #if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        if let pageArgument = arguments.first(where: { $0.hasPrefix("--levelup-onboarding-page=") }),
           let rawPage = pageArgument.split(separator: "=", maxSplits: 1).last,
           let page = Int(rawPage) {
            return min(max(page, 0), 4)
        }
        if let index = arguments.firstIndex(of: "--levelup-onboarding-page"),
           arguments.indices.contains(index + 1),
           let page = Int(arguments[index + 1]) {
            return min(max(page, 0), 4)
        }
        #endif
        return nil
    }

    private static var debugInitialFocusedField: String? {
        #if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        if let focusArgument = arguments.first(where: { $0.hasPrefix("--levelup-onboarding-focus=") }),
           let focusedField = focusArgument.split(separator: "=", maxSplits: 1).last {
            return String(focusedField)
        }
        if let index = arguments.firstIndex(of: "--levelup-onboarding-focus"),
           arguments.indices.contains(index + 1) {
            return arguments[index + 1]
        }
        #endif
        return nil
    }

    var body: some View {
        ZStack {
            if shouldShowIntroVideo {
                Color.black.ignoresSafeArea()
            } else {
                LevelUpAppBackground()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .ignoresSafeArea()
            }

            if showIntroVideo,
               hasSeenIntroVideo == false,
               let videoURL = onboardingIntroVideoURL {
                LevelUpStartupVideoView(
    url: videoURL,
    hapticDelay: 6.1,
    showsSkipHint: false,
    typingHapticDelays: [
        0.13, 0.30, 0.40, 0.53, 0.67,
        0.93, 1.03, 1.17, 1.30,
        1.57, 1.70, 1.83, 1.93, 2.07, 2.20, 2.33,
        2.57, 2.70, 2.80,
        3.07, 3.17,
        3.40, 3.50, 3.63
    ]
) {
    hasSeenIntroVideo = true

    withAnimation(.easeOut(duration: 0.22)) {
        showIntroVideo = false
    }
}
                .transition(.opacity)
            } else {
                currentOnboardingStep
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .transition(.opacity)
                    .animation(.easeOut(duration: 0.18), value: page)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
        .ignoresSafeArea(.keyboard)
        .onAppear {
            startOnboardingCaretBlink()
            page = min(max(page, 0), totalPages - 1)
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.onboardingStarted, onboardingAnalyticsParameters(step: page))
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.onboardingStepViewed, onboardingAnalyticsParameters(step: page))
            LevelUpAnalytics.screen("onboarding_\(page)", class: "LevelUpOnboardingView")
            if state.authSession?.isSignedIn == true {
                didChooseAccount = true
            }
            #if DEBUG
            if let debugFocusedField = Self.debugInitialFocusedField {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                    focusedField = debugFocusedField
                }
            } else {
                focusBecomingVisionIfNeeded()
            }
            #else
            focusBecomingVisionIfNeeded()
            #endif
        }
        .onChange(of: page) { _, newValue in
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.onboardingStepViewed, onboardingAnalyticsParameters(step: newValue))
            LevelUpAnalytics.screen("onboarding_\(newValue)", class: "LevelUpOnboardingView")
            if newValue == 2 {
                focusBecomingVisionIfNeeded()
            }
        }
    }

    private var currentOnboardingStep: some View {
        ZStack {
            currentOnboardingPage
                .id(page)
                .transition(.opacity)
                .contentShape(Rectangle())
                .highPriorityGesture(onboardingSwipeGesture)

            onboardingFixedControls
        }
    }

    @ViewBuilder private var currentOnboardingPage: some View {
        switch page {
        case 0:
            accountStep
        case 1:
            aiPlanStep
        case 2:
            areaVisionStep
        case 3:
            focusAreasStep
        default:
            notificationsStep
        }
    }

    private var onboardingSwipeGesture: some Gesture {
        DragGesture(minimumDistance: 30, coordinateSpace: .local)
            .onChanged { value in
                guard page == 0, state.authSession?.isSignedIn != true else { return }
                guard abs(value.translation.width) > abs(value.translation.height) else { return }
                validationMessage = "Choose Google or Apple to continue."
            }
            .onEnded { value in
                guard focusedField == nil else { return }
                let horizontal = value.translation.width
                let vertical = value.translation.height
                guard abs(horizontal) > 64, abs(horizontal) > abs(vertical) * 1.2 else { return }

                if horizontal < 0 {
                    next()
                } else {
                    previous()
                }
            }
    }

    // SCREEN CONTENT
    // Each `...Step` below is one onboarding screen. Edit the title/subtitle in
    // `cardHeader`, replace images via `BundledImage(name:)`, and adjust only
    // local spacing here when a single screen needs different composition.
    private var aiPlanStep: some View {
        onboardingCard(activeIndex: 1) {
            LevelUpPlanIntroOnboardingScreen { EmptyView() }
        }
    }

    private var focusAreasStep: some View {
        onboardingCard(activeIndex: 3) {
            Spacer()
                .frame(height: 74)

            cardHeader(
                title: Text(L("Choose your\nlife areas.")),
                subtitle: L("Pick up to 5 areas you want to grow.")
            )

            ZStack(alignment: .topLeading) {
                let tileWidth = (contentWidth - 20) / 3

                VStack(spacing: 0) {
                    VStack(spacing: 10) {
                        ForEach(focusAreaGridRows, id: \.self) { row in
                            HStack(spacing: 10) {
                                ForEach(row, id: \.self) { cell in
                                    switch cell {
                                    case .area(let area):
                                        focusAreaTile(area, width: tileWidth)
                                    case .customEntry:
                                        customAreaTile(width: tileWidth)
                                    }
                                }

                                if row.count < 3 {
                                    ForEach(0..<(3 - row.count), id: \.self) { _ in
                                        Color.clear
                                            .frame(width: tileWidth, height: 92)
                                    }
                                }
                            }
                        }
                    }
                    .padding(.top, 18)

                    VStack(alignment: .leading, spacing: 10) {
                        validationText

                        Text(L("You can always adjust these later."))
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(LevelUpColor.ink.opacity(0.62))
                    }
                    .padding(.top, 16)
                }
                .frame(maxHeight: 430, alignment: .top)

                if isChoosingCustomAreaIcon || iconPickerArea != nil {
                    Color.black.opacity(0.001)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            closeCustomAreaIconPicker()
                        }
                        .zIndex(20)

                    customAreaIconPickerPanel
                        .padding(.top, 18)
                        .zIndex(30)
                        .transition(.scale(scale: 0.98, anchor: .topLeading).combined(with: .opacity))
                }
            }
            .frame(maxHeight: 430)
        }
    }

    private var areaVisionStep: some View {
        let contentWidth = UIScreen.main.bounds.width - 68
        let imageScale: CGFloat = 1.5
        let imageSizePercent: CGFloat = 1.20

        return onboardingCard(activeIndex: 2) {
            Spacer()
                .frame(height: 20)

            BundledImage(name: "identity_people_bricks_lower_rows", contentMode: .fit)
                .frame(width: contentWidth)
                .frame(height: 124)
                .scaleEffect(imageScale * imageSizePercent, anchor: .top)
                .offset(y: -86)
                .padding(.bottom, 36)

            Text(L("Shape your vision."))
                .font(LevelUpFont.titleLarge())
                .foregroundStyle(LevelUpColor.ink)
                .tracking(-1.04)
                .lineSpacing(1)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, alignment: .center)

            Spacer()
                .frame(height: 12)

            VStack(spacing: 12) {
                VStack(alignment: .center, spacing: 16) {
                    Text(L("Who do you want to become?"))
                        .font(LevelUpFont.heading5Emphasized())
                        .foregroundStyle(LevelUpColor.ink)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity, alignment: .center)

                    onboardingVisionTextField(
                        text: $becomingVision,
                        placeholder: "I want to become calm and confident person.",
                        fieldId: "becomingVision"
                    )
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 14)
                .background(.white.opacity(0.42), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .stroke(.white.opacity(0.70), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.05), radius: 18, y: 12)
            }
            .frame(width: contentWidth, alignment: .center)

        }
    }

    private var accountStep: some View {
        onboardingCard(activeIndex: 0) {
            LevelUpSignInOnboardingScreen(
                accountMessage: accountMessage,
                validationMessage: validationMessage,
                onGoogle: signInWithGoogle,
                onApple: signInWithApple
            )
        }
    }

    private var notificationsStep: some View {
        onboardingCard(activeIndex: 4) {
            Spacer()
                .frame(height: 79)

            cardHeader(
                title: Text(L("Meet ")) + Text("Lucy").italic(),
                subtitle: "Lucy helps stay on track and keeps\n you motivated by motivational\nmessages and videos."
            )

            Spacer(minLength: 44)

            ZStack(alignment: .center) {
                BundledImage(name: "onboarding_1", contentMode: .fill)
                    .frame(width: 292, height: 292)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(.white.opacity(0.72), lineWidth: 1))
                    .shadow(color: .black.opacity(0.14), radius: 26, y: 16)

             /*   Circle()
                    .stroke(.white.opacity(0.84), lineWidth: 2)
                    .frame(width: 68, height: 68)
                    .background(.black.opacity(0.10), in: Circle())
                    .overlay(
                        Image(systemName: "play.fill")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundStyle(.white)
                            .offset(x: 2)
                    )
*/
                HStack(spacing: 11) {
                    Image(systemName: "bell")
                        .font(.system(size: 22, weight: .regular))
                        .foregroundStyle(LevelUpColor.ink)
                        .frame(width: 46, height: 46)
                        .background(.white.opacity(0.76), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                    VStack(alignment: .leading, spacing: 5) {
                        Text("Lucy")
                            .font(.system(size: 19, weight: .heavy))
                            .foregroundStyle(LevelUpColor.ink)

                        Text(L("Time to level up."))
                            .font(.system(size: 15, weight: .regular))
                            .foregroundStyle(LevelUpColor.ink.opacity(0.78))
                            .lineLimit(1)
                            .minimumScaleFactor(0.82)
                    }

                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 14)
                .frame(width: 200, height: 70)
                .background(.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(.white.opacity(0.82), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.12), radius: 19, y: 11)
                .offset(x: 82, y: -6)
                .padding(.top,-190)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 360)

        }
    }

    private var primaryButtonTitle: String {
        if isSubmitting { return "Preparing..." }
        if isRequestingNotifications { return "Opening reminders..." }
        if page >= totalPages - 1 { return "Enable reminders" }
        if page == 1 { return "Start planning" }
        return "Continue"
    }

    private var allAreas: [String] {
        coreLifeAreas + customAreas
    }

    private var contentWidth: CGFloat {
        UIScreen.main.bounds.width - 68
    }

    private var focusAreaGridRows: [[OnboardingFocusAreaCell]] {
        (coreLifeAreas.map(OnboardingFocusAreaCell.area) + customAreas.map(OnboardingFocusAreaCell.area) + [.customEntry])
            .prefix(9)
            .map { $0 }
            .chunked(into: 3)
    }

    private var selectedOnboardingAreas: [String] {
        allAreas.filter { selectedAreas.contains($0) }
    }

    private var cleanName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var cleanedBecomingVision: String {
        becomingVision.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var connectedAccountTitle: String {
        switch state.authSession?.provider {
        case .apple:
            return "Apple connected"
        case .google:
            return "Google connected"
        default:
            return "Account connected"
        }
    }

    private func prefillNameFromAccountIfNeeded() {
        guard cleanName.isEmpty else { return }
        let storedName = state.user.name.trimmingCharacters(in: .whitespacesAndNewlines)
        let accountName = state.authSession?.displayName.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if storedName.isEmpty == false {
            name = storedName
        } else if accountName.isEmpty == false {
            name = accountName
        }
    }

    private var cleanedAreaVisions: [String: String] {
        Dictionary(uniqueKeysWithValues: selectedOnboardingAreas.map { area in
            (storedAreaName(for: area), (areaVisions[area] ?? "").trimmingCharacters(in: .whitespacesAndNewlines))
        })
    }

    @ViewBuilder private var validationText: some View {
        if validationMessage.isEmpty == false {
            Text(validationMessage)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(LevelUpColor.destructive)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func next() {
        dismissKeyboard()
        validationMessage = ""

        if page == 0 {
            if state.authSession?.isSignedIn != true {
                validationMessage = "Choose Google or Apple to continue."
                return
            }
        }

        if page >= totalPages - 1 {
            requestNotificationsAndContinue()
            return
        }

        LevelUpAnalytics.log(LevelUpAnalyticsEvent.onboardingStepCompleted, onboardingAnalyticsParameters(step: page))
        withAnimation(.easeOut(duration: 0.22)) {
            page = min(page + 1, totalPages - 1)
        }
    }

    private func skipCurrentPage() {
        dismissKeyboard()
        validationMessage = ""

        if page >= totalPages - 1 {
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.onboardingSkipped, onboardingAnalyticsParameters(step: page, skipped: true))
            completeOnboarding()
        } else {
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.onboardingSkipped, onboardingAnalyticsParameters(step: page, skipped: true))
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.onboardingStepCompleted, onboardingAnalyticsParameters(step: page, skipped: true))
            withAnimation(.easeOut(duration: 0.22)) {
                page += 1
            }
        }
    }

    private func completeOnboarding() {
        guard isSubmitting == false else { return }
        guard state.authSession?.isSignedIn == true else {
            validationMessage = "Choose Google or Apple to continue."
            return
        }
        isSubmitting = true

        Task {
            var updated = state.user
            updated.areaVisions = cleanedAreaVisions
            updated.areaIcons = Dictionary(uniqueKeysWithValues: selectedOnboardingAreas.map { area in
                let storedName = storedAreaName(for: area)
                return (storedName, defaultLifeAreaIcon(area, customIcons: customAreaIcons))
            })
            updated.vision = cleanedBecomingVision
            updated.onboardingCompleted = true
            await state.saveUserAndFlush(updated)
            await state.ensureDefaultTaskForNewAccount()

            UserDefaults.standard.set(true, forKey: "level_up_show_first_goal_lucy_message")
            await MainActor.run {
                UserDefaults.standard.set(0, forKey: "level_up_onboarding_page")
                state.selectedTab = .home
                isSubmitting = false
            }
        }
    }

    private func signInWithGoogle() {
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.authStarted, onboardingAnalyticsParameters(step: page, extra: [
            "provider": "google"
        ]))
        Task {
            do {
                try await state.signInWithGoogle()
                await MainActor.run {
                    didChooseAccount = true
                    accountMessage = "Google account connected."
                    next()
                }
            } catch {
                LevelUpAnalytics.log(LevelUpAnalyticsEvent.authFailed, onboardingAnalyticsParameters(step: page, extra: [
                    "provider": "google"
                ]))
                await MainActor.run {
                    accountMessage = "Google sign in is not available right now. Please try again."
                }
            }
        }
    }

    private func signInWithApple() {
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.authStarted, onboardingAnalyticsParameters(step: page, extra: [
            "provider": "apple"
        ]))
        Task {
            do {
                try await state.signInWithApple()
                await MainActor.run {
                    didChooseAccount = true
                    accountMessage = "Apple account connected."
                    next()
                }
            } catch {
                LevelUpAnalytics.log(LevelUpAnalyticsEvent.authFailed, onboardingAnalyticsParameters(step: page, extra: [
                    "provider": "apple"
                ]))
                await MainActor.run {
                    accountMessage = "Apple sign in is not available right now. Please try again."
                }
            }
        }
    }

    private func requestNotificationsAndContinue() {
        guard isRequestingNotifications == false else { return }
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.onboardingStepCompleted, onboardingAnalyticsParameters(step: page))
        isRequestingNotifications = true
        Task {
            _ = await LucyNotificationService.shared.requestPermission()
            var settings = state.reminderSettings
            settings.lucyMessagesEnabled = true
            settings.morningEnabled = true
            settings.eveningEnabled = true
            await state.saveReminderSettings(settings)
            await MainActor.run {
                isRequestingNotifications = false
                completeOnboarding()
            }
        }
    }

    private func defaultVision(for area: String) -> String {
        switch area {
        case "Finance": return "Build financial freedom"
        case "Relationships": return "Build deeper relationships"
        case "Fitness": return "Feel strong and energized"
        case "Mindset": return "Build confidence and calm"
        case "Adventure": return "Explore more of the world"
        case "Personal growth": return "Become disciplined and calm"
        case "Personal": return "Become disciplined and calm"
        case "Career": return "Build my own mobile app"
        case "Health": return "Run a half marathon"
        default: return "Define who I want to become"
        }
    }

    private func binding(for area: String) -> Binding<String> {
        Binding(
            get: { areaVisions[area] ?? "" },
            set: { areaVisions[area] = $0 }
        )
    }

    private func toggleArea(_ area: String) {
        if selectedAreas.contains(area) {
            selectedAreas.remove(area)
            if validationMessage.hasPrefix("Unselect one area to add ") {
                validationMessage = ""
            }
        } else {
            guard selectedAreas.count < 5 else {
                validationMessage = "Choose up to 5 areas."
                return
            }
            selectedAreas.insert(area)
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.lifeAreaSelected, onboardingAnalyticsParameters(step: page, extra: [
                "area": coreLifeAreas.contains(area) ? area : "custom",
                "is_custom_area": coreLifeAreas.contains(area) == false
            ]))
            if validationMessage.hasPrefix("Unselect one area to add ") {
                validationMessage = ""
            }
        }
    }

    private func addCustomArea() {
        commitCustomAreaIfNeeded(selectIfPossible: true)
    }

    private func commitCustomAreaIfNeeded(selectIfPossible: Bool) {
        let area = newAreaName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard area.isEmpty == false else { return }
        guard allAreas.contains(where: { $0.caseInsensitiveCompare(area) == .orderedSame }) == false else {
            newAreaName = ""
            selectedCustomAreaIcon = "sparkles"
            isChoosingCustomAreaIcon = false
            return
        }
        customAreas.append(area)
        customAreaIcons[area] = selectedCustomAreaIcon
        if selectIfPossible && selectedAreas.count < 5 {
            selectedAreas.insert(area)
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.lifeAreaSelected, onboardingAnalyticsParameters(step: page, extra: [
                "area": "custom",
                "is_custom_area": true
            ]))
        } else if selectIfPossible {
            validationMessage = "Unselect one area to add \(area)."
        }
        newAreaName = ""
        selectedCustomAreaIcon = "sparkles"
        isChoosingCustomAreaIcon = false
        iconPickerArea = nil
        dismissKeyboard()
    }

    private func storedAreaName(for area: String) -> String {
        area == "Personal growth" ? "Personal" : area
    }

    private func dismissKeyboard() {
        focusedField = nil
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private func focusBecomingVisionIfNeeded() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
            guard page == 2, becomingVision.isEmpty else { return }
            focusedField = "becomingVision"
        }
    }

    private func startOnboardingCaretBlink() {
        onboardingCaretVisible = true
        withAnimation(.easeInOut(duration: 0.55).repeatForever(autoreverses: true)) {
            onboardingCaretVisible = false
        }
    }

    private func onboardingAnalyticsParameters(step: Int, skipped: Bool = false, extra: [String: Any] = [:]) -> [String: Any] {
        var parameters: [String: Any] = [
            "step": step,
            "step_name": onboardingStepName(step),
            "total_steps": totalPages,
            "skipped": skipped,
            "is_signed_in": state.authSession?.isSignedIn == true,
            "selected_area_count": selectedAreas.count,
            "custom_area_count": customAreas.count,
            "has_vision": cleanedBecomingVision.isEmpty == false
        ]
        extra.forEach { parameters[$0.key] = $0.value }
        return parameters
    }

    private func onboardingStepName(_ step: Int) -> String {
        switch step {
        case 0: return "account"
        case 1: return "plan_intro"
        case 2: return "vision"
        case 3: return "life_areas"
        default: return "notifications"
        }
    }

    private func previous() {
        dismissKeyboard()
        validationMessage = ""
        guard page > 0 else { return }
        withAnimation(.easeOut(duration: 0.22)) {
            page = max(page - 1, 0)
        }
    }

    private var onboardingFixedControls: some View {
        ZStack(alignment: .topTrailing) {
            if page != 0 {
                Button(action: skipCurrentPage) {
                    Text(L("Skip"))
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.72))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(.white.opacity(0.26), in: Capsule(style: .continuous))
                        .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.46), lineWidth: 1))
                }
                .buttonStyle(.plain)
                .padding(.top, 58)
                .padding(.trailing, 28)
            }

            if page != 0 {
                onboardingBottomButton(title: primaryButtonTitle, activeIndex: page)
                    .frame(width: UIScreen.main.bounds.width - 68)
                    .padding(.horizontal, 34)
                    .padding(.bottom, 36)
                    .frame(
                        width: UIScreen.main.bounds.width,
                        height: UIScreen.main.bounds.height,
                        alignment: .bottom
                    )
            }
        }
        .frame(width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height)
        .position(
            x: UIScreen.main.bounds.width / 2,
            y: UIScreen.main.bounds.height / 2
        )
        .ignoresSafeArea()
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }

    private func onboardingCard<Background: View, Content: View>(
        activeIndex: Int,
        @ViewBuilder background: @escaping () -> Background,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        // SHARED ONBOARDING LAYOUT
        // This wraps every onboarding screen. Change global onboarding
        // background treatment, top/bottom padding, and the Skip button here.
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()
            background()
            LinearGradient(
                // Shared overlay tint for onboarding screens.
                colors: [
                    .white.opacity(0.20),
                    .white.opacity(0.04),
                    .black.opacity(0.04)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .allowsHitTesting(false)

            // Tap anywhere outside the interactive onboarding content to dismiss
            // the keyboard. This layer stays behind the fields/buttons, so it does
            // not steal taps from TextField or the custom vision UITextView.
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture {
                    dismissKeyboard()
                }

            VStack(alignment: .leading, spacing: 0) {
                content()
            }
            // Shared content margins for every onboarding screen.
            .padding(.horizontal, 34)
            .padding(.top, 98)
            .padding(.bottom, activeIndex == 0 ? 36 : 154)
        }
        .frame(width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height)
        .position(
            x: UIScreen.main.bounds.width / 2,
            y: UIScreen.main.bounds.height / 2
        )
        .clipShape(RoundedRectangle(cornerRadius: 0, style: .continuous))
        .ignoresSafeArea()
    }

    private func onboardingCard<Content: View>(
        activeIndex: Int,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        onboardingCard(activeIndex: activeIndex, background: {
            EmptyView()
        }, content: content)
    }

    private func cardHeader(title: Text, subtitle: String) -> some View {
        // SHARED ONBOARDING HEADER
        // Change headline font, subtitle font, divider, and header spacing here.
        VStack(alignment: .center, spacing: 12) {
            title
                .font(LevelUpFont.titleLarge())
                .foregroundStyle(LevelUpColor.ink)
                .tracking(-1.04)
                .lineSpacing(1)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, alignment: .center)

            Text(subtitle)
                .font(LevelUpFont.body2())
                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .frame(maxWidth: 286, alignment: .center)
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }

    private func onboardingBottomButton(title: String, activeIndex: Int) -> some View {
        // SHARED ONBOARDING CTA + PROGRESS DOTS
        // Change the bottom Continue button and page dots here. The visible dot
        // is controlled by `activeIndex`; total dot count comes from `totalPages`.
        VStack(spacing: 18) {
            Button(action: next) {
                Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 64)
                .background(LevelUpColor.ink, in: Capsule(style: .continuous))
                .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.10), lineWidth: 1))
            }
            .disabled(isSubmitting || isRequestingNotifications)
            .buttonStyle(.plain)

            HStack(spacing: 14) {
                ForEach(0..<totalPages, id: \.self) { index in
                    Circle()
                        .fill(index == activeIndex ? LevelUpColor.ink : LevelUpColor.ink.opacity(0.16))
                        .frame(width: index == activeIndex ? 9 : 8, height: index == activeIndex ? 9 : 8)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func onboardingVisionTextField(text: Binding<String>, placeholder: String, fieldId: String) -> some View {
        let visionFontSize: CGFloat = 20
        let visionLineSpacing: CGFloat = 10
        let visionFont = Font.system(size: visionFontSize, weight: .medium)
        let fieldFocus = Binding<Bool>(
            get: { focusedField == fieldId },
            set: { focusedField = $0 ? fieldId : nil }
        )

        return ZStack(alignment: .topLeading) {
            if text.wrappedValue.isEmpty {
                HStack(alignment: .top, spacing: 7) {
                    RoundedRectangle(cornerRadius: 1, style: .continuous)
                        .fill(Color.blue)
                        .frame(width: 2, height: 28)
                        .opacity(onboardingCaretVisible ? 1 : 0)

                    Text(placeholder)
                        .font(visionFont)
                        .foregroundStyle(LevelUpColor.ink.opacity(0.38))
                        .lineLimit(2)
                        .lineSpacing(visionLineSpacing)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .topLeading)
                }
                .allowsHitTesting(false)
                .onAppear {
                    // Restart the custom blue caret animation only when the
                    // Shape your vision placeholder is actually on screen.
                    // Starting it at the onboarding root can happen before this
                    // page exists, leaving the caret stuck invisible.
                    startOnboardingCaretBlink()
                }
            }

            OnboardingTwoLineTextView(
                text: text,
                isFocused: fieldFocus,
                fontSize: visionFontSize,
                lineSpacing: visionLineSpacing
            )
            .padding(.leading, 9)
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .frame(height: 66, alignment: .topLeading)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .frame(height: 96, alignment: .topLeading)
        .contentShape(Rectangle())
        .onTapGesture {
            focusedField = fieldId
        }
        .background(.white.opacity(0.36), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(.white.opacity(0.50), lineWidth: 0.9))
    }

    private func focusAreaTile(_ area: String, width: CGFloat) -> some View {
        let selected = selectedAreas.contains(area)
        let isCustom = customAreas.contains(area)
        let isEditingName = editingCustomArea == area

        return ZStack(alignment: .topTrailing) {
            VStack(spacing: 12) {
                Image(systemName: areaIcon(area))
                    .font(.system(size: 25, weight: .medium))
                    .foregroundStyle(LevelUpColor.ink)
                    .frame(height: 30)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if isCustom == false {
                            toggleArea(area)
                        } else if isEditingName == false {
                            toggleArea(area)
                        }
                    }

                if isCustom && isEditingName {
                    TextField("", text: $editingCustomAreaName)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.90))
                        .multilineTextAlignment(.center)
                        .textInputAutocapitalization(.words)
                        .focused($focusedField, equals: customAreaFocusId(area))
                        .submitLabel(.done)
                        .onSubmit { commitCustomAreaRename(area) }
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                        .frame(height: 24)
                        .padding(.horizontal, 4)
                } else {
                    Text(area)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.84))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.78)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if isCustom {
                                beginEditingCustomArea(area)
                            } else {
                                toggleArea(area)
                            }
                        }
                }
            }
            .padding(.horizontal, 6)
            .frame(width: width, height: 92)
            .background(
                Color(hex: selected ? 0xD8D9D9 : 0xE5E5E4).opacity(0.86),
                in: RoundedRectangle(cornerRadius: 13, style: .continuous)
            )
            .contentShape(RoundedRectangle(cornerRadius: 13, style: .continuous))

            if selected {
                Image(systemName: "checkmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 24, height: 24)
                    .background(LevelUpColor.ink.opacity(0.92), in: Circle())
                    .padding(7)
            }

            if isCustom {
                Button {
                    dismissKeyboard()
                    editingCustomArea = nil
                    editingCustomAreaName = ""

                    if iconPickerArea == area {
                        closeCustomAreaIconPicker()
                    } else {
                        iconPickerArea = area
                        selectedCustomAreaIcon = customAreaIcons[area] ?? "sparkles"
                        isChoosingCustomAreaIcon = false
                    }
                } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(LevelUpColor.ink)
                        .frame(width: 24, height: 24)
                        .background(.white.opacity(0.45), in: Circle())
                }
                .buttonStyle(.plain)
                .padding(7)
                .frame(width: width, height: 92, alignment: .bottomTrailing)
            }
        }
        .frame(width: width, height: 92)
    }

    private func customAreaTile(width: CGFloat) -> some View {
        ZStack(alignment: .topTrailing) {
            Button {
                if newAreaName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    focusedField = "customArea"
                } else {
                    addCustomArea()
                }
            } label: {
                VStack(spacing: 8) {
                    Image(systemName: selectedCustomAreaIcon)
                        .font(.system(size: 24, weight: .medium))
                        .foregroundStyle(LevelUpColor.ink)

                    TextField(L("Other"), text: $newAreaName)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(LevelUpColor.ink)
                        .multilineTextAlignment(.center)
                        .textInputAutocapitalization(.words)
                        .focused($focusedField, equals: "customArea")
                        .submitLabel(.return)
                        .onSubmit(addCustomArea)
                        .frame(height: 24)
                }
                .padding(.horizontal, 6)
                .frame(width: width, height: 92)
                .background(Color(hex: 0xE5E5E4).opacity(0.86), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
            }
            .buttonStyle(.plain)
            .frame(width: width, height: 92)

            Button {
                dismissKeyboard()
                editingCustomArea = nil
                editingCustomAreaName = ""
                iconPickerArea = nil
                withAnimation(.easeOut(duration: 0.18)) {
                    isChoosingCustomAreaIcon.toggle()
                }
            } label: {
                Image(systemName: "pencil")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(LevelUpColor.ink)
                    .frame(width: 28, height: 28)
                    .background(.white.opacity(0.26), in: Circle())
            }
            .buttonStyle(.plain)
            .padding(7)

        }
        .frame(width: width, height: 92)
    }

    private func customAreaFocusId(_ area: String) -> String {
        "customAreaName:\(area)"
    }

    private func beginEditingCustomArea(_ area: String) {
        closeCustomAreaIconPicker()
        editingCustomArea = area
        editingCustomAreaName = area
        DispatchQueue.main.async {
            focusedField = customAreaFocusId(area)
        }
    }

    private func commitCustomAreaRename(_ area: String) {
        guard editingCustomArea == area else { return }

        let renamedArea = editingCustomAreaName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard renamedArea.isEmpty == false else {
            editingCustomAreaName = area
            return
        }

        let duplicateExists = allAreas.contains { candidate in
            candidate != area && candidate.caseInsensitiveCompare(renamedArea) == .orderedSame
        }
        guard duplicateExists == false else {
            validationMessage = "That life area already exists."
            return
        }

        if renamedArea != area, let index = customAreas.firstIndex(of: area) {
            customAreas[index] = renamedArea

            if selectedAreas.remove(area) != nil {
                selectedAreas.insert(renamedArea)
            }

            if let icon = customAreaIcons.removeValue(forKey: area) {
                customAreaIcons[renamedArea] = icon
            }

            if let vision = areaVisions.removeValue(forKey: area) {
                areaVisions[renamedArea] = vision
            }

            if iconPickerArea == area {
                iconPickerArea = renamedArea
            }
        }

        validationMessage = ""
        editingCustomArea = nil
        editingCustomAreaName = ""
        focusedField = nil
    }

    private func closeCustomAreaIconPicker() {
        withAnimation(.easeOut(duration: 0.18)) {
            isChoosingCustomAreaIcon = false
            iconPickerArea = nil
        }
    }

    private var customAreaIconPickerPanel: some View {
        let columns = Array(repeating: GridItem(.fixed(34), spacing: 8), count: 5)
        return LazyVGrid(columns: columns, spacing: 8) {
            ForEach(customAreaIconOptions, id: \.self) { icon in
                Button {
                    if let iconPickerArea {
                        customAreaIcons[iconPickerArea] = icon
                    } else {
                        selectedCustomAreaIcon = icon
                    }
                    withAnimation(.easeOut(duration: 0.18)) {
                        isChoosingCustomAreaIcon = false
                        iconPickerArea = nil
                    }
                } label: {
                    Image(systemName: icon)
                        .font(.system(size: 19, weight: .medium))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.82))
                        .frame(width: 34, height: 34)
                        .background(
                            currentIconPickerSelection == icon ? .white.opacity(0.58) : .white.opacity(0.22),
                            in: Circle()
                        )
                        .overlay(Circle().stroke(.white.opacity(0.54), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(12)
        .frame(width: 232, height: 286, alignment: .topLeading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .background(.white.opacity(0.32), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(.white.opacity(0.62), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.12), radius: 18, y: 10)
    }

    private var currentIconPickerSelection: String {
        if let iconPickerArea {
            return customAreaIcons[iconPickerArea] ?? "sparkles"
        }
        return selectedCustomAreaIcon
    }

    private func focusAreaRow(_ area: String) -> some View {
        let selected = selectedAreas.contains(area)
        return Button {
            toggleArea(area)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: areaIcon(area))
                    .font(.system(size: 14, weight: .semibold))
                    .frame(width: 22)
                Text(area)
                    .font(.system(size: 13, weight: .medium))
                Spacer()
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundStyle(LevelUpColor.ink.opacity(selected ? 0.92 : 0.66))
            .padding(.horizontal, 12)
            .frame(height: 38)
            .background(.white.opacity(selected ? 0.48 : 0.28), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(.white.opacity(0.42), lineWidth: 0.7))
        }
        .buttonStyle(.plain)
    }

    private var customAreaRow: some View {
        HStack(spacing: 8) {
            Image(systemName: "pencil")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(LevelUpColor.ink.opacity(0.64))
                .frame(width: 22)

            TextField(L("Other (your own)"), text: $newAreaName)
                .font(.system(size: 13, weight: .medium))
                .textInputAutocapitalization(.words)
                .focused($focusedField, equals: "customArea")

            Button(action: addCustomArea) {
                Image(systemName: "plus.circle")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(LevelUpColor.ink.opacity(0.62))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .frame(height: 38)
        .background(.white.opacity(0.28), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(.white.opacity(0.42), lineWidth: 0.7))
    }

    private func areaIcon(_ area: String) -> String {
        defaultLifeAreaIcon(area, customIcons: customAreaIcons)
    }

    private var customAreaIconOptions: [String] {
        levelUpLifeAreaIconOptions
    }

    private func accountStatusPill(icon: String, title: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
            Text(title)
        }
        .font(.system(size: 14, weight: .semibold))
        .foregroundStyle(LevelUpColor.ink)
        .frame(maxWidth: .infinity)
        .frame(height: 46)
        .background(.white.opacity(0.36), in: Capsule(style: .continuous))
        .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.54), lineWidth: 1))
    }

    private func googleAccountStatusPill(title: String) -> some View {
        HStack(spacing: 8) {
            GoogleLogoMark()
                .frame(width: 18, height: 18)
            Text(title)
        }
        .font(.system(size: 14, weight: .semibold))
        .foregroundStyle(LevelUpColor.ink)
        .frame(maxWidth: .infinity)
        .frame(height: 46)
        .background(.white.opacity(0.36), in: Capsule(style: .continuous))
        .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.54), lineWidth: 1))
    }
}

private struct LevelUpSignInOnboardingScreen: View {
    let accountMessage: String
    let validationMessage: String
    let onGoogle: () -> Void
    let onApple: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Sign-in title vertical position: lower this number to move the
            // "Sign in to level up" headline upward on the first onboarding screen.
            Spacer()
                .frame(height: 0)

            SignInLevelUpTitle()

            Spacer()
                .frame(height: 88)

            SignInGoalCardsMarquee()
                .frame(maxWidth: .infinity)
                .frame(height: 292)
                // `onboardingCard` adds 34 pt horizontal padding to all content.
                // Cancel it symmetrically for the marquee so it reaches both
                // screen edges without shifting the marquee left or right.
                .padding(.horizontal, -34)

            Spacer()
                .frame(height: 68)

            VStack(spacing: 12) {
                Button(action: onGoogle) {
                    SignInSocialButtonLabel(kind: .google)
                }
                .buttonStyle(.plain)

                Button(action: onApple) {
                    SignInSocialButtonLabel(kind: .apple)
                }
                .buttonStyle(.plain)

                if accountMessage.isEmpty == false {
                    Text(accountMessage)
                        .font(LevelUpFont.captionEmphasized())
                        .foregroundStyle(LevelUpColor.ink.opacity(0.58))
                        .multilineTextAlignment(.center)
                        .padding(.top, 2)
                }

                if validationMessage.isEmpty == false {
                    Text(validationMessage)
                        .font(LevelUpFont.captionEmphasized())
                        .foregroundStyle(LevelUpColor.destructive)
                        .multilineTextAlignment(.center)
                }
            }
            .frame(maxWidth: 327)
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.bottom, 20)
        }
        .offset(y: 35)
        .overlay(alignment: .bottom) {
            HStack(spacing: 3) {
                Text(L("By continuing you agree to our"))
                Link("Privacy Policy", destination: URL(string: "https://levelupbylucy.com/privacy/")!)
                    .underline()
            }
            .font(.system(size: 11, weight: .regular))
            .foregroundStyle(LevelUpColor.ink.opacity(0.42))
            // Move visually instead of using negative padding; negative padding was
            // changing layout but not reliably moving the rendered overlay.
            .offset(y: 34)
        }
    }
}

private struct SignInGoalCardsMarquee: View {
    var body: some View {
        VStack(spacing: 6) {
            SignInGoalCardsMarqueeRow(
                imageName: "signin_goal_cards_row_1",
                direction: .right,
                height: 93,
                aspectRatio: 1569.0 / 258.0,
                duration: 38,
                phase: 0.16
            )

            SignInGoalCardsMarqueeRow(
                imageName: "signin_goal_cards_row_2",
                direction: .left,
                height: 93,
                aspectRatio: 1644.0 / 246.0,
                duration: 34,
                phase: 0.52
            )

            SignInGoalCardsMarqueeRow(
                imageName: "signin_goal_cards_row_3",
                direction: .right,
                height: 93,
                aspectRatio: 1638.0 / 228.0,
                duration: 38,
                phase: 0.34
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipped(antialiased: false)
    }
}

private enum SignInGoalCardsMarqueeDirection {
    case left
    case right
}

private struct SignInGoalCardsMarqueeRow: View {
    let imageName: String
    let direction: SignInGoalCardsMarqueeDirection
    let height: CGFloat
    let aspectRatio: CGFloat
    let duration: TimeInterval
    let phase: Double

    var body: some View {
        GeometryReader { proxy in
            let imageWidth = max(height * aspectRatio, proxy.size.width * 1.35)

            TimelineView(.animation) { timeline in
                let progress = ((timeline.date.timeIntervalSinceReferenceDate / duration) + phase)
                    .truncatingRemainder(dividingBy: 1)
                let offset = marqueeOffset(progress: progress, imageWidth: imageWidth)

                HStack(spacing: 0) {
                    ForEach(0..<3, id: \.self) { _ in
                        BundledImage(name: imageName, contentMode: .fit)
                            .frame(width: imageWidth, height: height)
                    }
                }
                .offset(x: offset)
            }
        }
        .frame(height: height)
    }

    private func marqueeOffset(progress: Double, imageWidth: CGFloat) -> CGFloat {
        switch direction {
        case .left:
            return -CGFloat(progress) * imageWidth
        case .right:
            return -imageWidth + CGFloat(progress) * imageWidth
        }
    }
}

private struct SignInLevelUpTitle: View {
    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            Text(L("Sign in to"))
                .font(LevelUpFont.titleLarge())
                .tracking(-1.04)
                .foregroundStyle(LevelUpColor.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.72)

            BundledImage(name: "levelup_logo", contentMode: .fit)
                .frame(width: 154, height: 57)
                .accessibilityLabel(L("level up."))
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }
}

private struct LevelUpPlanIntroOnboardingScreen<BottomControls: View>: View {
    let bottomControls: () -> BottomControls

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
                .frame(height: 80)

            planTitle

            Spacer()
                .frame(height: 40)

            BundledImage(name: "plan_flow_content", contentMode: .fit)
                .frame(maxWidth: .infinity)
                .frame(height: 394 * 1.0)

            Spacer(minLength: 34)

            bottomControls()
        }
    }

    private var planTitle: some View {
        VStack(alignment: .center, spacing: 0) {
            Text(L("Turn your vision"))
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(L("into a"))
                Text(L("plan"))
                    .italic()
            }
        }
        .font(LevelUpFont.titleLarge())
        .tracking(-1.04)
        .foregroundStyle(LevelUpColor.ink)
        .multilineTextAlignment(.center)
        .lineSpacing(2)
        .frame(maxWidth: .infinity)
    }
}

private struct SignInSocialButtonLabel: View {
    enum Kind {
        case google
        case apple
    }

    let kind: Kind

    var body: some View {
        HStack(spacing: 14) {
            icon
                .frame(width: 34, height: 34)

            Text(title)
                .font(LevelUpFont.heading5Emphasized())
                .foregroundStyle(LevelUpColor.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.78)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 64)
        .background(.white.opacity(0.78), in: RoundedRectangle(cornerRadius: 33, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 33, style: .continuous)
                .stroke(.black.opacity(0.08), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.055), radius: 24, y: 12)
    }

    private var title: String {
        switch kind {
        case .google:
            return "Continue with Google"
        case .apple:
            return "Continue with Apple"
        }
    }

    @ViewBuilder private var icon: some View {
        switch kind {
        case .google:
            GoogleLogoMark()
                .frame(width: 26, height: 26)
        case .apple:
            Image(systemName: "apple.logo")
                .font(.system(size: 27, weight: .semibold))
                .foregroundStyle(LevelUpColor.ink)
        }
    }
}

private struct GoogleLogoMark: View {
    var body: some View {
        Group {
            if let image = Self.googleLogoImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            } else {
                Text("G")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color(hex: 0x4285F4))
            }
        }
        .frame(width: 18, height: 18)
        .accessibilityHidden(true)
    }

    private static var googleLogoImage: UIImage? {
        #if canImport(GoogleSignIn)
        let bundleNames = ["GoogleSignIn_GoogleSignIn", "GoogleSignIn"]
        for bundleName in bundleNames {
            if let path = Bundle.main.path(forResource: bundleName, ofType: "bundle"),
               let bundle = Bundle(path: path),
               let image = image(named: "google", in: bundle) {
                return image
            }

            let classBundle = Bundle(for: GIDSignIn.self)
            if let path = classBundle.path(forResource: bundleName, ofType: "bundle"),
               let bundle = Bundle(path: path),
               let image = image(named: "google", in: bundle) {
                return image
            }
        }
        #endif

        return nil
    }

    private static func image(named name: String, in bundle: Bundle) -> UIImage? {
        guard let url = bundle.url(forResource: name, withExtension: "png") else { return nil }
        return UIImage(contentsOfFile: url.path)
    }
}

private struct LevelUpStartupVideoView: View {
    let url: URL
    let hapticDelay: TimeInterval
    let showsSkipHint: Bool
    let typingHapticDelays: [TimeInterval]
    let onSkip: () -> Void

    init(
        url: URL,
        hapticDelay: TimeInterval,
        showsSkipHint: Bool,
        typingHapticDelays: [TimeInterval] = [],
        onSkip: @escaping () -> Void
    ) {
        self.url = url
        self.hapticDelay = hapticDelay
        self.showsSkipHint = showsSkipHint
        self.typingHapticDelays = typingHapticDelays
        self.onSkip = onSkip
    }

    @State private var player: AVPlayer?
    @State private var hapticTask: Task<Void, Never>?

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if let player {
                AVPlayerFillView(player: player)
                    .ignoresSafeArea()
                    .disabled(true)
            }

            if showsSkipHint {
                VStack {
                    HStack {
                        Spacer()

                        Button(action: onSkip) {
                            Text(L("Skip"))
                                .font(LevelUpFont.captionEmphasized())
                                .foregroundStyle(LevelUpColor.glassText)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .background(
                                    .ultraThinMaterial,
                                    in: Capsule(style: .continuous)
                                )
                                .overlay(
                                    Capsule(style: .continuous)
                                        .stroke(.white.opacity(0.45), lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 64)

                    Spacer()

                    Text(L("Tap anywhere to skip"))
                        .font(LevelUpFont.caption())
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                        .padding(.bottom, 36)
                }
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onSkip)
        .onAppear {
            let newPlayer = AVPlayer(url: url)
            player = newPlayer

            newPlayer.play()

            hapticTask = Task { @MainActor in

                // MARK: - Typing haptics
                var previousDelay: TimeInterval = 0

                for delay in typingHapticDelays.sorted() {
                    let waitTime = max(0, delay - previousDelay)

                    if waitTime > 0 {
                        try? await Task.sleep(
                            nanoseconds: UInt64(waitTime * 1_000_000_000)
                        )
                    }

                    guard !Task.isCancelled else { return }

                    LevelUpHaptics.typingTickIfEnabled()

                    previousDelay = delay
                }

                // MARK: - Final logo haptic
                let remainingDelay = max(
                    0,
                    hapticDelay - previousDelay
                )

                if remainingDelay > 0 {
                    try? await Task.sleep(
                        nanoseconds: UInt64(remainingDelay * 1_000_000_000)
                    )
                }

                guard !Task.isCancelled else { return }

                await LevelUpHaptics.launchVideoPatternIfEnabled()
            }

            NotificationCenter.default.addObserver(
                forName: .AVPlayerItemDidPlayToEndTime,
                object: newPlayer.currentItem,
                queue: .main
            ) { _ in
                onSkip()
            }
        }
        .onDisappear {
            hapticTask?.cancel()
            hapticTask = nil

            player?.pause()
            player = nil
        }
    }
}

private struct AVPlayerFillView: UIViewRepresentable {
    let player: AVPlayer

    func makeUIView(context: Context) -> PlayerLayerView {
        let view = PlayerLayerView()
        view.playerLayer.player = player
        view.playerLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: PlayerLayerView, context: Context) {
        uiView.playerLayer.player = player
        uiView.playerLayer.videoGravity = .resizeAspectFill
    }
}

private final class PlayerLayerView: UIView {
    override static var layerClass: AnyClass { AVPlayerLayer.self }
    var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }
}

private struct OnboardingVisualStep: View {

    let title: Text
    let subtitle: String
    let imageName: String

    var body: some View {
        OnboardingContentStep(title: title, subtitle: subtitle) {
            BundledImage(name: imageName, contentMode: .fill)
                .saturation(0)
                .contrast(1.04)
                .opacity(0.76)
                .frame(maxWidth: .infinity)
                .frame(height: 408)
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                .overlay(
                    LinearGradient(
                        colors: [.clear, .black.opacity(0.22)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                )
        }
    }
}

private struct OnboardingContentStep<Content: View>: View {
    let title: Text
    let subtitle: String?
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                title
                    .font(LevelUpFont.heading2())
                    .tracking(-1.1)
                    .foregroundStyle(LevelUpColor.ink)
                    .padding(.top, 42)

                if let subtitle {
                    Rectangle()
                        .fill(LevelUpColor.ink.opacity(0.36))
                        .frame(width: 32, height: 1)
                        .padding(.top, 24)

                    Text(subtitle)
                        .font(LevelUpFont.body())
                        .foregroundStyle(LevelUpColor.muted)
                        .padding(.top, 18)
                }

                content
                    .padding(.top, 28)
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
    }
}

struct HomePlaceholderView: View {
    @EnvironmentObject private var state: LevelUpAppState
    @State private var selectedDate = Calendar.current.startOfDay(for: Date())
    @State private var selectedHomeSection: HomeSection = .tasks
    @State private var isShowingCalendar = false
    @State private var isShowingAddItemChoice = false
    @State private var isShowingAddHabitSheet = false
    @State private var isShowingAddTask = false
    @State private var isShowingCreateRoutine = false
    @State private var isShowingAddMorningHabit = false
    @State private var isShowingAddEveningHabit = false
    @State private var isShowingAddCustomHabit = false
    @State private var editingMorningHabit: MorningHabit?
    @State private var editingEveningHabit: MorningHabit?
    @State private var editingCustomHabit: MorningHabit?
    @State private var editingHabitChallenge: HabitChallengeEntry?
    @State private var editingRoutineKind: HomeRoutineKind?
    @State private var editingTask: DailyTask?
    @State private var draggedTimelineEntryId: String?
    @State private var draggedMorningHabitId: String?
    @State private var draggedEveningHabitId: String?
    @State private var draggedCustomHabitId: String?
    @State private var draggedHabitChallengeId: String?
    @State private var showFireworks = false
    @State private var blockDaySwipeUntil = Date.distantPast
    @State private var isShowingSixtySixChallengeComplete = false
    @AppStorage("level_up_66_challenge_completion_seen") private var didSeeSixtySixChallengeCompletion = false

    private enum HomeSection: String, CaseIterable, Identifiable {
        case tasks
        case habits

        var id: String { rawValue }

        var title: String {
            switch self {
            case .tasks: return "Tasks"
            case .habits: return "Habits"
            }
        }
    }

    enum HabitChallengeSource: String, CaseIterable, Identifiable {
        case morning
        case evening
        case custom
        case none

        var id: String { rawValue }

        var title: String {
            switch self {
            case .morning: return "Morning routine"
            case .evening: return "Evening routine"
            case .custom: return "Routine"
            case .none: return "No routine"
            }
        }
    }

    struct HabitChallengeEntry: Identifiable, Equatable {
        let routineName: String
        let source: HabitChallengeSource
        let habit: MorningHabit

        var id: String { habit.id }
    }

    private var selectedTasks: [DailyTask] {
        tasks(for: selectedDate).sorted { first, second in
            let firstSort = first.sortIndex ?? taskFallbackIndex(first)
            let secondSort = second.sortIndex ?? taskFallbackIndex(second)
            if firstSort != secondSort {
                return firstSort < secondSort
            }
            return first.title.localizedCaseInsensitiveCompare(second.title) == .orderedAscending
        }
    }

    private var selectedCompletedCount: Int {
        selectedTasks.filter(\.completed).count
    }

    private var todayTasks: [DailyTask] {
        tasks(for: Date())
    }

    private var actualTodayProgress: Double {
        guard todayTasks.isEmpty == false else { return 0 }
        return Double(todayTasks.filter(\.completed).count) / Double(todayTasks.count)
    }

    private var weeklyProgress: Double {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let weekday = calendar.component(.weekday, from: today)
        let daysFromMonday = (weekday + 5) % 7
        let weekStart = calendar.date(byAdding: .day, value: -daysFromMonday, to: today) ?? today
        let weekEnd = calendar.date(byAdding: .day, value: 7, to: weekStart) ?? today
        let weekTasks = state.tasks.filter { task in
            guard let plannedFor = task.plannedFor else {
                return calendar.isDateInToday(today)
            }
            return plannedFor >= weekStart && plannedFor < weekEnd
        }
        guard weekTasks.isEmpty == false else { return 0 }
        return Double(weekTasks.filter(\.completed).count) / Double(weekTasks.count)
    }

    private var habitChallengeCompletedDays: Int {
        let habits = state.morningHabits + state.eveningHabits + state.customRoutineHabits
        guard habits.isEmpty == false else { return 0 }
        let calendar = Calendar.current
        var cursor = calendar.startOfDay(for: Date())
        var completedDays = 0
        for _ in 0..<66 {
            let key = dayKey(cursor)
            guard habits.allSatisfy({ $0.completedDayKeys.contains(key) }) else { break }
            completedDays += 1
            cursor = calendar.date(byAdding: .day, value: -1, to: cursor) ?? cursor
        }
        return completedDays
    }

    private var sortedMorningHabits: [MorningHabit] {
        sortedHabits(state.morningHabits)
    }

    private var sortedEveningHabits: [MorningHabit] {
        sortedHabits(state.eveningHabits)
    }

    private var sortedCustomHabits: [MorningHabit] {
        sortedHabits(state.customRoutineHabits)
    }

    private var habitChallengeEntries: [HabitChallengeEntry] {
        var entries: [HabitChallengeEntry] = []
        entries.append(contentsOf: sortedMorningHabits.map { HabitChallengeEntry(routineName: state.morningRoutineTitle, source: .morning, habit: $0) })
        if state.isCustomRoutineVisible {
            entries.append(contentsOf: sortedCustomHabits.map { HabitChallengeEntry(routineName: state.customRoutineTitle, source: .custom, habit: $0) })
        }
        entries.append(contentsOf: sortedEveningHabits.map { HabitChallengeEntry(routineName: state.eveningRoutineTitle, source: .evening, habit: $0) })
        entries.append(contentsOf: sortedHabits(state.standaloneHabits).map { HabitChallengeEntry(routineName: "No routine", source: .none, habit: $0) })
        return entries.enumerated().sorted { first, second in
            let firstSort = first.element.habit.sortIndex ?? first.offset
            let secondSort = second.element.habit.sortIndex ?? second.offset
            if firstSort != secondSort { return firstSort < secondSort }
            return first.element.habit.title.localizedCaseInsensitiveCompare(second.element.habit.title) == .orderedAscending
        }.map(\.element)
    }

    private var completedHabitCountToday: Int {
        habitChallengeEntries.filter { $0.habit.completedDayKeys.contains(dayKey(selectedDate)) }.count
    }

    private enum HomeRoutineKind: String, Identifiable {
        case morning
        case custom
        case evening

        var id: String { rawValue }
    }

    private enum HomeTimelineEntry: Identifiable, Equatable {
        case routine(HomeRoutineKind)
        case task(DailyTask)
        case empty

        var id: String {
            switch self {
            case .routine(let kind): return "routine-\(kind.rawValue)"
            case .task(let task): return "task-\(task.id)"
            case .empty: return "empty-state"
            }
        }

        var task: DailyTask? {
            if case .task(let task) = self { return task }
            return nil
        }

        var isTask: Bool {
            if case .task = self { return true }
            return false
        }

        var isRoutine: Bool {
            if case .routine = self { return true }
            return false
        }

        var isEveningRoutine: Bool {
            if case .routine(.evening) = self { return true }
            return false
        }

        var hasDescription: Bool {
            guard case .task(let task) = self else { return false }
            return !task.subtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }

    private func sortedHabits(_ habits: [MorningHabit]) -> [MorningHabit] {
        habits.enumerated().sorted { first, second in
            let firstSort = first.element.sortIndex ?? first.offset
            let secondSort = second.element.sortIndex ?? second.offset
            if firstSort != secondSort { return firstSort < secondSort }
            return first.element.title.localizedCaseInsensitiveCompare(second.element.title) == .orderedAscending
        }.map(\.element)
    }

    private func routineTimeText(_ habits: [MorningHabit], fallbackMinutes: Int) -> String {
        let minutes = fallbackMinutes
        return String(format: "%d:%02d", (minutes / 60) % 24, minutes % 60)
    }

    private func routineTitle(for kind: HomeRoutineKind) -> String {
        switch kind {
        case .morning:
            return state.morningRoutineTitle
        case .custom:
            return state.customRoutineTitle
        case .evening:
            return state.eveningRoutineTitle
        }
    }

    private func routineTimeMinutes(for kind: HomeRoutineKind) -> Int {
        switch kind {
        case .morning:
            return state.morningRoutineTimeMinutes
        case .custom:
            return state.customRoutineTimeMinutes
        case .evening:
            return state.eveningRoutineTimeMinutes
        }
    }

    private func routineTintHex(for kind: HomeRoutineKind) -> Int? {
        switch kind {
        case .morning:
            return state.morningRoutineTintHex
        case .custom:
            return state.customRoutineTintHex
        case .evening:
            return state.eveningRoutineTintHex
        }
    }

    private var defaultNewRoutineTitle: String {
        if !state.isMorningRoutineVisible { return "MORNING ROUTINE" }
        if !state.isEveningRoutineVisible { return "EVENING ROUTINE" }
        return "AFTERNOON ROUTINE"
    }

    private var defaultNewRoutineTime: Int {
        if !state.isMorningRoutineVisible { return 7 * 60 }
        if !state.isEveningRoutineVisible { return 22 * 60 }
        return 14 * 60
    }

    private var timelineEntries: [HomeTimelineEntry] {
        var entries: [(sort: Int, entry: HomeTimelineEntry)] = []

        if state.isMorningRoutineVisible {
            entries.append((routineSort(.morning), .routine(.morning)))
        }
        if state.isCustomRoutineVisible {
            entries.append((routineSort(.custom), .routine(.custom)))
        }
        if selectedTasks.isEmpty {
            entries.append((untimedTaskSortBase, .empty))
        } else {
            entries.append(contentsOf: selectedTasks.map { task in
                (taskTimelineSort(task), .task(task))
            })
        }
        if state.isEveningRoutineVisible {
            entries.append((routineSort(.evening), .routine(.evening)))
        }

        return entries.sorted { first, second in
            if first.sort != second.sort { return first.sort < second.sort }
            return first.entry.id < second.entry.id
        }.map(\.entry)
    }

    private func routineSort(_ kind: HomeRoutineKind) -> Int {
        switch kind {
        case .morning: return state.morningRoutineTimeMinutes
        case .custom: return state.customRoutineTimeMinutes
        case .evening: return state.eveningRoutineTimeMinutes
        }
    }

    var body: some View {
        ZStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 16) {
                        HomeGreetingHeader(displayName: displayName) {
                            isShowingCalendar = true
                        }

                        WeekStripView(
                            selectedDate: $selectedDate,
                            tasks: state.tasks,
                            history: state.taskHistory,
                            todayProgress: actualTodayProgress
                        )
                            .padding(.top, 0)

                        TodayProgressGlassCard(
                            title: progressSectionTitle,
                            completedCount: selectedCompletedCount,
                            totalCount: selectedTasks.count,
                            progress: dailyProgress,
                            weeklyProgress: weeklyProgress,
                            streakDays: state.user.streakDays,
                            message: todayMessage,
                            allDone: allDone,
                            ringColor: todayProgressRingColor
                        )
                        .padding(.top, -22)
                    }
                    .simultaneousGesture(daySwipeGesture)

                    Picker(L("Home section"), selection: $selectedHomeSection) {
                        ForEach(HomeSection.allCases) { section in
                            Text(section.title)
                                .tag(section)
                        }
                    }
                    .pickerStyle(.segmented)
                    .tint(.white)
                    .accessibilityLabel(L("Home section"))
                    .padding(.top, 6)

                    if selectedHomeSection == .tasks {
                        todaysTasksSection
                    } else {
                        habitsSection
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 110)
            }

            if showFireworks {
                FireworksCelebrationView()
                    .transition(.opacity.combined(with: .scale))
                    .allowsHitTesting(false)
                    .zIndex(3)
            }
        }
        .background {
            LevelUpAppBackground(date: selectedDate)
                .ignoresSafeArea()
        }
        .fullScreenCover(isPresented: $isShowingCalendar) {
            LevelUpCalendarScreen(
                initialDate: selectedDate,
                tasks: state.tasks,
                goals: state.goals,
                history: state.taskHistory
            ) {
                isShowingCalendar = false
            }
        }
        .fullScreenCover(isPresented: $isShowingSixtySixChallengeComplete) {
            SixtySixChallengeCompleteScreen {
                isShowingSixtySixChallengeComplete = false
            }
        }
        .fullScreenCover(isPresented: $isShowingAddTask) {
            AddTaskScreen(
                selectedDate: selectedDate,
                goals: state.activeGoals,
                lifeAreas: Array(state.user.areaVisions.keys)
            ) { creation in
                Task {
                    if let newGoal = creation.newGoal {
                        await state.addGoal(newGoal, generateTasks: false)
                    }
                    await state.addTasks(creation.tasks)
                    isShowingAddTask = false
                }
            } onCancel: {
                isShowingAddTask = false
            }
        }
        .onAppear(perform: showSixtySixChallengeCompletionIfNeeded)
        .onChange(of: habitChallengeCompletedDays) { _, _ in
            showSixtySixChallengeCompletionIfNeeded()
        }
        .confirmationDialog(L("What do you want to add?"), isPresented: $isShowingAddItemChoice, titleVisibility: .visible) {
            Button(L("Daily task")) {
                isShowingAddTask = true
            }
            Button(L("Routine")) {
                isShowingCreateRoutine = true
            }
            Button(L("Cancel"), role: .cancel) {}
        }
        .sheet(isPresented: $isShowingAddHabitSheet) {
            AddHabitToRoutineSheet(customRoutineTitle: state.customRoutineTitle) { title, iconName, source in
                switch source {
                case .morning:
                    state.addMorningHabit(title: title, iconName: iconName)
                case .evening:
                    state.addEveningHabit(title: title, iconName: iconName)
                case .custom:
                    if state.isCustomRoutineVisible == false {
                        state.showCustomRoutine()
                    }
                    state.addCustomHabit(title: title, iconName: iconName)
                case .none:
                    state.addStandaloneHabit(title: title, iconName: iconName)
                }
                isShowingAddHabitSheet = false
            } onCancel: {
                isShowingAddHabitSheet = false
            }
            .presentationDetents([.height(660)])
            .presentationDragIndicator(.visible)
        }
        .sheet(item: $editingHabitChallenge) { entry in
            EditHabitChallengeSheet(entry: entry, customRoutineTitle: state.customRoutineTitle) { title, iconName, source, tintHex in
                state.updateHabitChallenge(
                    entry.habit,
                    from: entry.source.rawValue,
                    to: source.rawValue,
                    title: title,
                    iconName: iconName,
                    tintHex: tintHex
                )
                editingHabitChallenge = nil
            } onCancel: {
                editingHabitChallenge = nil
            }
            .presentationDetents([.height(760)])
            .presentationDragIndicator(.visible)
        }
        .sheet(item: $editingTask) { task in
            EditDailyTaskSheet(task: task, goals: state.goals, lifeAreas: Array(state.user.areaVisions.keys)) { updatedTask in
                Task {
                    await state.updateTask(updatedTask)
                    editingTask = nil
                }
            } onCancel: {
                editingTask = nil
            }
            .presentationDetents([.height(620)])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $isShowingCreateRoutine) {
            CreateRoutineSheet(
                sheetTitle: "Add routine",
                defaultRoutineTitle: defaultNewRoutineTitle,
                defaultTimeMinutes: defaultNewRoutineTime
            ) { routineTitle, habitTitle, iconName, timeMinutes in
                let normalizedTitle = routineTitle.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                if normalizedTitle.contains("morning") {
                    state.showMorningRoutine(title: routineTitle, timeMinutesAfterMidnight: timeMinutes)
                    if habitTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
                        state.addMorningHabit(title: habitTitle, iconName: iconName)
                    }
                } else if normalizedTitle.contains("evening") {
                    state.showEveningRoutine(title: routineTitle, timeMinutesAfterMidnight: timeMinutes)
                    if habitTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
                        state.addEveningHabit(title: habitTitle, iconName: iconName)
                    }
                } else {
                    state.showCustomRoutine(title: routineTitle, timeMinutesAfterMidnight: timeMinutes)
                    if habitTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
                        state.addCustomHabit(title: habitTitle, iconName: iconName)
                    }
                }
                isShowingCreateRoutine = false
            } onCancel: {
                isShowingCreateRoutine = false
            }
            .presentationDetents([.height(640)])
            .presentationDragIndicator(.visible)
        }
        .sheet(item: $editingRoutineKind) { kind in
            EditRoutineSheet(
                sheetTitle: "Edit routine",
                routineTitle: routineTitle(for: kind),
                timeMinutes: routineTimeMinutes(for: kind),
                tintHex: routineTintHex(for: kind)
            ) { title, timeMinutes, tintHex in
                switch kind {
                case .morning:
                    state.showMorningRoutine(title: title, timeMinutesAfterMidnight: timeMinutes)
                    state.updateMorningRoutineTint(tintHex)
                case .custom:
                    state.showCustomRoutine(title: title, timeMinutesAfterMidnight: timeMinutes)
                    state.updateCustomRoutineTint(tintHex)
                case .evening:
                    state.showEveningRoutine(title: title, timeMinutesAfterMidnight: timeMinutes)
                    state.updateEveningRoutineTint(tintHex)
                }
                editingRoutineKind = nil
            } onCancel: {
                editingRoutineKind = nil
            }
            .presentationDetents([.height(620)])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $isShowingAddMorningHabit) {
            AddMorningHabitSheet(sheetTitle: "Add morning habit", defaultTimeMinutes: 7 * 60) { title, iconName, _ in
                state.addMorningHabit(title: title, iconName: iconName)
                isShowingAddMorningHabit = false
            } onCancel: {
                isShowingAddMorningHabit = false
            }
            .presentationDetents([.height(540)])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $isShowingAddEveningHabit) {
            AddMorningHabitSheet(sheetTitle: "Add evening habit", defaultTimeMinutes: 22 * 60) { title, iconName, _ in
                state.addEveningHabit(title: title, iconName: iconName)
                isShowingAddEveningHabit = false
            } onCancel: {
                isShowingAddEveningHabit = false
            }
            .presentationDetents([.height(540)])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $isShowingAddCustomHabit) {
            AddMorningHabitSheet(sheetTitle: "Add routine habit", defaultTimeMinutes: state.customRoutineTimeMinutes) { title, iconName, _ in
                state.addCustomHabit(title: title, iconName: iconName)
                isShowingAddCustomHabit = false
            } onCancel: {
                isShowingAddCustomHabit = false
            }
            .presentationDetents([.height(540)])
            .presentationDragIndicator(.visible)
        }
        .sheet(item: $editingMorningHabit) { habit in
            AddMorningHabitSheet(habit: habit, sheetTitle: "Edit habit", defaultTimeMinutes: 7 * 60) { title, iconName, _ in
                state.updateMorningHabit(habit, title: title, iconName: iconName)
                editingMorningHabit = nil
            } onCancel: {
                editingMorningHabit = nil
            } onDelete: {
                state.deleteMorningHabit(habit)
                editingMorningHabit = nil
            }
            .presentationDetents([.height(540)])
            .presentationDragIndicator(.visible)
        }
        .sheet(item: $editingEveningHabit) { habit in
            AddMorningHabitSheet(habit: habit, sheetTitle: "Edit habit", defaultTimeMinutes: 22 * 60) { title, iconName, _ in
                state.updateEveningHabit(habit, title: title, iconName: iconName)
                editingEveningHabit = nil
            } onCancel: {
                editingEveningHabit = nil
            } onDelete: {
                state.deleteEveningHabit(habit)
                editingEveningHabit = nil
            }
            .presentationDetents([.height(540)])
            .presentationDragIndicator(.visible)
        }
        .sheet(item: $editingCustomHabit) { habit in
            AddMorningHabitSheet(habit: habit, sheetTitle: "Edit habit", defaultTimeMinutes: state.customRoutineTimeMinutes) { title, iconName, _ in
                state.updateCustomHabit(habit, title: title, iconName: iconName)
                editingCustomHabit = nil
            } onCancel: {
                editingCustomHabit = nil
            } onDelete: {
                state.deleteCustomHabit(habit)
                editingCustomHabit = nil
            }
            .presentationDetents([.height(540)])
            .presentationDragIndicator(.visible)
        }
    }

    private var todaysTasksSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(taskSectionTitle.uppercased())
                        .font(LevelUpFont.body1())
                        .tracking(0.6)
                        .foregroundStyle(LevelUpColor.glassText)
                    Text(L("%d of %d done", selectedCompletedCount, selectedTasks.count))
                        .font(LevelUpFont.caption())
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                }
                .offset(y: 1)
                Spacer()
                Button {
                    isShowingAddItemChoice = true
                } label: {
                    Image(systemName: "plus.circle")
                        .font(.system(size: 24, weight: .regular))
                        .foregroundStyle(LevelUpColor.glassText)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L("Add task or routine"))
            }

            let entries = timelineEntries
            ZStack(alignment: .topLeading) {
                if entries.count > 1 {
                    Rectangle()
                        .fill(LevelUpColor.ink.opacity(0.92))
                        .frame(width: 2, height: timelineConnectorHeight(for: entries))
                        .offset(x: 22, y: timelineConnectorTopOffset(for: entries))
                }

                VStack(spacing: 0) {
                    ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                        HStack(alignment: .center, spacing: 8) {
                            timelineMarker(for: entry)
                                .frame(width: 46, height: timelineRowHeight(for: entry))

                            timelineContent(for: entry)
                        }
                        .onDrop(
                            of: [UTType.text],
                            delegate: HomeTimelineDropDelegate(
                                targetEntryId: entry.id,
                                draggedEntryId: $draggedTimelineEntryId,
                                onMove: persistTaskTimelineOrder
                            )
                        )
                        .padding(.bottom, timelineSpacing(after: index, in: entries))
                    }
                }
            }
            .animation(.spring(response: 0.24, dampingFraction: 0.86), value: timelineEntries.map(\.id).joined(separator: "|"))
            .padding(.top, -2)
        }
        .offset(y: 2)
    }

    private var habitsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 8) {
                        Text("66 DAY CHALLENGE")
                            .font(LevelUpFont.body1())
                            .tracking(0.6)
                            .foregroundStyle(LevelUpColor.glassText)
                        ScienceBasedTag(
                            title: "66 Day Challenge",
                            evidence: .habitFormation
                        )
                    }

                    Text(L("%d of %d habit done today", completedHabitCountToday, habitChallengeEntries.count))
                        .font(LevelUpFont.caption())
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                }
                Spacer()
                Button {
                    isShowingAddHabitSheet = true
                } label: {
                    Image(systemName: "plus.circle")
                        .font(.system(size: 24, weight: .regular))
                        .foregroundStyle(LevelUpColor.glassText)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L("Add habit"))
            }

            if habitChallengeEntries.isEmpty {
                EmptyGlassState(
                    icon: "checklist",
                    title: "No habits yet",
                    subtitle: "Create a habit in a routine to start tracking a 66-day chain.",
                    colorScheme: .lightOnGlass
                )
            } else {
                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 12),
                        GridItem(.flexible(), spacing: 12)
                    ],
                    spacing: 12
                ) {
                    ForEach(habitChallengeEntries) { entry in
                        HabitSixtySixDayChallengeCard(
                            habit: entry.habit,
                            routineName: entry.routineName,
                            isCompletedToday: entry.habit.completedDayKeys.contains(dayKey(selectedDate)),
                            onToggle: { toggleHabitChallenge(entry) },
                            onEdit: { editingHabitChallenge = entry },
                            onDelete: { deleteHabitChallenge(entry) }
                        )
                        .onDrag {
                            LevelUpHaptics.tapIfEnabled()
                            draggedHabitChallengeId = entry.id
                            return NSItemProvider(object: entry.id as NSString)
                        }
                        .onDrop(
                            of: [UTType.text],
                            delegate: HabitChallengeDropDelegate(
                                targetEntry: entry,
                                visibleEntries: habitChallengeEntries,
                                draggedEntryId: $draggedHabitChallengeId,
                                onMove: persistHabitChallengeOrder
                            )
                        )
                    }
                }
            }
        }
        .padding(.top, 16)
    }

    private func toggleHabitChallenge(_ entry: HabitChallengeEntry) {
        switch entry.source {
        case .morning:
            state.toggleMorningHabit(entry.habit, on: selectedDate)
        case .evening:
            state.toggleEveningHabit(entry.habit, on: selectedDate)
        case .custom:
            state.toggleCustomHabit(entry.habit, on: selectedDate)
        case .none:
            state.toggleStandaloneHabit(entry.habit, on: selectedDate)
        }
    }

    private func deleteHabitChallenge(_ entry: HabitChallengeEntry) {
        switch entry.source {
        case .morning:
            state.deleteMorningHabit(entry.habit)
        case .evening:
            state.deleteEveningHabit(entry.habit)
        case .custom:
            state.deleteCustomHabit(entry.habit)
        case .none:
            state.deleteStandaloneHabit(entry.habit)
        }
    }

    private func persistHabitChallengeOrder(_ orderedEntries: [HabitChallengeEntry]) {
        let updates = orderedEntries.enumerated().map { offset, entry in
            (habitId: entry.habit.id, sortIndex: offset)
        }
        state.updateHabitChallengeOrder(updates)
        blockDaySwipeUntil = Date().addingTimeInterval(0.75)
    }

    private func toggleTaskWithCelebration(_ task: DailyTask) {
        let wasAllDone = allDone
        Task {
            await state.toggleTask(task)
            if !wasAllDone && allDone {
                withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
                    showFireworks = true
                }
                try? await Task.sleep(nanoseconds: 1_650_000_000)
                withAnimation(.easeOut(duration: 0.28)) {
                    showFireworks = false
                }
            }
        }
    }

    private var daySwipeGesture: some Gesture {
        DragGesture(minimumDistance: 44)
            .onEnded { value in
                let horizontal = value.translation.width
                let vertical = value.translation.height
                guard Date() >= blockDaySwipeUntil else { return }
                guard abs(horizontal) > abs(vertical), abs(horizontal) > 54 else { return }
                shiftSelectedDate(by: horizontal < 0 ? 7 : -7)
            }
    }

    private func shiftSelectedDate(by days: Int) {
        let calendar = Calendar.current
        if let nextDate = calendar.date(byAdding: .day, value: days, to: selectedDate) {
            selectedDate = calendar.startOfDay(for: nextDate)
        }
    }

    private var todayProgressRingColor: Color {
        if dailyProgress >= 1 { return LevelUpColor.sage }
        if dailyProgress > 0 { return LevelUpColor.gold }
        let hour = Calendar.current.component(.hour, from: Date())
        if hour >= 18 { return LevelUpColor.destructive }
        return LevelUpColor.gold
    }

    private func moveTaskToTomorrow(_ task: DailyTask) {
        let calendar = Calendar.current
        let baseDate = task.plannedFor ?? selectedDate
        guard let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: baseDate)) else { return }
        var updated = task
        updated.plannedFor = hasSpecificTaskTime(baseDate) ? dateByApplyingTaskTime(from: baseDate, to: tomorrow) : tomorrow
        updated.completed = false
        updated.completedAt = nil
        Task {
            await state.updateTask(updated)
        }
    }

    private func taskFallbackIndex(_ task: DailyTask) -> Int {
        state.tasks.firstIndex(where: { $0.id == task.id }) ?? Int.max
    }

    private func taskTimelineSort(_ task: DailyTask) -> Int {
        if let sortIndex = task.sortIndex {
            if hasSpecificTaskTime(task.plannedFor) == false, sortIndex < untimedTaskSortBase {
                return untimedTaskSortBase + taskFallbackIndex(task)
            }
            return sortIndex
        }
        if let plannedFor = task.plannedFor, hasSpecificTaskTime(plannedFor) {
            return minutesSinceMidnight(from: plannedFor)
        }
        return untimedTaskSortBase + taskFallbackIndex(task)
    }

    private var untimedTaskSortBase: Int {
        state.morningRoutineTimeMinutes + 1
    }

    private func canManuallyMove(_ task: DailyTask) -> Bool {
        true
    }

    private func persistTaskOrder(_ orderedTasks: [DailyTask]) {
        state.reorderTasks(orderedTasks, for: selectedDate)
        blockDaySwipeUntil = Date().addingTimeInterval(0.75)
    }

    private func timelineRowHeight(for entry: HomeTimelineEntry) -> CGFloat {
        switch entry {
        case .routine:
            return homeRoutineRowHeight
        case .task:
            return 60
        case .empty:
            return 88
        }
    }

    private func timelineSpacing(after index: Int, in entries: [HomeTimelineEntry]) -> CGFloat {
        guard index < entries.count - 1 else { return 0 }

        if entries[index].isTask && entries[index + 1].isTask {
            return homeTaskSpacing
        }

        if entries[index + 1].isEveningRoutine {
            return homeEveningRoutineTopSpacing
        }

        if entries[index].isRoutine && entries[index + 1].isRoutine {
            return homeRoutineRoutineSpacing
        }

        return homeRoutineTaskSpacing
    }

    private func timelineConnectorTopOffset(for entries: [HomeTimelineEntry]) -> CGFloat {
        guard let first = entries.first else { return 0 }
        return timelineRowHeight(for: first) / 2
    }

    private func timelineConnectorHeight(for entries: [HomeTimelineEntry]) -> CGFloat {
        guard entries.count > 1,
              let first = entries.first,
              let last = entries.last else { return 0 }

        let rowHeights = entries.map(timelineRowHeight(for:))
        let spacingTotal = entries.indices.dropLast().reduce(CGFloat(0)) { total, index in
            total + timelineSpacing(after: index, in: entries)
        }
        let totalHeight = rowHeights.reduce(CGFloat(0), +) + spacingTotal
        return max(0, totalHeight - (timelineRowHeight(for: first) / 2) - (timelineRowHeight(for: last) / 2))
    }

    @ViewBuilder
    private func timelineMarker(for entry: HomeTimelineEntry) -> some View {
        switch entry {
        case .routine(let kind):
            if let timeText = fallbackTimelineTime(for: .routine(kind)) {
                TimelineTimeBadge(text: timeText)
            } else {
                Circle()
                    .fill(LevelUpColor.glassText.opacity(0.95))
                    .frame(width: 14, height: 14)
            }
        case .task(let task):
            if let timeText = taskTimeRangeText(start: task.plannedFor, end: task.endTime) {
                TimelineTimeBadge(text: timeText)
            } else {
                Circle()
                    .fill(LevelUpColor.glassText.opacity(0.95))
                    .frame(width: 14, height: 14)
            }
        case .empty:
            Color.clear.frame(width: 14, height: 14)
        }
    }

    private func fallbackTimelineTime(for entry: HomeTimelineEntry) -> String? {
        switch entry {
        case .routine(.morning):
            return routineTimeText(sortedMorningHabits, fallbackMinutes: state.morningRoutineTimeMinutes)
        case .routine(.custom):
            return routineTimeText(sortedCustomHabits, fallbackMinutes: state.customRoutineTimeMinutes)
        case .routine(.evening):
            return routineTimeText(sortedEveningHabits, fallbackMinutes: state.eveningRoutineTimeMinutes)
        case .task(let task):
            return taskTimeRangeText(start: task.plannedFor, end: task.endTime)
        case .empty:
            return nil
        }
    }

    @ViewBuilder
    private func timelineContent(for entry: HomeTimelineEntry) -> some View {
        switch entry {
        case .routine(.morning):
            MorningRoutineSection(
                title: state.morningRoutineTitle,
                tintHex: state.morningRoutineTintHex == 0xD69B32 ? nil : state.morningRoutineTintHex,
                emptyTitle: "Create morning routine",
                emptySubtitle: "Choose a few habits to repeat daily.",
                emptyIcon: "sun.max",
                addAccessibilityLabel: "Add morning habit",
                habits: sortedMorningHabits,
                selectedDate: selectedDate,
                onToggle: { state.toggleMorningHabit($0, on: selectedDate) },
                onEdit: { editingMorningHabit = $0 },
                onDelete: { state.deleteMorningHabit($0) },
                onEditRoutine: { editingRoutineKind = .morning },
                onDeleteRoutine: { state.hideMorningRoutine() },
                onAdd: { isShowingAddMorningHabit = true },
                draggedHabitId: $draggedMorningHabitId,
                onReorder: state.reorderMorningHabits
            )
            .onDrag {
                LevelUpHaptics.tapIfEnabled()
                let entryId = HomeTimelineEntry.routine(.morning).id
                draggedTimelineEntryId = entryId
                blockDaySwipeUntil = Date().addingTimeInterval(0.75)
                return NSItemProvider(object: entryId as NSString)
            }
        case .routine(.custom):
            MorningRoutineSection(
                title: state.customRoutineTitle,
                tintHex: state.customRoutineTintHex,
                emptyTitle: "Create routine",
                emptySubtitle: "Choose habits to repeat.",
                emptyIcon: "sparkles",
                addAccessibilityLabel: "Add routine habit",
                habits: sortedCustomHabits,
                selectedDate: selectedDate,
                onToggle: { state.toggleCustomHabit($0, on: selectedDate) },
                onEdit: { editingCustomHabit = $0 },
                onDelete: { state.deleteCustomHabit($0) },
                onEditRoutine: { editingRoutineKind = .custom },
                onDeleteRoutine: { state.hideCustomRoutine() },
                onAdd: { isShowingAddCustomHabit = true },
                draggedHabitId: $draggedCustomHabitId,
                onReorder: state.reorderCustomHabits
            )
            .onDrag {
                LevelUpHaptics.tapIfEnabled()
                let entryId = HomeTimelineEntry.routine(.custom).id
                draggedTimelineEntryId = entryId
                blockDaySwipeUntil = Date().addingTimeInterval(0.75)
                return NSItemProvider(object: entryId as NSString)
            }
        case .routine(.evening):
            MorningRoutineSection(
                title: state.eveningRoutineTitle,
                tintHex: state.eveningRoutineTintHex,
                emptyTitle: "Create evening routine",
                emptySubtitle: "Choose habits to close the day well.",
                emptyIcon: "moon.stars",
                addAccessibilityLabel: "Add evening habit",
                habits: sortedEveningHabits,
                selectedDate: selectedDate,
                onToggle: { state.toggleEveningHabit($0, on: selectedDate) },
                onEdit: { editingEveningHabit = $0 },
                onDelete: { state.deleteEveningHabit($0) },
                onEditRoutine: { editingRoutineKind = .evening },
                onDeleteRoutine: { state.hideEveningRoutine() },
                onAdd: { isShowingAddEveningHabit = true },
                draggedHabitId: $draggedEveningHabitId,
                onReorder: state.reorderEveningHabits
            )
            .onDrag {
                LevelUpHaptics.tapIfEnabled()
                let entryId = HomeTimelineEntry.routine(.evening).id
                draggedTimelineEntryId = entryId
                blockDaySwipeUntil = Date().addingTimeInterval(0.75)
                return NSItemProvider(object: entryId as NSString)
            }
        case .task(let task):
            TaskGlassCard(
                task: task,
                onComplete: { toggleTaskWithCelebration(task) },
                onUncomplete: { toggleTaskWithCelebration(task) },
                onToggle: { toggleTaskWithCelebration(task) },
                onEdit: {
                    editingTask = task
                    blockDaySwipeUntil = Date().addingTimeInterval(0.6)
                },
                onDelete: {
                    Task { await state.deleteTask(task) }
                    blockDaySwipeUntil = Date().addingTimeInterval(0.6)
                },
                onMoveToTomorrow: {
                    moveTaskToTomorrow(task)
                    blockDaySwipeUntil = Date().addingTimeInterval(0.6)
                },
                onSwipeActivity: {
                    blockDaySwipeUntil = Date().addingTimeInterval(0.6)
                }
            )
            .onDrag {
                LevelUpHaptics.tapIfEnabled()
                let entryId = HomeTimelineEntry.task(task).id
                draggedTimelineEntryId = entryId
                blockDaySwipeUntil = Date().addingTimeInterval(0.75)
                return NSItemProvider(object: entryId as NSString)
            }
        case .empty:
            EmptyGlassState(
                icon: "flag",
                title: "No tasks yet",
                subtitle: "Create your first goal and Lucy will prepare your first step.",
                colorScheme: .lightOnGlass
            )
        }
    }

    private func persistTaskTimelineOrder(draggedEntryId: String, targetEntryId: String) {
        guard targetEntryId != draggedEntryId else { return }
        var entries = timelineEntries.filter { $0.id != HomeTimelineEntry.empty.id }
        guard let sourceIndex = entries.firstIndex(where: { $0.id == draggedEntryId }),
              let targetIndex = entries.firstIndex(where: { $0.id == targetEntryId }) else { return }

        let moved = entries.remove(at: sourceIndex)
        entries.insert(moved, at: max(0, min(targetIndex, entries.count)))
        updateMovedRoutineIfNeeded(moved, in: entries)
        state.updateTaskTimelineOrder(taskSortUpdates(from: entries), for: selectedDate)
        blockDaySwipeUntil = Date().addingTimeInterval(0.75)
    }

    private func updateMovedRoutineIfNeeded(_ moved: HomeTimelineEntry, in entries: [HomeTimelineEntry]) {
        guard case .routine(let kind) = moved,
              let index = entries.firstIndex(of: moved) else { return }

        let previousSort = index > 0 ? timelineSortValue(for: entries[index - 1]) : nil
        let nextSort = index < entries.count - 1 ? timelineSortValue(for: entries[index + 1]) : nil
        let proposedSort: Int
        switch (previousSort, nextSort) {
        case let (previous?, next?):
            proposedSort = previous == next ? previous + 1 : (previous + next) / 2
        case let (previous?, nil):
            proposedSort = previous + 60
        case let (nil, next?):
            proposedSort = next - 60
        case (nil, nil):
            proposedSort = routineSort(kind)
        }

        updateRoutine(kind, timeMinutes: max(0, min(23 * 60 + 59, proposedSort)))
    }

    private func timelineSortValue(for entry: HomeTimelineEntry) -> Int {
        switch entry {
        case .routine(let kind):
            return routineSort(kind)
        case .task(let task):
            return taskTimelineSort(task)
        case .empty:
            return 0
        }
    }

    private func updateRoutine(_ kind: HomeRoutineKind, timeMinutes: Int) {
        switch kind {
        case .morning:
            state.showMorningRoutine(title: state.morningRoutineTitle, timeMinutesAfterMidnight: timeMinutes)
        case .custom:
            state.showCustomRoutine(title: state.customRoutineTitle, timeMinutesAfterMidnight: timeMinutes)
        case .evening:
            state.showEveningRoutine(title: state.eveningRoutineTitle, timeMinutesAfterMidnight: timeMinutes)
        }
    }

    private func taskSortUpdates(from entries: [HomeTimelineEntry]) -> [(taskId: String, sortIndex: Int)] {
        var updates: [(taskId: String, sortIndex: Int)] = []
        var index = 0
        while index < entries.count {
            guard let firstTask = entries[index].task, canManuallyMove(firstTask) else {
                index += 1
                continue
            }

            let start = index
            while index < entries.count, let task = entries[index].task, canManuallyMove(task) {
                index += 1
            }

            let taskEntries = Array(entries[start..<index])
            let lowerBound = previousRoutineSort(before: start, in: entries) ?? -20_000
            let upperBound = nextRoutineSort(after: index, in: entries) ?? 20_000
            let step = max(1, (upperBound - lowerBound) / (taskEntries.count + 1))

            for (offset, entry) in taskEntries.enumerated() {
                if let task = entry.task {
                    updates.append((task.id, lowerBound + step * (offset + 1)))
                }
            }
        }
        return updates
    }

    private func previousRoutineSort(before index: Int, in entries: [HomeTimelineEntry]) -> Int? {
        guard index > 0 else { return nil }
        return entries[..<index].reversed().compactMap(routineSort(for:)).first
    }

    private func nextRoutineSort(after index: Int, in entries: [HomeTimelineEntry]) -> Int? {
        guard index < entries.count else { return nil }
        return entries[index...].compactMap(routineSort(for:)).first
    }

    private func routineSort(for entry: HomeTimelineEntry) -> Int? {
        if case .routine(let kind) = entry {
            return routineSort(kind)
        }
        return nil
    }

    private var displayName: String {
        levelUpResolvedFirstName(userName: state.user.name, accountName: state.authSession?.displayName)
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good morning" }
        if hour < 18 { return "Good afternoon" }
        return "Good evening"
    }

    private var dailyProgress: Double {
        guard !selectedTasks.isEmpty else { return 0 }
        return Double(selectedCompletedCount) / Double(selectedTasks.count)
    }

    private var allDone: Bool {
        !selectedTasks.isEmpty && selectedCompletedCount == selectedTasks.count
    }

    private var todayMessage: String {
        if selectedTasks.isEmpty { return L("Create a goal to unlock daily tasks") }
        if selectedCompletedCount == 0 { return L("You can do this.\nKeep going!") }
        if selectedCompletedCount >= selectedTasks.count { return L("You're on fire 🔥 \nKeep going") }
        return L("Nice work, \nkeep going! 🚀")
    }

    private var taskSectionTitle: String {
        selectedDateTitle(suffixKey: "Tasks")
    }

    private var progressSectionTitle: String {
        selectedDateTitle(suffixKey: "Progress")
    }

    private func selectedDateTitle(suffixKey: String) -> String {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let suffix = L(suffixKey)
        if calendar.isDate(selectedDate, inSameDayAs: today) { return L("Today's %@", suffix) }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: today),
           calendar.isDate(selectedDate, inSameDayAs: yesterday) {
            return L("Yesterday's %@", suffix)
        }
        if let tomorrow = calendar.date(byAdding: .day, value: 1, to: today),
           calendar.isDate(selectedDate, inSameDayAs: tomorrow) {
            return L("Tomorrow's %@", suffix)
        }
        return L("%@'s %@", weekdayName(for: selectedDate), suffix)
    }

    private func weekdayName(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: LevelUpLanguage.current.localeIdentifier)
        formatter.dateFormat = "EEEE"
        return formatter.string(from: date)
    }

    private func showSixtySixChallengeCompletionIfNeeded() {
        guard habitChallengeCompletedDays >= 66, didSeeSixtySixChallengeCompletion == false else { return }
        didSeeSixtySixChallengeCompletion = true
        isShowingSixtySixChallengeComplete = true
    }

    private func tasks(for date: Date) -> [DailyTask] {
        let selected = Calendar.current.startOfDay(for: date)
        return state.tasks.filter { task in
            guard let plannedFor = task.plannedFor else {
                return Calendar.current.isDateInToday(selected)
            }
            return Calendar.current.isDate(plannedFor, inSameDayAs: selected)
        }
    }
}


private func hasSpecificTaskTime(_ date: Date?) -> Bool {
    guard let date else { return false }
    let components = Calendar.current.dateComponents([.hour, .minute], from: date)
    return (components.hour ?? 0) != 0 || (components.minute ?? 0) != 0
}

private func dateByApplyingTaskTime(from timeSource: Date, to day: Date) -> Date {
    let calendar = Calendar.current
    let time = calendar.dateComponents([.hour, .minute], from: timeSource)
    var dayComponents = calendar.dateComponents([.year, .month, .day], from: day)
    dayComponents.hour = time.hour
    dayComponents.minute = time.minute
    return calendar.date(from: dayComponents) ?? day
}

private func taskTimeText(_ date: Date?) -> String? {
    guard hasSpecificTaskTime(date), let date else { return nil }
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.dateFormat = "H:mm"
    return formatter.string(from: date)
}

private func taskTimeRangeText(start: Date?, end: Date?) -> String? {
    guard let startText = taskTimeText(start) else { return nil }
    guard let endText = taskTimeText(end) else { return startText }
    return "\(startText)-\(endText)"
}

private func minutesSinceMidnight(from date: Date) -> Int {
    let components = Calendar.current.dateComponents([.hour, .minute], from: date)
    return (components.hour ?? 0) * 60 + (components.minute ?? 0)
}


private struct EditDailyTaskSheet: View {
    private static let noGoalSelection = "__no_goal__"
    private let isTaskEndTimeUIVisible = false

    let task: DailyTask
    let goals: [Goal]
    let lifeAreas: [String]
    let onSave: (DailyTask) -> Void
    let onCancel: () -> Void

    @State private var title: String
    @State private var subtitle: String
    @State private var hasTaskTime: Bool
    @State private var taskTime: Date
    @State private var hasTaskEndTime: Bool
    @State private var taskEndTime: Date
    @State private var selectedCategory: String
    @State private var selectedTintHex: Int?
    @State private var selectedGoalId: String

    init(task: DailyTask, goals: [Goal], lifeAreas: [String], onSave: @escaping (DailyTask) -> Void, onCancel: @escaping () -> Void) {
        self.task = task
        self.goals = goals
        self.lifeAreas = lifeAreas
        self.onSave = onSave
        self.onCancel = onCancel
        _title = State(initialValue: task.title)
        _subtitle = State(initialValue: task.subtitle)
        _hasTaskTime = State(initialValue: hasSpecificTaskTime(task.plannedFor))
        _taskTime = State(initialValue: task.plannedFor ?? Date())
        _hasTaskEndTime = State(initialValue: hasSpecificTaskTime(task.endTime))
        _taskEndTime = State(initialValue: task.endTime ?? task.plannedFor ?? Date())
        _selectedCategory = State(initialValue: task.category)
        _selectedTintHex = State(initialValue: task.tintHex)
        _selectedGoalId = State(initialValue: task.goalId ?? Self.noGoalSelection)
    }

    private var availableLifeAreas: [String] {
        uniqueLifeAreas(lifeAreas + ["Health", "Finance", "Personal", "Career", "Relationships"] + goals.map(\.category) + [task.category])
    }

    private func uniqueLifeAreas(_ values: [String]) -> [String] {
        var seen: [String] = []
        for value in values {
            let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
            guard trimmed.isEmpty == false else { continue }
            if seen.contains(where: { $0.caseInsensitiveCompare(trimmed) == .orderedSame }) == false {
                seen.append(trimmed)
            }
        }
        return seen
    }

    private var goalsForSelectedCategory: [Goal] {
        goals.filter { $0.category.caseInsensitiveCompare(selectedCategory) == .orderedSame }
    }

    var body: some View {
        ZStack(alignment: .top) {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Text(L("Edit task"))
                        .font(LevelUpFont.heading4())
                        .foregroundStyle(LevelUpColor.ink)
                    Spacer()
                    Button(action: onCancel) {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink)
                            .frame(width: 42, height: 42)
                            .background(.white.opacity(0.28), in: Circle())
                    }
                    .buttonStyle(.plain)
                }
                .offset(y: -50)

                VStack(alignment: .leading, spacing: 12) {
                    TextField(L("Task title"), text: $title)
                        .font(LevelUpFont.body1())
                        .textInputAutocapitalization(.sentences)
                        .padding(14)
                        .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
/*
                    TextField(L("Description"), text: $subtitle)
                        .font(LevelUpFont.body1())
                        .textInputAutocapitalization(.sentences)
                        .padding(14)
                        .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
*/
                    VStack(alignment: .leading, spacing: 8) {
                        Text(L("Life area"))
                            .font(LevelUpFont.eyebrow())
                            .tracking(1.3)
                            .foregroundStyle(LevelUpColor.muted)
                        Picker(L("Life area"), selection: $selectedCategory) {
                            ForEach(availableLifeAreas, id: \.self) { area in
                                Text(area)
                                    .foregroundStyle(LevelUpColor.ink)
                                    .tag(area)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(LevelUpColor.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text(L("Goal"))
                            .font(LevelUpFont.eyebrow())
                            .tracking(1.3)
                            .foregroundStyle(LevelUpColor.muted)
                        Picker(L("Goal"), selection: $selectedGoalId) {
                            Text(L("No goal"))
                                .foregroundStyle(LevelUpColor.ink)
                                .tag(Self.noGoalSelection)
                            ForEach(goalsForSelectedCategory) { goal in
                                Text(goal.title)
                                    .foregroundStyle(LevelUpColor.ink)
                                    .tag(goal.id)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(LevelUpColor.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .onChange(of: selectedCategory) { _, _ in
                        if selectedGoalId != Self.noGoalSelection,
                           goalsForSelectedCategory.contains(where: { $0.id == selectedGoalId }) == false {
                            selectedGoalId = Self.noGoalSelection
                        }
                    }

                    Toggle("Set specific time", isOn: $hasTaskTime)
                        .font(LevelUpFont.body1Emphasized())
                        .foregroundStyle(LevelUpColor.ink)
                        .tint(LevelUpColor.ink)

                    if hasTaskTime {
                        DatePicker(L("Task start"), selection: $taskTime, displayedComponents: .hourAndMinute)
                            .font(LevelUpFont.body1())
                            .foregroundStyle(LevelUpColor.ink)
                            .tint(LevelUpColor.ink)

                        if isTaskEndTimeUIVisible {
                            Toggle("Set end time", isOn: $hasTaskEndTime)
                                .font(LevelUpFont.body1Emphasized())
                                .foregroundStyle(LevelUpColor.ink)
                                .tint(LevelUpColor.ink)

                            if hasTaskEndTime {
                                DatePicker(L("Task end"), selection: $taskEndTime, displayedComponents: .hourAndMinute)
                                    .font(LevelUpFont.body1())
                                    .foregroundStyle(LevelUpColor.ink)
                                    .tint(LevelUpColor.ink)
                            }
                        }
                    }

                    Text(L("Task color"))
                        .font(LevelUpFont.eyebrow())
                        .tracking(1.3)
                        .foregroundStyle(LevelUpColor.muted)

                    LazyVGrid(columns: levelUpCardColorGridColumns, spacing: levelUpCardColorGridSpacing) {
                        ForEach(levelUpCardColorOptions) { option in
                            Button {
                                selectedTintHex = option.hex
                            } label: {
                                Circle()
                                    .fill(option.color.opacity(option.hex == nil ? 0.58 : 0.86))
                                    .frame(width: levelUpCardColorSwatchSize, height: levelUpCardColorSwatchSize)
                                    .overlay(
                                        Circle()
                                            .stroke(.white.opacity(isTintSelected(option.hex, selectedTintHex) ? 0.96 : 0.32), lineWidth: isTintSelected(option.hex, selectedTintHex) ? 3 : 1)
                                    )
                                    .overlay {
                                        if isTintSelected(option.hex, selectedTintHex) {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 14, weight: .bold))
                                                .foregroundStyle(isLightTint(option.hex) ? LevelUpColor.ink : .white)
                                        }
                                    }
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(option.name)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                }
                .offset(y: -50)

                Button {
                    var updated = task
                    let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
                    let cleanSubtitle = subtitle.trimmingCharacters(in: .whitespacesAndNewlines)
                    updated.title = cleanTitle.isEmpty ? task.title : cleanTitle
                    updated.subtitle = cleanSubtitle
                    updated.category = selectedCategory
                    if let plannedFor = updated.plannedFor {
                        let day = Calendar.current.startOfDay(for: plannedFor)
                        updated.plannedFor = hasTaskTime ? dateByApplyingTaskTime(from: taskTime, to: day) : day
                    }
                    if let dueDate = updated.dueDate {
                        let day = Calendar.current.startOfDay(for: dueDate)
                        updated.dueDate = hasTaskTime ? dateByApplyingTaskTime(from: taskTime, to: day) : day
                    }
                    if hasTaskTime && hasTaskEndTime && isTaskEndTimeUIVisible {
                        let sourceDay = updated.plannedFor ?? updated.dueDate ?? task.plannedFor ?? Date()
                        let day = Calendar.current.startOfDay(for: sourceDay)
                        updated.endTime = dateByApplyingTaskTime(from: taskEndTime, to: day)
                    } else {
                        updated.endTime = nil
                    }
                    if hasTaskTime {
                        updated.sortIndex = nil
                    }
                    updated.tintHex = selectedTintHex
                    if selectedGoalId == Self.noGoalSelection {
                        updated.goalId = nil
                    } else {
                        updated.goalId = selectedGoalId
                        if let goal = goals.first(where: { $0.id == selectedGoalId }) {
                            updated.category = goal.category
                        }
                    }
                    onSave(updated)
                } label: {
                    Text(L("Save task"))
                        .font(LevelUpFont.bodyStrong())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(LevelUpColor.ink, in: Capsule(style: .continuous))
                }
                .buttonStyle(.plain)
                }
                .padding(22)
                .padding(.top, 185)
                .padding(.bottom, 20)
            }
        }
    }
}


private struct MorningHabitIconOption: Identifiable {
    let id: String
    let iconName: String
    let title: String
}

private let morningHabitIconOptions: [MorningHabitIconOption] = [
    MorningHabitIconOption(id: "water", iconName: "drop", title: "Hydrate"),
    MorningHabitIconOption(id: "sun", iconName: "sun.max", title: "Sunlight"),
    MorningHabitIconOption(id: "move", iconName: "figure.walk", title: "Move"),
    MorningHabitIconOption(id: "run", iconName: "figure.run", title: "Run"),
    MorningHabitIconOption(id: "strength", iconName: "dumbbell", title: "Strength"),
    MorningHabitIconOption(id: "mind", iconName: "brain.head.profile", title: "Mindful"),
    MorningHabitIconOption(id: "breathe", iconName: "wind", title: "Breathe"),
    MorningHabitIconOption(id: "journal", iconName: "book", title: "Journal"),
    MorningHabitIconOption(id: "plan", iconName: "checklist", title: "Plan"),
    MorningHabitIconOption(id: "stretch", iconName: "figure.flexibility", title: "Stretch"),
    MorningHabitIconOption(id: "tea", iconName: "person.2", title: "Social"),
    MorningHabitIconOption(id: "coffee", iconName: "cup.and.saucer", title: "Coffee"),
    MorningHabitIconOption(id: "meds", iconName: "pills", title: "Vitamins"),
    MorningHabitIconOption(id: "sleep", iconName: "bed.double", title: "Sleep"),
    MorningHabitIconOption(id: "moon", iconName: "moon.stars", title: "Rest"),
    MorningHabitIconOption(id: "read", iconName: "text.book.closed", title: "Read"),
    MorningHabitIconOption(id: "gratitude", iconName: "heart", title: "Gratitude"),
    MorningHabitIconOption(id: "prayer", iconName: "hands.sparkles", title: "Reflect"),
    MorningHabitIconOption(id: "clean", iconName: "sparkles", title: "Reset"),
    MorningHabitIconOption(id: "walk", iconName: "laptopcomputer", title: "Notebook"),
    MorningHabitIconOption(id: "food", iconName: "fork.knife", title: "Meal"),
    MorningHabitIconOption(id: "money", iconName: "dollarsign.circle", title: "Budget"),
    MorningHabitIconOption(id: "stocks", iconName: "chart.line.uptrend.xyaxis", title: "Stocks"),
    MorningHabitIconOption(id: "work", iconName: "briefcase", title: "Work"),
    MorningHabitIconOption(id: "phone", iconName: "iphone.slash", title: "No phone"),
    MorningHabitIconOption(id: "music", iconName: "music.note", title: "Music"),
    MorningHabitIconOption(id: "home", iconName: "house", title: "Home"),
    MorningHabitIconOption(id: "check", iconName: "checkmark", title: "Done"),
    MorningHabitIconOption(id: "flame", iconName: "flame", title: "Energy"),
    MorningHabitIconOption(id: "alarm", iconName: "alarm", title: "Wake up"),
    MorningHabitIconOption(id: "target", iconName: "scope", title: "Focus"),
    MorningHabitIconOption(id: "leaf", iconName: "leaf", title: "Nature"),
    MorningHabitIconOption(id: "shower", iconName: "shower", title: "Shower"),
    MorningHabitIconOption(id: "bike", iconName: "bicycle", title: "Cycle"),
    MorningHabitIconOption(id: "shopping", iconName: "cart", title: "Shopping"),
    MorningHabitIconOption(id: "creative", iconName: "globe.europe.africa", title: "World")
]

private struct RoutineTimelineColumn: View {
    private let routineHeight: CGFloat = 52
    private let taskHeight: CGFloat = 88
    private let emptyTaskHeight: CGFloat = 88
    private let rowSpacing: CGFloat = 2
    private let smallDotRadius: CGFloat = 7
    private let timeBadgeRadius: CGFloat = 20

    let morningTime: String?
    let customTime: String?
    let eveningTime: String?
    let tasks: [DailyTask]

    var body: some View {
        let entries = tasks.map { task in
            TimelineTaskEntry(id: task.id, timeText: taskTimeText(task.plannedFor))
        }

        VStack(spacing: 0) {
            let hasTopRoutine = morningTime != nil || customTime != nil

            if let morningTime {
                Spacer().frame(height: (routineHeight - timeBadgeRadius * 2) / 2)
                TimelineTimeBadge(text: morningTime)
            }

            if let customTime {
                if hasTopRoutine {
                    timelineLine(height: lineHeight(from: timeBadgeRadius, to: timeBadgeRadius, centerDistance: routineHeight + rowSpacing))
                } else {
                    Spacer().frame(height: (routineHeight - timeBadgeRadius * 2) / 2)
                }
                TimelineTimeBadge(text: customTime)
            }

            if entries.isEmpty {
                if hasTopRoutine && eveningTime != nil {
                    timelineLine(height: lineHeight(from: timeBadgeRadius, to: timeBadgeRadius, centerDistance: emptyStateToEveningCenterDistance))
                } else if morningTime == nil && eveningTime != nil {
                    Spacer().frame(height: emptyStateToEveningTopOffset)
                }
            } else {
                ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                    if index == 0 {
                        if hasTopRoutine {
                            timelineLine(height: lineHeight(from: timeBadgeRadius, to: entry.radius, centerDistance: firstTaskCenterDistance))
                        } else {
                            Spacer().frame(height: firstTaskTopOffset(for: entry.radius))
                        }
                    } else {
                        timelineLine(height: lineHeight(from: entries[index - 1].radius, to: entry.radius, centerDistance: taskCenterDistance))
                    }
                    TimelineTaskMarker(entry: entry)
                }
                if eveningTime != nil {
                    timelineLine(height: lineHeight(from: entries.last?.radius ?? smallDotRadius, to: timeBadgeRadius, centerDistance: lastTaskToEveningCenterDistance))
                }
            }

            if let eveningTime {
                TimelineTimeBadge(text: eveningTime)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var firstTaskCenterDistance: CGFloat {
        (routineHeight / 2) + rowSpacing + (taskHeight / 2)
    }

    private var taskCenterDistance: CGFloat {
        taskHeight + rowSpacing
    }

    private var lastTaskToEveningCenterDistance: CGFloat {
        (taskHeight / 2) + rowSpacing + (routineHeight / 2)
    }

    private var emptyStateToEveningCenterDistance: CGFloat {
        (routineHeight / 2) + rowSpacing + emptyTaskHeight + rowSpacing + (routineHeight / 2)
    }

    private var emptyStateToEveningTopOffset: CGFloat {
        emptyTaskHeight + rowSpacing + (routineHeight / 2) - timeBadgeRadius
    }

    private func firstTaskTopOffset(for radius: CGFloat) -> CGFloat {
        (taskHeight / 2) - radius
    }

    private func lineHeight(from previousRadius: CGFloat, to nextRadius: CGFloat, centerDistance: CGFloat) -> CGFloat {
        max(0, centerDistance - previousRadius - nextRadius)
    }

    private func timelineLine(height: CGFloat) -> some View {
        Rectangle()
            .fill(LevelUpColor.glassText.opacity(0.80))
            .frame(width: 2, height: height)
    }
}

private struct TimelineTaskEntry: Identifiable {
    let id: String
    let timeText: String?

    var radius: CGFloat {
        timeText == nil ? 7 : 20
    }
}

private struct TimelineTaskMarker: View {
    let entry: TimelineTaskEntry

    var body: some View {
        if let timeText = entry.timeText {
            TimelineTimeBadge(text: timeText)
        } else {
            Circle()
                .fill(LevelUpColor.glassText.opacity(0.95))
                .frame(width: 14, height: 14)
        }
    }
}

private struct TimelineTimeBadge: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(.white)
            .minimumScaleFactor(0.78)
            .lineLimit(1)
            .frame(width: 40, height: 40)
            .background(LevelUpColor.ink, in: Circle())
    }
}

private struct RoutineCardHeightPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

private struct MorningRoutineSection: View {
    let title: String
    let tintHex: Int?
    let emptyTitle: String
    let emptySubtitle: String
    let emptyIcon: String
    let addAccessibilityLabel: String
    let habits: [MorningHabit]
    let selectedDate: Date
    let onToggle: (MorningHabit) -> Void
    let onEdit: (MorningHabit) -> Void
    let onDelete: (MorningHabit) -> Void
    let onEditRoutine: () -> Void
    let onDeleteRoutine: () -> Void
    let onAdd: () -> Void
    @Binding var draggedHabitId: String?
    let onReorder: ([MorningHabit]) -> Void
    @State private var dragOffset: CGFloat = 0
    @State private var isShowingActions = false
    @State private var routineCardHeight: CGFloat = 0

    var body: some View {
        ZStack(alignment: .trailing) {
            HStack(spacing: 0) {
                routineActionButton(systemName: "pencil", background: .white.opacity(0.72), foreground: LevelUpColor.ink.opacity(0.86), accessibility: "Edit routine") {
                    closeActions()
                    onEditRoutine()
                }

                routineActionButton(systemName: "trash", background: LevelUpColor.destructive.opacity(0.88), foreground: LevelUpColor.glassText, accessibility: "Delete routine") {
                    closeActions()
                    onDeleteRoutine()
                }
            }
            .opacity(isShowingActions || dragOffset < -10 ? 1 : 0)
            .frame(height: measuredRoutineHeight)

            routineCard
                .offset(x: dragOffset)
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .onPreferenceChange(RoutineCardHeightPreferenceKey.self) { height in
            guard height > 0 else { return }
            routineCardHeight = height
        }
        .highPriorityGesture(
            DragGesture(minimumDistance: 18)
                .onChanged { value in
                    let horizontal = value.translation.width
                    let vertical = value.translation.height
                    guard abs(horizontal) > abs(vertical) else { return }
                    if horizontal < 0 {
                        dragOffset = max(horizontal, -88)
                        isShowingActions = true
                    } else if isShowingActions {
                        dragOffset = min(horizontal - 88, 0)
                    }
                }
                .onEnded { value in
                    let horizontal = value.translation.width
                    withAnimation(.spring(response: 0.24, dampingFraction: 0.86)) {
                        if horizontal < -54 {
                            dragOffset = -88
                            isShowingActions = true
                        } else {
                            closeActions()
                        }
                    }
                }
        )
        .frame(height: measuredRoutineHeight)
    }

    private var routineCard: some View {
        LevelUpFrostedGlassCard(
            cornerRadius: 24,
            contentPadding: 9,
            glassOverlayColor: routineOverlayColor,
            glassOverlayOpacity: routineOverlayOpacity
        ) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    Text(title)
                        .font(LevelUpFont.captionEmphasized())
                        .tracking(0.6)
                        .foregroundStyle(LevelUpColor.glassText)

                    Spacer()

                    if habits.count < 5 {
                        Button(action: onAdd) {
                            Image(systemName: "plus.circle")
                                .font(.system(size: 21, weight: .regular))
                                .foregroundStyle(LevelUpColor.glassText)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(addAccessibilityLabel)
                    }
                }

                if habits.isEmpty {
                    Button(action: onAdd) {
                        HStack(spacing: 10) {
                            Circle()
                                .fill(.white.opacity(0.22))
                                .frame(width: 31, height: 31)
                                .overlay(
                                    Image(systemName: emptyIcon)
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundStyle(LevelUpColor.glassText)
                                )

                            VStack(alignment: .leading, spacing: 1) {
                                Text(emptyTitle)
                                    .font(LevelUpFont.captionEmphasized())
                                    .foregroundStyle(LevelUpColor.glassText)
                                Text(emptySubtitle)
                                    .font(LevelUpFont.tiny())
                                    .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                                    .lineLimit(1)
                            }

                            Spacer()
                        }
                    }
                    .buttonStyle(.plain)
                } else {
                    GeometryReader { proxy in
                        let spacing: CGFloat = 2
                        let habitCount = max(1, min(habits.count, 5))
                        let slotWidth = max(28, (proxy.size.width - spacing * CGFloat(habitCount - 1)) / CGFloat(habitCount))

                        HStack(spacing: spacing) {
                            ForEach(habits) { habit in
                                RoutineHabitSwipeCard(
                                    habit: habit,
                                    isCompleted: habit.completedDayKeys.contains(dayKey(selectedDate)),
                                    onToggle: { onToggle(habit) },
                                    onEdit: { onEdit(habit) },
                                    onDelete: { onDelete(habit) }
                                )
                                .frame(width: slotWidth)
                                .onDrag {
                                    LevelUpHaptics.tapIfEnabled()
                                    draggedHabitId = habit.id
                                    return NSItemProvider(object: habit.id as NSString)
                                }
                                .onDrop(
                                    of: [UTType.text],
                                    delegate: HabitDropDelegate(
                                        targetHabit: habit,
                                        visibleHabits: habits,
                                        draggedHabitId: $draggedHabitId,
                                        onMove: onReorder
                                    )
                                )
                            }
                        }
                        .frame(width: proxy.size.width, alignment: .leading)
                    }
                    .frame(height: 47)
                    .clipped()
                    .animation(.spring(response: 0.22, dampingFraction: 0.86), value: habits.map(\.id).joined(separator: "|"))
                }
            }
        }
        .background(
            GeometryReader { proxy in
                Color.clear.preference(key: RoutineCardHeightPreferenceKey.self, value: proxy.size.height)
            }
        )
    }

    private var routineOverlayColor: Color {
        guard let tintHex, habits.isEmpty == false else { return .white }
        return Color(hex: UInt32(tintHex))
    }

    private var routineOverlayOpacity: CGFloat {
        guard tintHex != nil, habits.isEmpty == false else { return 0.18 }
        return 0.34
    }

    private var measuredRoutineHeight: CGFloat {
        routineCardHeight > 0 ? routineCardHeight : homeRoutineRowHeight
    }

    private func routineActionButton(systemName: String, background: Color, foreground: Color, accessibility: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(foreground)
                .frame(width: 44, height: measuredRoutineHeight)
                .background(background, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibility)
    }

    private func closeActions() {
        dragOffset = 0
        isShowingActions = false
    }
}

private struct HabitDropDelegate: DropDelegate {
    let targetHabit: MorningHabit
    let visibleHabits: [MorningHabit]
    @Binding var draggedHabitId: String?
    let onMove: ([MorningHabit]) -> Void

    func dropEntered(info: DropInfo) {
        guard let draggedHabitId,
              draggedHabitId != targetHabit.id,
              let fromIndex = visibleHabits.firstIndex(where: { $0.id == draggedHabitId }),
              let toIndex = visibleHabits.firstIndex(where: { $0.id == targetHabit.id }) else { return }

        var reordered = visibleHabits
        let moved = reordered.remove(at: fromIndex)
        reordered.insert(moved, at: toIndex)
        withAnimation(.spring(response: 0.22, dampingFraction: 0.84)) {
            onMove(reordered)
        }
    }

    func performDrop(info: DropInfo) -> Bool {
        draggedHabitId = nil
        return true
    }
}

private struct MorningHabitButton: View {
    let habit: MorningHabit
    let isCompleted: Bool
    let onToggle: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        Button(action: onToggle) {
            VStack(spacing: 3) {
                ZStack(alignment: .bottomTrailing) {
                    Circle()
                        .fill(.white.opacity(0.24))
                        .frame(width: 30, height: 30)
                        .overlay(
                            Image(systemName: habit.iconName)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(LevelUpColor.glassText)
                        )
                        .overlay(
                            Circle()
                                .stroke(.white.opacity(0.34), lineWidth: 1)
                        )

                    if isCompleted {
                        Circle()
                            .fill(Color(red: 101 / 255, green: 143 / 255, blue: 88 / 255))
                            .frame(width: 15, height: 15)
                            .overlay(
                                Image(systemName: "checkmark")
                                    .font(.system(size: 8, weight: .bold))
                                    .foregroundStyle(.white)
                            )
                            .offset(x: 2, y: 2)
                    }
                }

                Text(habit.title)
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(LevelUpColor.glassText.opacity(isCompleted ? 1 : 0.82))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(L("Edit"), systemImage: "pencil", action: onEdit)
            Button(L("Delete"), systemImage: "trash", role: .destructive, action: onDelete)
        }
        .accessibilityLabel("Toggle \(habit.title)")
    }
}

private struct RoutineHabitSwipeCard: View {
    let habit: MorningHabit
    let isCompleted: Bool
    let onToggle: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    @State private var dragOffset: CGFloat = 0
    @State private var isShowingActions = false

    var body: some View {
        ZStack(alignment: .trailing) {
            HStack(spacing: 0) {
                actionButton(systemName: "pencil", background: .white.opacity(0.72), foreground: LevelUpColor.ink.opacity(0.86), accessibility: "Edit habit") {
                    closeActions()
                    onEdit()
                }

                actionButton(systemName: "trash", background: LevelUpColor.destructive.opacity(0.88), foreground: LevelUpColor.glassText, accessibility: "Delete habit") {
                    closeActions()
                    onDelete()
                }
            }
            .opacity(isShowingActions || dragOffset < -10 ? 1 : 0)
            .frame(height: 0)

            MorningHabitButton(
                habit: habit,
                isCompleted: isCompleted,
                onToggle: onToggle,
                onEdit: onEdit,
                onDelete: onDelete
            )
            .offset(x: dragOffset)
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .highPriorityGesture(
            DragGesture(minimumDistance: 18)
                .onChanged { value in
                    let horizontal = value.translation.width
                    let vertical = value.translation.height
                    guard abs(horizontal) > abs(vertical) else { return }
                    if horizontal < 0 {
                        dragOffset = max(horizontal, -88)
                        isShowingActions = true
                    } else if isShowingActions {
                        dragOffset = min(horizontal - 88, 0)
                    }
                }
                .onEnded { value in
                    let horizontal = value.translation.width
                    withAnimation(.spring(response: 0.24, dampingFraction: 0.86)) {
                        if horizontal < -54 {
                            dragOffset = -88
                            isShowingActions = true
                        } else {
                            closeActions()
                        }
                    }
                }
        )
    }

    private func actionButton(systemName: String, background: Color, foreground: Color, accessibility: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(foreground)
                .frame(width: 44, height: 52)
                .background(background, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibility)
    }

    private func closeActions() {
        withAnimation(.spring(response: 0.22, dampingFraction: 0.84)) {
            dragOffset = 0
            isShowingActions = false
        }
    }
}

private struct CreateRoutineSheet: View {
    let sheetTitle: String
    let defaultRoutineTitle: String
    let defaultTimeMinutes: Int
    let onSave: (String, String, String, Int) -> Void
    let onCancel: () -> Void

    @State private var routineTitle: String
    @State private var firstHabitTitle = ""
    @State private var selectedIconName = morningHabitIconOptions[0].iconName
    @State private var selectedTime: Date

    init(
        sheetTitle: String,
        defaultRoutineTitle: String,
        defaultTimeMinutes: Int,
        onSave: @escaping (String, String, String, Int) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.sheetTitle = sheetTitle
        self.defaultRoutineTitle = defaultRoutineTitle
        self.defaultTimeMinutes = defaultTimeMinutes
        self.onSave = onSave
        self.onCancel = onCancel
        _routineTitle = State(initialValue: defaultRoutineTitle)
        _selectedTime = State(initialValue: Self.dateForMinutes(defaultTimeMinutes))
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text(sheetTitle)
                        .font(LevelUpFont.heading4())
                        .foregroundStyle(LevelUpColor.ink)
                    Spacer()
                    Button(action: onCancel) {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink)
                            .frame(width: 42, height: 42)
                            .background(.white.opacity(0.28), in: Circle())
                    }
                    .buttonStyle(.plain)
                }

                TextField(L("Routine name"), text: $routineTitle)
                    .font(LevelUpFont.body1())
                    .textInputAutocapitalization(.sentences)
                    .padding(14)
                    .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                TextField(L("First habit (optional)"), text: $firstHabitTitle)
                    .font(LevelUpFont.body1())
                    .textInputAutocapitalization(.sentences)
                    .padding(14)
                    .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                HStack {
                    Text(L("Time"))
                        .font(LevelUpFont.eyebrow())
                        .tracking(1.3)
                        .foregroundStyle(LevelUpColor.muted)
                    Spacer()
                    DatePicker(L("Routine time"), selection: $selectedTime, displayedComponents: .hourAndMinute)
                        .labelsHidden()
                        .tint(LevelUpColor.ink)
                }
                .padding(.horizontal, 4)

                Text(L("Habit icon"))
                    .font(LevelUpFont.eyebrow())
                    .tracking(1.3)
                    .foregroundStyle(LevelUpColor.muted)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 6), spacing: 10) {
                    ForEach(morningHabitIconOptions) { option in
                        Button {
                            selectedIconName = option.iconName
                            if firstHabitTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                firstHabitTitle = option.title
                            }
                        } label: {
                            Circle()
                                .fill(selectedIconName == option.iconName ? LevelUpColor.ink.opacity(0.84) : .white.opacity(0.28))
                                .frame(width: 40, height: 40)
                                .overlay(
                                    Image(systemName: option.iconName)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundStyle(selectedIconName == option.iconName ? .white : LevelUpColor.ink.opacity(0.72))
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(option.title)
                    }
                }

                Button {
                    onSave(routineTitle, firstHabitTitle, selectedIconName, Self.minutes(from: selectedTime))
                } label: {
                    Text(L("Save routine"))
                        .font(LevelUpFont.bodyStrong())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(.black, in: Capsule(style: .continuous))
                }
                .padding(.top, 12)
                .buttonStyle(.plain)
                .disabled(routineTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .opacity(routineTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
            }
            .padding(.horizontal, 22)
            .padding(.top, 148)
            .padding(.bottom, 142)
            .frame(maxHeight: .infinity, alignment: .top)
        }
    }

    private static func dateForMinutes(_ minutes: Int) -> Date {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: Date())
        return calendar.date(byAdding: .minute, value: minutes, to: start) ?? Date()
    }

    private static func minutes(from date: Date) -> Int {
        let calendar = Calendar.current
        return calendar.component(.hour, from: date) * 60 + calendar.component(.minute, from: date)
    }
}

private struct EditRoutineSheet: View {
    let sheetTitle: String
    let routineTitle: String
    let timeMinutes: Int
    let tintHex: Int?
    let onSave: (String, Int, Int?) -> Void
    let onCancel: () -> Void

    @State private var title: String
    @State private var selectedTime: Date
    @State private var selectedTintHex: Int?

    init(
        sheetTitle: String,
        routineTitle: String,
        timeMinutes: Int,
        tintHex: Int?,
        onSave: @escaping (String, Int, Int?) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.sheetTitle = sheetTitle
        self.routineTitle = routineTitle
        self.timeMinutes = timeMinutes
        self.tintHex = tintHex
        self.onSave = onSave
        self.onCancel = onCancel
        _title = State(initialValue: routineTitle)
        _selectedTime = State(initialValue: Self.dateForMinutes(timeMinutes))
        _selectedTintHex = State(initialValue: tintHex)
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()

            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Text(sheetTitle)
                        .font(LevelUpFont.heading4())
                        .foregroundStyle(LevelUpColor.ink)
                    Spacer()
                    Button(action: onCancel) {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink)
                            .frame(width: 42, height: 42)
                            .background(.white.opacity(0.28), in: Circle())
                    }
                    .buttonStyle(.plain)
                }

                TextField(L("Routine name"), text: $title)
                    .font(LevelUpFont.body1())
                    .textInputAutocapitalization(.sentences)
                    .padding(14)
                    .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                HStack {
                    Text(L("Time"))
                        .font(LevelUpFont.eyebrow())
                        .tracking(1.3)
                        .foregroundStyle(LevelUpColor.muted)
                    Spacer()
                    DatePicker(L("Routine time"), selection: $selectedTime, displayedComponents: .hourAndMinute)
                        .labelsHidden()
                        .tint(LevelUpColor.ink)
                }
                .padding(.horizontal, 4)

                Text(L("Routine color"))
                    .font(LevelUpFont.eyebrow())
                    .tracking(1.3)
                    .foregroundStyle(LevelUpColor.muted)

                LazyVGrid(columns: levelUpCardColorGridColumns, spacing: levelUpCardColorGridSpacing) {
                    ForEach(levelUpCardColorOptions) { option in
                        Button {
                            selectedTintHex = option.hex
                        } label: {
                            Circle()
                                .fill(option.color)
                                .frame(width: levelUpCardColorSwatchSize, height: levelUpCardColorSwatchSize)
                                .overlay(
                                    Circle()
                                        .stroke(isTintSelected(option.hex, selectedTintHex) ? LevelUpColor.ink : .white.opacity(0.72), lineWidth: isTintSelected(option.hex, selectedTintHex) ? 2 : 1)
                                )
                                .overlay {
                                    if isTintSelected(option.hex, selectedTintHex) {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundStyle(isLightTint(option.hex) ? LevelUpColor.ink : .white)
                                    }
                                }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(option.name)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .center)

                Spacer(minLength: 0)

                Button {
                    onSave(title, Self.minutes(from: selectedTime), selectedTintHex)
                } label: {
                    Text(L("Save routine"))
                        .font(LevelUpFont.bodyStrong())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(.black, in: Capsule(style: .continuous))
                }
                .buttonStyle(.plain)
                .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .opacity(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
            }
            .padding(.horizontal, 22)
            .padding(.top, 148)
            .padding(.bottom, 142)
            .frame(maxHeight: .infinity, alignment: .top)
        }
    }

    private static func dateForMinutes(_ minutes: Int) -> Date {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: Date())
        return calendar.date(byAdding: .minute, value: minutes, to: start) ?? Date()
    }

    private static func minutes(from date: Date) -> Int {
        let calendar = Calendar.current
        return calendar.component(.hour, from: date) * 60 + calendar.component(.minute, from: date)
    }
}

private struct AddHabitToRoutineSheet: View {
    let customRoutineTitle: String
    let onSave: (String, String, HomePlaceholderView.HabitChallengeSource) -> Void
    let onCancel: () -> Void

    @State private var title = ""
    @State private var selectedIconName = morningHabitIconOptions[0].iconName
    @State private var selectedSource: HomePlaceholderView.HabitChallengeSource = .morning

    var body: some View {
        ZStack {
            LevelUpAppBackground()

            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text(L("Add habit"))
                        .font(LevelUpFont.heading4())
                        .foregroundStyle(LevelUpColor.ink)
                    Spacer()
                    Button(action: onCancel) {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink)
                            .frame(width: 42, height: 42)
                            .background(.white.opacity(0.28), in: Circle())
                    }
                    .buttonStyle(.plain)
                }

                TextField(L("Habit name"), text: $title)
                    .font(LevelUpFont.body1())
                    .textInputAutocapitalization(.sentences)
                    .onChange(of: title) { _, newValue in
                        if newValue.count > habitTitleCharacterLimit {
                            title = String(newValue.prefix(habitTitleCharacterLimit))
                        }
                    }
                    .padding(14)
                    .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                VStack(alignment: .leading, spacing: 8) {
                    Text(L("Routine"))
                        .font(LevelUpFont.eyebrow())
                        .tracking(1.3)
                        .foregroundStyle(LevelUpColor.muted)

                    Picker(L("Routine"), selection: $selectedSource) {
                        ForEach(HomePlaceholderView.HabitChallengeSource.allCases) { source in
                            Text(source == .custom ? customRoutineTitle.capitalized : source.title)
                                .tag(source)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(LevelUpColor.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 14)
                    .frame(height: 48)
                    .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }

                Text(L("Icon"))
                    .font(LevelUpFont.eyebrow())
                    .tracking(1.3)
                    .foregroundStyle(LevelUpColor.muted)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 6), spacing: 10) {
                    ForEach(morningHabitIconOptions) { option in
                        Button {
                            selectedIconName = option.iconName
                            if title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                title = option.title
                            }
                        } label: {
                            Circle()
                                .fill(selectedIconName == option.iconName ? LevelUpColor.ink.opacity(0.84) : .white.opacity(0.28))
                                .frame(width: 42, height: 42)
                                .overlay(
                                    Image(systemName: option.iconName)
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundStyle(selectedIconName == option.iconName ? .white : LevelUpColor.ink.opacity(0.72))
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(option.title)
                    }
                }

                Spacer(minLength: 0)

                Button {
                    onSave(title, selectedIconName, selectedSource)
                } label: {
                    Text(L("Save habit"))
                        .font(LevelUpFont.bodyStrong())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(.black, in: Capsule(style: .continuous))
                }
                .buttonStyle(.plain)
                .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .opacity(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
                .offset(y: -60)
            }
            .padding(.horizontal, 22)
            .padding(.top, 78)
            .padding(.bottom, 34)
            .frame(maxHeight: .infinity, alignment: .top)
        }
    }
}

private struct EditHabitChallengeSheet: View {
    let entry: HomePlaceholderView.HabitChallengeEntry
    let customRoutineTitle: String
    let onSave: (String, String, HomePlaceholderView.HabitChallengeSource, Int?) -> Void
    let onCancel: () -> Void

    @State private var title: String
    @State private var selectedIconName: String
    @State private var selectedSource: HomePlaceholderView.HabitChallengeSource
    @State private var selectedTintHex: Int?

    init(
        entry: HomePlaceholderView.HabitChallengeEntry,
        customRoutineTitle: String,
        onSave: @escaping (String, String, HomePlaceholderView.HabitChallengeSource, Int?) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.entry = entry
        self.customRoutineTitle = customRoutineTitle
        self.onSave = onSave
        self.onCancel = onCancel
        _title = State(initialValue: entry.habit.title)
        _selectedIconName = State(initialValue: entry.habit.iconName)
        _selectedSource = State(initialValue: entry.source)
        _selectedTintHex = State(initialValue: entry.habit.tintHex)
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()

            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text(L("Edit habit"))
                        .font(LevelUpFont.heading4())
                        .foregroundStyle(LevelUpColor.ink)
                    Spacer()
                    Button(action: onCancel) {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink)
                            .frame(width: 42, height: 42)
                            .background(.white.opacity(0.28), in: Circle())
                    }
                    .buttonStyle(.plain)
                }

                TextField(L("Habit name"), text: $title)
                    .font(LevelUpFont.body1())
                    .textInputAutocapitalization(.sentences)
                    .onChange(of: title) { _, newValue in
                        if newValue.count > habitTitleCharacterLimit {
                            title = String(newValue.prefix(habitTitleCharacterLimit))
                        }
                    }
                    .padding(14)
                    .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                VStack(alignment: .leading, spacing: 8) {
                    Text(L("Routine"))
                        .font(LevelUpFont.eyebrow())
                        .tracking(1.3)
                        .foregroundStyle(LevelUpColor.muted)

                    Picker(L("Routine"), selection: $selectedSource) {
                        ForEach(HomePlaceholderView.HabitChallengeSource.allCases) { source in
                            Text(source == .custom ? customRoutineTitle.capitalized : source.title)
                                .tag(source)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(LevelUpColor.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 14)
                    .frame(height: 48)
                    .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }

                Text(L("Icon"))
                    .font(LevelUpFont.eyebrow())
                    .tracking(1.3)
                    .foregroundStyle(LevelUpColor.muted)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 6), spacing: 10) {
                    ForEach(morningHabitIconOptions) { option in
                        Button {
                            selectedIconName = option.iconName
                        } label: {
                            Circle()
                                .fill(selectedIconName == option.iconName ? LevelUpColor.ink.opacity(0.84) : .white.opacity(0.28))
                                .frame(width: 42, height: 42)
                                .overlay(
                                    Image(systemName: option.iconName)
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundStyle(selectedIconName == option.iconName ? .white : LevelUpColor.ink.opacity(0.72))
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(option.title)
                    }
                }

                Text(L("Card color"))
                    .font(LevelUpFont.eyebrow())
                    .tracking(1.3)
                    .foregroundStyle(LevelUpColor.muted)

                LazyVGrid(columns: levelUpCardColorGridColumns, spacing: levelUpCardColorGridSpacing) {
                    ForEach(levelUpCardColorOptions) { option in
                        Button {
                            selectedTintHex = option.hex
                        } label: {
                            Circle()
                                .fill(option.color.opacity(option.hex == nil ? 0.58 : 0.86))
                                .frame(width: levelUpCardColorSwatchSize, height: levelUpCardColorSwatchSize)
                                .overlay(
                                    Circle()
                                        .stroke(.white.opacity(isTintSelected(option.hex, selectedTintHex) ? 0.96 : 0.32), lineWidth: isTintSelected(option.hex, selectedTintHex) ? 3 : 1)
                                )
                                .overlay {
                                    if isTintSelected(option.hex, selectedTintHex) {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundStyle(isLightTint(option.hex) ? LevelUpColor.ink : .white)
                                    }
                                }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(option.name)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .center)

                Spacer(minLength: 0)

                Button {
                onSave(title, selectedIconName, selectedSource, selectedTintHex)
            } label: {
                Text(L("Save habit"))
                    .font(LevelUpFont.bodyStrong())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(.black, in: Capsule(style: .continuous))
            }
            .offset(y: -10)
            .buttonStyle(.plain)
            .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .opacity(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
            }
            .padding(.horizontal, 22)
            .padding(.top, 100)
            .padding(.bottom, 74)
            .frame(maxHeight: .infinity, alignment: .top)
        }
    }
}

private struct AddMorningHabitSheet: View {
    let sheetTitle: String
    let onSave: (String, String, Int) -> Void
    let onCancel: () -> Void
    let onDelete: (() -> Void)?
    let isTaskEditor: Bool

    @State private var title: String
    @State private var selectedIconName: String
    @State private var selectedTime: Date

    init(
        habit: MorningHabit? = nil,
        sheetTitle: String = "Add habit",
        defaultTimeMinutes: Int = 7 * 60,
        isTaskEditor: Bool = false,
        onSave: @escaping (String, String, Int) -> Void,
        onCancel: @escaping () -> Void,
        onDelete: (() -> Void)? = nil
    ) {
        self.sheetTitle = sheetTitle
        self.isTaskEditor = isTaskEditor
        self.onSave = onSave
        self.onCancel = onCancel
        self.onDelete = onDelete
        _title = State(initialValue: habit?.title ?? "")
        _selectedIconName = State(initialValue: habit?.iconName ?? morningHabitIconOptions[0].iconName)
        _selectedTime = State(initialValue: Self.dateForMinutes(habit?.timeMinutesAfterMidnight ?? defaultTimeMinutes))
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()

            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text(sheetTitle)
                        .font(LevelUpFont.heading4())
                        .foregroundStyle(LevelUpColor.ink)
                    Spacer()
                    Button(action: onCancel) {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink)
                            .frame(width: 42, height: 42)
                            .background(.white.opacity(0.28), in: Circle())
                    }
                    .buttonStyle(.plain)
                }

                TextField(L("Habit name"), text: $title)
                    .font(LevelUpFont.body1())
                    .textInputAutocapitalization(.sentences)
                    .onChange(of: title) { _, newValue in
                        if newValue.count > habitTitleCharacterLimit {
                            title = String(newValue.prefix(habitTitleCharacterLimit))
                        }
                    }
                    .padding(14)
                    .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                Text(L("Icon"))
                    .font(LevelUpFont.eyebrow())
                    .tracking(1.3)
                    .foregroundStyle(LevelUpColor.muted)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 6), spacing: 10) {
                    ForEach(morningHabitIconOptions) { option in
                        Button {
                            selectedIconName = option.iconName
                            title = option.title
                        } label: {
                            Circle()
                                .fill(selectedIconName == option.iconName ? LevelUpColor.ink.opacity(0.84) : .white.opacity(0.28))
                                .frame(width: 42, height: 42)
                                .overlay(
                                    Image(systemName: option.iconName)
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundStyle(selectedIconName == option.iconName ? .white : LevelUpColor.ink.opacity(0.72))
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(option.title)
                    }
                }

                if let onDelete {
                    Button(role: .destructive, action: onDelete) {
                        Label(L("Delete habit"), systemImage: "trash")
                            .font(LevelUpFont.bodyStrong())
                            .foregroundStyle(LevelUpColor.destructive)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(.white.opacity(0.20), in: Capsule(style: .continuous))
                    }
                    .buttonStyle(.plain)
                }

                Spacer(minLength: 0)

                Button {
                    onSave(title, selectedIconName, Self.minutes(from: selectedTime))
                } label: {
                    Text(L("Save habit"))
                        .font(LevelUpFont.bodyStrong())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(.black, in: Capsule(style: .continuous))
                        .background {
                            LevelUpColor.background
                                .padding(.horizontal, -8)
                                .padding(.vertical, -8)
                        }
                }
                .padding(.top, -130)
                .buttonStyle(.plain)
                .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .opacity(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
            }
            .padding(.horizontal, 22)
            .padding(.top, isTaskEditor ? 220 : 180)
            .padding(.bottom, 80)
            
        }
    }

    private static func dateForMinutes(_ minutes: Int) -> Date {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: Date())
        return calendar.date(byAdding: .minute, value: minutes, to: start) ?? Date()
    }

    private static func minutes(from date: Date) -> Int {
        let calendar = Calendar.current
        return calendar.component(.hour, from: date) * 60 + calendar.component(.minute, from: date)
    }
}

private struct HabitChallengeDropDelegate: DropDelegate {
    let targetEntry: HomePlaceholderView.HabitChallengeEntry
    let visibleEntries: [HomePlaceholderView.HabitChallengeEntry]
    @Binding var draggedEntryId: String?
    let onMove: ([HomePlaceholderView.HabitChallengeEntry]) -> Void

    func dropEntered(info: DropInfo) {
        guard let draggedEntryId,
              draggedEntryId != targetEntry.id,
              let fromIndex = visibleEntries.firstIndex(where: { $0.id == draggedEntryId }),
              let toIndex = visibleEntries.firstIndex(where: { $0.id == targetEntry.id }) else { return }

        var reordered = visibleEntries
        let moved = reordered.remove(at: fromIndex)
        reordered.insert(moved, at: toIndex)
        withAnimation(.spring(response: 0.22, dampingFraction: 0.84)) {
            onMove(reordered)
        }
    }

    func performDrop(info: DropInfo) -> Bool {
        draggedEntryId = nil
        return true
    }
}

private struct HomeTaskDropDelegate: DropDelegate {
    let targetTask: DailyTask
    let visibleTasks: [DailyTask]
    @Binding var draggedTaskId: String?
    let onMove: ([DailyTask]) -> Void

    func dropEntered(info: DropInfo) {
        guard let draggedTaskId,
              draggedTaskId != targetTask.id,
              let fromIndex = visibleTasks.firstIndex(where: { $0.id == draggedTaskId }),
              let toIndex = visibleTasks.firstIndex(where: { $0.id == targetTask.id }) else { return }

        var reordered = visibleTasks
        let moved = reordered.remove(at: fromIndex)
        reordered.insert(moved, at: toIndex)
        withAnimation(.spring(response: 0.22, dampingFraction: 0.84)) {
            onMove(reordered)
        }
    }

    func performDrop(info: DropInfo) -> Bool {
        draggedTaskId = nil
        return true
    }
}

private struct HomeTimelineDropDelegate: DropDelegate {
    let targetEntryId: String
    @Binding var draggedEntryId: String?
    let onMove: (String, String) -> Void

    func dropEntered(info: DropInfo) {
        guard let draggedEntryId,
              targetEntryId != draggedEntryId else { return }

        withAnimation(.spring(response: 0.22, dampingFraction: 0.84)) {
            onMove(draggedEntryId, targetEntryId)
        }
    }

    func performDrop(info: DropInfo) -> Bool {
        draggedEntryId = nil
        return true
    }
}

private struct TaskGlassCard: View {
    let task: DailyTask
    let onComplete: () -> Void
    let onUncomplete: () -> Void
    let onToggle: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void
    let onMoveToTomorrow: () -> Void
    let onSwipeActivity: () -> Void
    var completionIconColor: Color? = nil
    @State private var dragOffset: CGFloat = 0
    @State private var isShowingActions = false

    var body: some View {
        ZStack(alignment: .trailing) {
            HStack(spacing: 0) {
                taskActionButton(systemName: "calendar.badge.clock", title: "Tomorrow", width: 78, background: .white.opacity(0.54), foreground: LevelUpColor.ink.opacity(0.86), accessibility: "Move task to tomorrow") {
                    closeActions()
                    onMoveToTomorrow()
                }

                taskActionButton(systemName: "pencil", background: .white.opacity(0.72), foreground: LevelUpColor.ink.opacity(0.86), accessibility: "Edit task") {
                    closeActions()
                    onEdit()
                }

                taskActionButton(systemName: "trash", background: LevelUpColor.destructive.opacity(0.88), foreground: LevelUpColor.glassText, accessibility: "Delete task") {
                    closeActions()
                    onDelete()
                }
            }
            .opacity(isShowingActions || dragOffset < -10 ? 1 : 0)

            LevelUpFrostedGlassCard(
                cornerRadius: 26,
                contentPadding: 16,
                glassOverlayColor: task.tintHex == nil ? .white : taskTintColor,
                glassOverlayOpacity: task.tintHex == nil ? 0.18 : 0.36
            ) {
                HStack(spacing: 12) {
                    Circle()
                        .fill(.white.opacity(0.28))
                        .frame(width: 42, height: 42)
                        .overlay(Image(systemName: iconName).font(.system(size: 17, weight: .medium)).foregroundStyle(LevelUpColor.glassText))

                    VStack(alignment: .leading, spacing: 3) {
                        Text(task.completed ? "DONE" : task.category.uppercased())
                            .font(LevelUpFont.tiny())
                            .foregroundStyle(LevelUpColor.glassText.opacity(task.completed ? 0.92 : 0.66))
                        Text(task.title)
                            .font(LevelUpFont.heading5Emphasized())
                            .foregroundStyle(LevelUpColor.glassText)
                            .strikethrough(task.completed, color: LevelUpColor.glassText.opacity(0.82))
                        if task.subtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
                            Text(task.subtitle)
                                .font(LevelUpFont.caption())
                                .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                                .lineLimit(1)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Spacer()

                    Button(action: onToggle) {
                        Image(systemName: task.completed ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 26, weight: .regular))
                            .foregroundStyle(completionIconColor ?? (task.completed ? LevelUpColor.glassText : LevelUpColor.glassText.opacity(0.72)))
                    }
                    .buttonStyle(.plain)
                }
            }
            .offset(x: dragOffset)
        }
        .frame(maxWidth: .infinity)
        .frame(height: cardHeight)
        .highPriorityGesture(
            DragGesture(minimumDistance: 18)
                .onChanged { value in
                    guard abs(value.translation.width) > abs(value.translation.height) else { return }
                    onSwipeActivity()
                    withAnimation(.interactiveSpring(response: 0.18, dampingFraction: 0.86)) {
                        dragOffset = max(-166, min(34, value.translation.width * 0.46))
                    }
                }
                .onEnded { value in
                    defer {
                        onSwipeActivity()
                    }
                    guard abs(value.translation.width) > abs(value.translation.height),
                          abs(value.translation.width) > 54 else {
                        withAnimation(.spring(response: 0.22, dampingFraction: 0.82)) {
                            dragOffset = isShowingActions ? -166 : 0
                        }
                        return
                    }

                    if value.translation.width > 0 {
                        isShowingActions = false
                        onComplete()
                        withAnimation(.spring(response: 0.22, dampingFraction: 0.82)) {
                            dragOffset = 0
                        }
                    } else {
                        isShowingActions = true
                        withAnimation(.spring(response: 0.22, dampingFraction: 0.82)) {
                            dragOffset = -166
                        }
                    }
                }
        )
    }

    private func closeActions() {
        withAnimation(.spring(response: 0.22, dampingFraction: 0.84)) {
            isShowingActions = false
            dragOffset = 0
        }
    }

    private func taskActionButton(systemName: String, title: String? = nil, width: CGFloat = 44, background: Color, foreground: Color, accessibility: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: systemName)
                    .font(.system(size: title == nil ? 18 : 16, weight: .semibold))
                if let title {
                    Text(title)
                        .font(.system(size: 9, weight: .bold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                }
            }
            .foregroundStyle(foreground)
            .frame(width: width, height: max(82, cardHeight - 6))
            .background(background, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibility)
    }

    private var taskTintColor: Color {
        guard let tintHex = task.tintHex else {
            return Color(red: 105 / 255, green: 92 / 255, blue: 83 / 255)
        }
        return Color(hex: UInt32(tintHex))
    }

    private var cardHeight: CGFloat {60
    }


    private var iconName: String {
        switch task.category.uppercased() {
        case "HEALTH": return "dumbbell"
        case "CAREER": return "briefcase"
        case "FINANCE": return "dollarsign.circle"
        case "PERSONAL", "RELATIONSHIPS", "FAMILY": return "heart"
        default: return "sparkles"
        }
    }
}

private struct HomeGreetingHeader: View {
    let displayName: String
    let openCalendar: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            LevelUpTopBar()

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 6) {
                    greetingText
                    .foregroundStyle(LevelUpColor.ink)
                    .tracking(-1.04)

                    Text(L("Act like your best self today."))
                        .font(LevelUpFont.body2())
                        .foregroundStyle(LevelUpColor.ink.opacity(0.72))
                        .lineLimit(1)
                        .minimumScaleFactor(0.82)
                }

                Spacer()

                Button(action: openCalendar) {
                    Image(systemName: "calendar")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(LevelUpColor.glassText)
                        .frame(width: 42, height: 42)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L("Open calendar"))
                .offset(y: 5)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
        .padding(.bottom, 2)
    }

    private var greetingText: Text {
        let cleanName = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanName.isEmpty {
            return Text(L("Hello!"))
                .font(.system(size: 32, weight: .regular, design: .default))
        }

        return Text(L("Hello, "))
            .font(.system(size: 32, weight: .regular, design: .default))
            + Text(cleanName)
                .font(.system(size: 32, weight: .bold, design: .default))
            + Text("!")
                .font(.system(size: 32, weight: .regular, design: .default))
    }
}

// MARK: - Home Tab

private struct TodayProgressGlassCard: View {
    let title: String
    let completedCount: Int
    let totalCount: Int
    let progress: Double
    let weeklyProgress: Double
    let streakDays: Int
    let message: String
    let allDone: Bool
    let ringColor: Color

    var body: some View {
        LevelUpFrostedGlassCard(cornerRadius: 26, contentPadding: 14, glassOverlayOpacity: 0.10) {
            VStack(alignment: .leading, spacing: 11) {
                Text(title.uppercased())
                    .font(LevelUpFont.body1())
                    .tracking(0.6)
                    .foregroundStyle(LevelUpColor.glassText)

                HStack(spacing: 32) {
                    RingProgressView(
                        progress: progress,
                        label: "\(Int((progress * 100).rounded()))%",
                        color: ringColor,
                        size: 74,
                        trackColor: LevelUpColor.glassText.opacity(0.20),
                        labelColor: LevelUpColor.glassText,
                        lineWidth: 7,
                        labelFont: .system(size: 20, weight: .light)
                    )
                    .padding(.leading, 12)

                    VStack(alignment: .leading, spacing: 6) {
                        Text(L("%d of %d tasks done", completedCount, totalCount))
                            .font(.system(size: 16.5, weight: .regular))
                            .tracking(-0.35)
                            .foregroundStyle(LevelUpColor.glassText)
                            .lineLimit(2)
                            .minimumScaleFactor(0.72)
                        Text(message)
                            .font(.system(size: 14.5, weight: .regular))
                            .lineSpacing(1)
                            .foregroundStyle(LevelUpColor.glassText.opacity(completedCount > 0 ? 0.96 : 0.84))
                            .lineLimit(2)
                            .minimumScaleFactor(0.78)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 2)
                }

                Rectangle()
                    .fill(LevelUpColor.glassText.opacity(0.46))
                    .frame(height: 1)

                HStack(spacing: 0) {
                    StatPill(
                        icon: "flame",
                        value: L("%d Day", streakDays),
                        label: L("Streak"),
                        color: LevelUpColor.glassText,
                        valueColor: LevelUpColor.glassText,
                        labelColor: LevelUpColor.glassText.opacity(0.70),
                        valueFont: .system(size: 14.5, weight: .regular),
                        labelFont: .system(size: 13.5, weight: .regular)
                    )
                    .frame(width: 120, alignment: .leading)

                    StatPill(
                        icon: "arrow.up.right",
                        value: "\(Int((weeklyProgress * 100).rounded()))%",
                        label: L("Weekly"),
                        color: LevelUpColor.glassText,
                        valueColor: LevelUpColor.glassText,
                        labelColor: LevelUpColor.glassText.opacity(0.70),
                        valueFont: .system(size: 14.5, weight: .regular),
                        labelFont: .system(size: 13.5, weight: .regular)
                    )
                } 
                .padding(.leading, 4)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

private struct RingProgressView: View {
    let progress: Double
    let label: String
    let color: Color
    let size: CGFloat
    var trackColor: Color = LevelUpColor.cream
    var labelColor: Color = LevelUpColor.ink
    var lineWidth: CGFloat = 12
    var labelFont: Font = LevelUpFont.ring()

    var body: some View {
        ZStack {
            Circle().stroke(trackColor, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text(label)
                .font(labelFont)
                .foregroundStyle(labelColor)
        }
        .frame(width: size, height: size)
    }
}

private struct SixtySixDayChallengeCard: View {
    let completedDays: Int
    private let totalDays = 66
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 11)

    var body: some View {
        LevelUpFrostedGlassCard(
            cornerRadius: 28,
            contentPadding: 18,
            glassOverlayColor: Color(hex: 0x575757),
            glassOverlayOpacity: 0.32
        ) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 12) {
                    BundledImage(name: "brain_icon", contentMode: .fit)
                        .frame(width: 36, height: 36)
                        .colorMultiply(LevelUpColor.glassText)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(L("Complete all morning and evening habits to build your 66-day chain."))
                            .font(LevelUpFont.body2())
                            .lineSpacing(2)
                            .foregroundStyle(LevelUpColor.glassText.opacity(0.78))
                    }
                }

                Text(L("%d / %d days completed", completedDays, totalDays))
                    .font(LevelUpFont.body2())
                    .foregroundStyle(LevelUpColor.glassText.opacity(0.82))

                LazyVGrid(columns: columns, spacing: 6) {
                    ForEach(0..<totalDays, id: \.self) { index in
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(index < completedDays ? LevelUpColor.glassText.opacity(0.20) : Color.clear)
                            .frame(height: 18)
                            .overlay(
                                RoundedRectangle(cornerRadius: 5, style: .continuous)
                                    .stroke(LevelUpColor.glassText.opacity(0.74), lineWidth: 1)
                            )
                            .overlay {
                                if index < completedDays {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundStyle(LevelUpColor.glassText)
                                }
                            }
                    }
                }
            }
        }
    }
}

private struct HabitSixtySixDayChallengeCard: View {
    let habit: MorningHabit
    let routineName: String
    let isCompletedToday: Bool
    let onToggle: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void
    private let totalDays = 66
    private let columns = Array(repeating: GridItem(.fixed(14), spacing: 4), count: 8)
    @State private var dragOffset: CGFloat = 0
    @State private var isShowingDelete = false

    private var completedDays: Int {
        min(totalDays, Set(habit.completedDayKeys).count)
    }

    var body: some View {
        ZStack(alignment: .trailing) {
            HStack(spacing: 0) {
                Button(action: onEdit) {
                    Image(systemName: "pencil")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.86))
                        .frame(width: 44)
                        .frame(maxHeight: .infinity)
                        .background(.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                }
                .buttonStyle(.plain)

                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(LevelUpColor.glassText)
                        .frame(width: 44)
                        .frame(maxHeight: .infinity)
                        .background(LevelUpColor.destructive.opacity(0.88), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            .opacity(isShowingDelete || dragOffset < -12 ? 1 : 0)

            LevelUpFrostedGlassCard(
                cornerRadius: 28,
                contentPadding: 14,
                glassOverlayColor: habit.tintHex.map { Color(hex: UInt32($0)) } ?? Color(hex: 0x575757),
                glassOverlayOpacity: 0.32
            ) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .top, spacing: 6) {
                        Circle()
                            .fill(.white.opacity(0.18))
                            .frame(width: 28, height: 28)
                            .overlay(
                                Image(systemName: habit.iconName)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(LevelUpColor.glassText)
                            )

                        VStack(alignment: .leading, spacing: 2) {
                            Text(habit.title)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(LevelUpColor.glassText)
                                .lineLimit(2)
                                .minimumScaleFactor(0.82)
                                .frame(maxWidth: .infinity, minHeight: 38, maxHeight: 38, alignment: .topLeading)

                            Text(routineName)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(LevelUpColor.glassText.opacity(0.68))
                                .lineLimit(1)
                                .minimumScaleFactor(0.70)
                                .frame(height: 14, alignment: .topLeading)
                        }
                        .frame(height: 54, alignment: .topLeading)
                        .frame(maxWidth: .infinity, alignment: .leading)

                        Spacer(minLength: 0)

                        Button(action: onToggle) {
                            Image(systemName: isCompletedToday ? "checkmark.circle.fill" : "checkmark.circle")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(LevelUpColor.glassText.opacity(isCompletedToday ? 1 : 0.72))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(isCompletedToday ? "Mark habit incomplete" : "Mark habit complete")
                    }

                    Text(L("%d / %d days completed", completedDays, totalDays))
                        .font(LevelUpFont.body2())
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.82))

                    LazyVGrid(columns: columns, spacing: 4) {
                        ForEach(0..<totalDays, id: \.self) { index in
                            RoundedRectangle(cornerRadius: 3, style: .continuous)
                                .fill(index < completedDays ? LevelUpColor.glassText.opacity(0.20) : Color.clear)
                                .frame(width: 14, height: 14)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                                        .stroke(LevelUpColor.glassText.opacity(0.74), lineWidth: 1)
                                )
                                .overlay {
                                    if index < completedDays {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 7, weight: .bold))
                                            .foregroundStyle(LevelUpColor.glassText)
                                    }
                                }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxWidth: .infinity, minHeight: 274, alignment: .topLeading)
            }
            .offset(x: dragOffset)
        }
        .contentShape(Rectangle())
        .highPriorityGesture(
            DragGesture(minimumDistance: 18)
                .onChanged { value in
                    let horizontal = value.translation.width
                    let vertical = value.translation.height
                    guard abs(horizontal) > abs(vertical) else { return }
                    if horizontal < 0 {
                        dragOffset = max(horizontal, -88)
                        isShowingDelete = true
                    } else if isShowingDelete {
                        dragOffset = min(horizontal - 88, 0)
                    }
                }
                .onEnded { value in
                    let horizontal = value.translation.width
                    withAnimation(.spring(response: 0.24, dampingFraction: 0.86)) {
                        if horizontal < -54 {
                            dragOffset = -88
                            isShowingDelete = true
                        } else {
                            dragOffset = 0
                            isShowingDelete = false
                        }
                    }
                }
        )
    }
}

private struct SixtySixChallengeCompleteScreen: View {
    let onClose: () -> Void

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 26) {
                HStack {
                    Spacer()
                    Button(action: onClose) {
                        Image(systemName: "xmark")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink)
                            .frame(width: 56, height: 56)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }

                Spacer()

                VStack(alignment: .leading, spacing: 18) {
                    BundledImage(name: "brain_icon", contentMode: .fit)
                        .frame(width: 70, height: 70)
                        .colorMultiply(LevelUpColor.ink)

                    Text("66 days.\nYou did it.")
                        .font(.system(size: 52, weight: .regular, design: .serif))
                        .lineSpacing(2)
                        .foregroundStyle(LevelUpColor.ink)

                    Text(L("Your morning and evening habits have become a visible chain. Take a breath, celebrate the proof, and choose the next small identity you want to build."))
                        .font(LevelUpFont.body())
                        .lineSpacing(4)
                        .foregroundStyle(LevelUpColor.ink.opacity(0.70))
                }

                LevelUpFrostedGlassCard(
                    cornerRadius: 28,
                    contentPadding: 22,
                    glassOverlayColor: Color(hex: 0x575757),
                    glassOverlayOpacity: 0.26
                ) {
                    HStack(spacing: 16) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 30, weight: .regular))
                            .foregroundStyle(LevelUpColor.glassText)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(L("Challenge complete"))
                                .font(LevelUpFont.body1Emphasized())
                                .foregroundStyle(LevelUpColor.glassText)
                            Text("66 / 66 days completed")
                                .font(LevelUpFont.body2())
                                .foregroundStyle(LevelUpColor.glassText.opacity(0.74))
                        }
                    }
                }

                Button(action: onClose) {
                    Text(L("Continue"))
                        .font(LevelUpFont.body1Emphasized())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)
                        .background(LevelUpColor.ink, in: Capsule(style: .continuous))
                }
                .buttonStyle(.plain)

                Spacer()
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 28)
        }
    }
}

private struct StatPill: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    var valueColor: Color = LevelUpColor.ink
    var labelColor: Color = LevelUpColor.muted
    var valueFont: Font = LevelUpFont.heading4Emphasized()
    var labelFont: Font = LevelUpFont.heading4()

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .regular))
                .foregroundStyle(color)
            VStack(alignment: .leading, spacing: 0) {
                Text(value).font(valueFont).foregroundStyle(valueColor)
                Text(label).font(labelFont).foregroundStyle(labelColor)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct WeekStripView: View {
    @Binding var selectedDate: Date
    let tasks: [DailyTask]
    let history: [DailyTaskHistory]
    let todayProgress: Double

    private var days: [WeekDayDisplay] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let selectedWeekStart = startOfWeek(for: selectedDate)

        return (0..<7).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: selectedWeekStart) else { return nil }
            let dayHistory = history.first { calendar.isDate($0.date, inSameDayAs: date) }
            let isToday = calendar.isDate(date, inSameDayAs: today)
            let progress = progressForDay(date, history: dayHistory, today: today)
            return WeekDayDisplay(
                date: date,
                label: weekdayLabel(for: date),
                dayNumber: calendar.component(.day, from: date),
                state: dayState(for: date, today: today, history: dayHistory),
                isSelected: calendar.isDate(date, inSameDayAs: selectedDate),
                isToday: isToday,
                progress: progress
            )
        }
    }

    var body: some View {
        GeometryReader { geometry in
            let spacing: CGFloat = 6
            let horizontalInset: CGFloat = 6
            let dayWidth = max(36, (geometry.size.width - horizontalInset * 2 - spacing * 6) / 7)

            HStack(spacing: spacing) {
                ForEach(days) { day in
                    Button {
                        selectedDate = day.date
                    } label: {
                        WeekDayProgressCell(day: day)
                            .frame(width: dayWidth)
                    }
                    .buttonStyle(.plain)
                    .id(day.id)
                }
            }
            .padding(.horizontal, horizontalInset)
            .padding(.vertical, 5)
            .animation(.easeOut(duration: 0.18), value: dayKey(startOfWeek(for: selectedDate)))
        }
        .frame(height: 94)
    }

    private func weekdayLabel(for date: Date) -> String {
        let symbols = ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
        let weekday = Calendar.current.component(.weekday, from: date)
        let index = (weekday + 5) % 7
        return symbols[max(0, min(index, symbols.count - 1))]
    }

    private func startOfWeek(for date: Date) -> Date {
        let calendar = Calendar.current
        let day = calendar.startOfDay(for: date)
        let weekday = calendar.component(.weekday, from: day)
        let daysFromMonday = (weekday + 5) % 7
        return calendar.date(byAdding: .day, value: -daysFromMonday, to: day) ?? day
    }

    private func dayState(for date: Date, today: Date, history: DailyTaskHistory?) -> WeekDayVisualState {
        if date > today { return .future }
        let currentTasks = tasksForDay(date, today: today)
        let plannedCount = history?.plannedCount ?? currentTasks.count
        let completedCount = history?.completedCount ?? currentTasks.filter(\.completed).count
        guard plannedCount > 0 else {
            if Calendar.current.isDate(date, inSameDayAs: today) { return .today }
            return .future
        }
        if plannedCount > 0 && completedCount >= plannedCount { return .done }
        if date < today { return completedCount > 0 ? .partial : .missed }
        return .today
    }

    private func progressForDay(_ date: Date, history: DailyTaskHistory?, today: Date) -> Double {
        let currentTasks = tasksForDay(date, today: today)
        let plannedCount = history?.plannedCount ?? currentTasks.count
        guard plannedCount > 0 else { return 0 }
        let completedCount = history?.completedCount ?? currentTasks.filter(\.completed).count
        return Double(completedCount) / Double(plannedCount)
    }

    private func tasksForDay(_ date: Date, today: Date) -> [DailyTask] {
        let calendar = Calendar.current
        return tasks.filter { task in
            guard let plannedFor = task.plannedFor else {
                return calendar.isDate(date, inSameDayAs: today)
            }
            return calendar.isDate(plannedFor, inSameDayAs: date)
        }
    }
}

private struct WeekDayDisplay: Identifiable {
    var id: String { dayKey(date) }
    let date: Date
    let label: String
    let dayNumber: Int
    let state: WeekDayVisualState
    let isSelected: Bool
    let isToday: Bool
    let progress: Double
}

private enum WeekDayVisualState {
    case done
    case missed
    case partial
    case today
    case future
}

private struct WeekDayProgressCell: View {
    let day: WeekDayDisplay

    var body: some View {
        VStack(spacing: 4) {
            Text(day.isToday ? "Today" : day.label)
                .font(LevelUpFont.captionEmphasized())
                .foregroundStyle(day.isToday ? LevelUpColor.ink : LevelUpColor.glassText.opacity(0.70))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .padding(.horizontal, day.isToday ? 8 : 0)
                .padding(.vertical, day.isToday ? 3 : 0)
                .background(day.isToday ? .white.opacity(0.94) : .clear, in: Capsule(style: .continuous))
                .frame(height: 22)

            ZStack {
                Circle()
                    .fill(.white.opacity(day.isSelected ? 0.20 : 0.12))
                    .frame(width: 38, height: 38)

                Circle()
                    .stroke(.white.opacity(day.isSelected ? 0.38 : 0.14), lineWidth: 4)
                    .frame(width: 38, height: 38)

                if day.progress > 0 {
                    Circle()
                        .trim(from: 0, to: min(max(day.progress, 0), 1))
                        .stroke(progressColor, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 38, height: 38)
                }

                if day.isSelected {
                    Circle()
                        .stroke(.white.opacity(0.74), lineWidth: 1)
                        .frame(width: 44, height: 44)
                }

                Text("\(day.dayNumber)")
                    .font(LevelUpFont.body1Emphasized())
                    .foregroundStyle(LevelUpColor.glassText)
            }
            .frame(width: 44, height: 44)
            
            Circle()
                .fill(.black)
                .frame(width: 4, height: 4)
                .opacity(day.isSelected ? 1 : 0)  
                
        }
        .frame(height: 78)
    }

    private var progressColor: Color {
        LevelUpColor.ink
    }
}

private struct WeekSummaryCard: View {
    let doneCount: Int
    let totalCount: Int

    var body: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text(L("THIS WEEK")).font(LevelUpFont.eyebrow()).tracking(1.8).foregroundStyle(LevelUpColor.muted)
                    Spacer()
                    Text(L("%d of %d days", doneCount, totalCount)).font(LevelUpFont.caption()).foregroundStyle(LevelUpColor.muted)
                }

                HStack(spacing: 9) {
                    ForEach(0..<7, id: \.self) { index in
                        Circle()
                            .fill(index == 0 && doneCount > 0 ? LevelUpColor.sage : LevelUpColor.cream)
                            .frame(width: 28, height: 28)
                            .overlay(Text(["M", "T", "W", "T", "F", "S", "S"][index]).font(LevelUpFont.tiny()).foregroundStyle(index == 0 && doneCount > 0 ? .white : LevelUpColor.muted))
                    }
                }
            }
        }
    }
}

private struct EmptyGlassState: View {
    enum ColorScheme {
        case standard
        case lightOnGlass
    }

    let icon: String
    let title: String
    let subtitle: String
    var colorScheme: ColorScheme = .standard

    var body: some View {
        GlassPanel {
            HStack(spacing: 14) {
                Circle()
                    .fill(iconColor.opacity(colorScheme == .lightOnGlass ? 0.16 : 0.12))
                    .frame(width: 46, height: 46)
                    .overlay(Image(systemName: icon).foregroundStyle(iconColor))

                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(LevelUpFont.cardTitle()).foregroundStyle(titleColor)
                    Text(subtitle).font(LevelUpFont.caption()).foregroundStyle(subtitleColor)
                }
            }
        }
    }

    private var iconColor: Color {
        colorScheme == .lightOnGlass ? LevelUpColor.glassText : LevelUpColor.sage
    }

    private var titleColor: Color {
        colorScheme == .lightOnGlass ? LevelUpColor.glassText : LevelUpColor.ink
    }

    private var subtitleColor: Color {
        colorScheme == .lightOnGlass ? LevelUpColor.glassText.opacity(0.72) : LevelUpColor.muted
    }
}


// MARK: - Goals
struct GoalsPlaceholderView: View {
    @EnvironmentObject private var state: LevelUpAppState
    @State private var selectedStatus: GoalsStatusFilter = .active
    @State private var selectedArea = "All"
    @State private var isShowingCreateGoal = false
    @State private var isShowingPaywall = false
    @State private var selectedGoal: Goal?
    @State private var editingGoal: Goal?
    @State private var draggedGoalId: String?
    @AppStorage("level_up_is_pro") private var isPro = false
    @AppStorage("level_up_first_goal_guidance_step") private var firstGoalGuidanceStep = 0

    private var visibleGoals: [Goal] {
        let source: [Goal]
        switch selectedStatus {
        case .active:
            source = state.activeGoals
        case .completed:
            source = state.completedGoals
        }
        guard selectedArea != "All" else { return source }
        return source.filter { $0.category.caseInsensitiveCompare(selectedArea) == .orderedSame }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    LevelUpTopBar()
                        .padding(.top, 8)

                    HStack(alignment: .top, spacing: 14) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(L("Your Goals"))
                                .font(LevelUpFont.titleLarge())
                                .foregroundStyle(LevelUpColor.ink)
                            Text(L("Level up. Day by day."))
                                .font(LevelUpFont.body())
                                .foregroundStyle(LevelUpColor.ink.opacity(0.72))
                        }
                        Spacer()
                    }

                    Picker(L("Goal status"), selection: $selectedStatus) {
                        ForEach(GoalsStatusFilter.allCases) { status in
                            Text(status.title(count: count(for: status)))
                                .tag(status)
                        }
                    }
                    .pickerStyle(.segmented)
                    .tint(.white)
                    .accessibilityLabel(L("Goal status"))

                    if selectedStatus == .completed && state.completedGoals.isEmpty == false {
                        CompletedGoalsHero(completedCount: state.completedGoals.count)
                    }

                    LifeAreaFilterRow(selectedArea: $selectedArea)

                    if visibleGoals.isEmpty {
                        EmptyGlassState(
                            icon: "flag",
                            title: selectedStatus == .active ? L("No active goals yet") : L("No completed goals yet"),
                            subtitle: selectedStatus == .active ? L("Create a goal to turn your future vision into clear steps.") : L("Completed goals will appear here."),
                            colorScheme: .lightOnGlass
                        )
                    } else {
                        LazyVGrid(columns: goalGridColumns, spacing: goalCardGridSpacing) {
                            ForEach(visibleGoals) { goal in
                                GoalSwipeCard(
                                    goal: goal,
                                    onOpen: { selectedGoal = goal },
                                    onEdit: { editingGoal = goal },
                                    onDelete: {
                                        Task { await state.deleteGoal(goal.id) }
                                    }
                                )
                                .onDrag {
                                    LevelUpHaptics.tapIfEnabled()
                                    draggedGoalId = goal.id
                                    return NSItemProvider(object: goal.id as NSString)
                                }
                                .onDrop(
                                    of: [UTType.text],
                                    delegate: GoalDropDelegate(
                                        targetGoal: goal,
                                        visibleGoals: visibleGoals,
                                        draggedGoalId: $draggedGoalId,
                                        onMove: state.reorderGoals
                                    )
                                )
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 170)
            }

            if selectedStatus == .active {
                FloatingAddGoalButton {
                    firstGoalGuidanceStep = 0
                    if levelUpStoreKitPaywallEnabled, !isPro, state.activeGoals.count >= 3 {
                        isShowingPaywall = true
                    } else {
                        isShowingCreateGoal = true
                    }
                }
                .overlay(alignment: .top) {
                    if firstGoalGuidanceStep == 2 {
                        VStack(spacing: 8) {
                            Image(systemName: "arrow.down")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(LevelUpColor.glassText)
                        }
                        .offset(y: -42)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .overlay {
                    if firstGoalGuidanceStep == 2 {
                        Capsule(style: .continuous)
                            .stroke(.white, lineWidth: 2)
                            .shadow(color: .white.opacity(0.52), radius: 14)
                            .padding(-8)
                            .allowsHitTesting(false)
                    }
                }
                .padding(.bottom, 20)
            }
        }
        .onAppear {
            if firstGoalGuidanceStep == 1 {
                firstGoalGuidanceStep = 2
            }
        }
        .background {
            LevelUpAppBackground()
                .ignoresSafeArea()
        }
        .fullScreenCover(isPresented: $isShowingCreateGoal) {
            CreateGoalScreen { goal in
                Task {
                    await state.addGoal(goal)
                    selectedStatus = .active
                    isShowingCreateGoal = false
                }
            } onCancel: {
                isShowingCreateGoal = false
            }
        }
        .fullScreenCover(item: $editingGoal) { goal in
            CreateGoalScreen(initialGoal: goal) { updatedGoal in
                Task {
                    await state.updateGoal(updatedGoal, regenerateMissingTasks: true)
                    editingGoal = nil
                }
            } onCancel: {
                editingGoal = nil
            }
        }
        .fullScreenCover(isPresented: $isShowingPaywall) {
            LevelUpPaywallView()
        }
        .fullScreenCover(item: $selectedGoal) { goal in
            GoalDetailScreen(
                goal: goal,
                tasks: state.tasks.filter { $0.goalId == goal.id }
            ) { updatedGoal in
                Task {
                    await state.updateGoal(updatedGoal, regenerateMissingTasks: true)
                    selectedGoal = nil
                }
            } onToggleTask: { task in
                Task {
                    await state.toggleTask(task)
                }
            } onComplete: {
                Task {
                    if goal.completed {
                        await state.restoreGoal(goal.id)
                    } else {
                        await state.completeGoal(goal.id)
                    }
                    selectedGoal = nil
                }
            } onDelete: {
                Task {
                    await state.deleteGoal(goal.id)
                    selectedGoal = nil
                }
            } onClose: {
                selectedGoal = nil
            }
        }
    }

    private func count(for status: GoalsStatusFilter) -> Int {
        switch status {
        case .active:
            return state.activeGoals.count
        case .completed:
            return state.completedGoals.count
        }
    }

    private var goalGridColumns: [GridItem] {
        [
            GridItem(.flexible(), spacing: goalCardGridSpacing),
            GridItem(.flexible(), spacing: goalCardGridSpacing)
        ]
    }
}

private struct GoalDropDelegate: DropDelegate {
    let targetGoal: Goal
    let visibleGoals: [Goal]
    @Binding var draggedGoalId: String?
    let onMove: ([Goal]) -> Void

    func dropEntered(info: DropInfo) {
        guard let draggedGoalId,
              draggedGoalId != targetGoal.id,
              let fromIndex = visibleGoals.firstIndex(where: { $0.id == draggedGoalId }),
              let toIndex = visibleGoals.firstIndex(where: { $0.id == targetGoal.id }) else { return }

        var reordered = visibleGoals
        let moved = reordered.remove(at: fromIndex)
        reordered.insert(moved, at: toIndex)
        withAnimation(.spring(response: 0.22, dampingFraction: 0.84)) {
            onMove(reordered)
        }
    }

    func performDrop(info: DropInfo) -> Bool {
        draggedGoalId = nil
        return true
    }
}

private struct GoalGlassCard: View {
    let goal: Goal

    var body: some View {
        ZStack(alignment: .bottom) {
            RingProgressView(
                progress: goal.progress,
                label: "\(Int((goal.progress * 100).rounded()))%",
                color: progressColor,
                size: 82,
                trackColor: progressColor.opacity(0.12),
                labelColor: progressColor,
                lineWidth: 4,
                labelFont: .system(size: 18, weight: .regular)
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            .padding(.trailing, 2)
            .padding(.bottom, 6)
            .zIndex(0)

            VStack(alignment: .leading, spacing: 7) {
                HStack(alignment: .top, spacing: 8) {
                    GoalCardCategoryPill(label: goal.category, isDarkCard: isDarkCard)
                    Spacer(minLength: 4)
                    Text(deadlineText)
                        .font(.system(size: 10.5, weight: .regular))
                        .foregroundStyle(textColor.opacity(0.58))
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                }

                Text(goal.title)
                    .font(.system(size: 19, weight: .semibold))
                    .tracking(-0.45)
                    .foregroundStyle(textColor)
                    .lineLimit(3)
                    .minimumScaleFactor(0.66)

                Spacer(minLength: 0)
            }
            .zIndex(1)
        }
        .padding(12)
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(goalCardBackground.opacity(0.72), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(goalBorderColor, lineWidth: goal.tintHex == 0xFFFFFF ? 1.4 : 0)
        )
        .shadow(color: .black.opacity(0.08), radius: 20, y: 10)
    }

    private var deadlineText: String {
        let trimmedTimeline = goal.timeline.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedTimeline.isEmpty { return trimmedTimeline }
        if let dueDate = goal.milestones.compactMap({ $0.dueDate }).max() {
            return dueDate.formatted(date: .abbreviated, time: .omitted)
        }
        return L("No deadline")
    }

    private var goalCardBackground: Color {
        if goal.tintHex == 0xFFFFFF { return .white }
        guard let tintHex = goal.tintHex else { return .white }
        return Color(hex: UInt32(tintHex))
    }

    private var isDarkCard: Bool {
        goal.tintHex == 0x000000 || goal.tintHex == 0x373737
    }

    private var textColor: Color {
        isDarkCard ? .white : LevelUpColor.ink
    }

    private var progressColor: Color {
        isDarkCard ? .white : .black
    }

    private var goalBorderColor: Color {
        goal.tintHex == 0xFFFFFF ? .black.opacity(0.75) : .clear
    }
}

private struct GoalSwipeCard: View {
    let goal: Goal
    let onOpen: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    @State private var dragOffset: CGFloat = 0
    @State private var isShowingActions = false

    var body: some View {
        ZStack(alignment: .trailing) {
            HStack(spacing: 0) {
                actionButton(systemName: "pencil", background: .white.opacity(0.72), foreground: LevelUpColor.ink.opacity(0.86), accessibility: "Edit goal") {
                    closeActions()
                    onEdit()
                }

                actionButton(systemName: "trash", background: LevelUpColor.destructive.opacity(0.88), foreground: LevelUpColor.glassText, accessibility: "Delete goal") {
                    closeActions()
                    onDelete()
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .opacity(isShowingActions || dragOffset < -12 ? 1 : 0)

            Button(action: onOpen) {
                GoalGlassCard(goal: goal)
            }
            .buttonStyle(.plain)
            .offset(x: dragOffset)
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .highPriorityGesture(
            DragGesture(minimumDistance: 18)
                .onChanged { value in
                    let horizontal = value.translation.width
                    let vertical = value.translation.height
                    guard abs(horizontal) > abs(vertical) else { return }
                    if horizontal < 0 {
                        dragOffset = max(horizontal, -88)
                        isShowingActions = true
                    } else if isShowingActions {
                        dragOffset = min(horizontal - 88, 0)
                    }
                }
                .onEnded { value in
                    let horizontal = value.translation.width
                    withAnimation(.spring(response: 0.24, dampingFraction: 0.86)) {
                        if horizontal < -54 {
                            dragOffset = -88
                            isShowingActions = true
                        } else {
                            closeActions()
                        }
                    }
                }
        )
    }

    private func actionButton(systemName: String, background: Color, foreground: Color, accessibility: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(foreground)
                .frame(width: 44)
                .frame(maxHeight: .infinity)
                .background(background, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibility)
    }

    private func closeActions() {
        withAnimation(.spring(response: 0.22, dampingFraction: 0.84)) {
            dragOffset = 0
            isShowingActions = false
        }
    }
}

private struct GoalCardCategoryPill: View {
    let label: String
    var isDarkCard = false

    var body: some View {
        Text(label.uppercased())
            .font(.system(size: 9, weight: .bold))
            .tracking(0.8)
            .foregroundStyle(isDarkCard ? .white.opacity(0.84) : LevelUpColor.ink.opacity(0.72))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(isDarkCard ? .white.opacity(0.12) : .white.opacity(0.48), in: Capsule(style: .continuous))
            .overlay(
                Capsule(style: .continuous)
                    .stroke(isDarkCard ? .white.opacity(0.24) : .black.opacity(0.08), lineWidth: 0.8)
            )
    }
}

private struct FloatingAddGoalButton: View {
    let action: () -> Void

    var body: some View {
        Group {
            if #available(iOS 26.0, *) {
                Button(action: action) {
                    Text(L("Add new goal"))
                        .font(LevelUpFont.body2Emphasized())
                        .padding(.horizontal, 22)
                        .padding(.vertical, 9)
                }
                .buttonStyle(.glassProminent)
                .tint(.white.opacity(0.36))
                .foregroundStyle(LevelUpColor.ink)
                .controlSize(.large)
            } else {
                Button(action: action) {
                    Text(L("Add new goal"))
                        .font(LevelUpFont.body2Emphasized())
                        .foregroundStyle(LevelUpColor.ink)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 9)
                        .background(.ultraThinMaterial, in: Capsule(style: .continuous))
                        .background(.white.opacity(0.24), in: Capsule(style: .continuous))
                        .shadow(color: .black.opacity(0.08), radius: 18, x: 0, y: 10)
                }
                .buttonStyle(.plain)
            }
        }
        .accessibilityLabel(L("Add new goal"))
    }
}

private struct LevelUpPaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("level_up_is_pro") private var isPro = false
    @State private var selectedPlan = "annual"
    @State private var promoCode = ""
    @State private var promoMessage = ""
    @State private var isPurchasing = false
    @State private var isRestoringPurchases = false
    @State private var storeProducts: [String: Product] = [:]

    private var paywallAccentGradient: LinearGradient {
        LinearGradient(
            colors: [
                LevelUpColor.sage,
                Color(red: 92 / 255, green: 128 / 255, blue: 82 / 255),
                Color(red: 140 / 255, green: 170 / 255, blue: 132 / 255)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                paywallHeader
                    .padding(.horizontal, 26)

                Spacer(minLength: 6)

                paywallPlansVisual
                    .padding(.horizontal, 26)

                Spacer(minLength: 6)

                paywallBottomOptions
                    .padding(.horizontal, 26)
                    .padding(.bottom, 24)
            }
        }
        .task {
            LevelUpAnalytics.screen("paywall", class: "LevelUpPaywallView")
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.paywallViewed, [
                "selected_plan": selectedPlan,
                "is_pro": isPro
            ])
            await loadPaywallProducts()
        }
    }

    private var paywallHeader: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(LevelUpColor.ink)
                }
                .buttonStyle(.plain)
            }
            .padding(.top, 62)

            VStack(alignment: .leading, spacing: 18) {
                (Text(L("Level up\n")) + Text(L("your potential.")).italic())
                    .font(LevelUpFont.heading2())
                    .tracking(-1.1)
                    .lineSpacing(-1)
                    .foregroundStyle(LevelUpColor.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }.padding(.top, 24)
        }
    }




    private var paywallPlansVisual: some View {
        VStack(spacing: 34) {
            HStack(spacing: 10) {
                BundledImage(name: "levelup_logo", contentMode: .fit)
                    .frame(width: 128, height: 42)

                Text("PRO")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 13)
                    .padding(.vertical, 7)
                    .background(paywallAccentGradient, in: Capsule(style: .continuous))
            }
            .frame(maxWidth: .infinity)

            VStack(alignment: .leading, spacing: 17) {
                paywallFeature("Unlimited goals", systemImage: "checkmark", color: LevelUpColor.ink.opacity(0.78), isIncluded: true)
                paywallFeature("AI Features", systemImage: "checkmark", color: LevelUpColor.ink.opacity(0.78), isIncluded: true)
                paywallFeature("In-app notifications", systemImage: "checkmark", color: LevelUpColor.ink.opacity(0.78), isIncluded: true)
                paywallFeature("AI Coach Lucy", systemImage: "checkmark", color: LevelUpColor.ink.opacity(0.78), isIncluded: true)
                paywallFeature("Advanced Statistics", systemImage: "checkmark", color: LevelUpColor.ink.opacity(0.78), isIncluded: true)
            }
            .frame(maxWidth: 300, alignment: .leading)
            .padding(.leading, 34)
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 285)
    }

    private var paywallBottomOptions: some View {
        VStack(spacing: 7) {
            Text(L("CHOOSE YOUR PLAN"))
                .font(LevelUpFont.eyebrow())
                .tracking(2.4)
                .foregroundStyle(LevelUpColor.muted)
                .frame(maxWidth: .infinity, alignment: .center)

            VStack(spacing: 8) {
                planOption(
                    title: "Annual",
                    subtitle: "Billed yearly",
                    price: annualDisplayPrice,
                    detail: annualMonthlyEquivalentText,
                    badge: annualSavingsBadge,
                    id: "annual"
                )
                planOption(
                    title: "Monthly",
                    subtitle: "Billed monthly",
                    price: monthlyDisplayPrice,
                    detail: monthlyDetailText,
                    badge: nil,
                    id: "monthly"
                )
            }

            if promoMessage.isEmpty == false {
                Text(promoMessage)
                    .font(LevelUpFont.captionEmphasized())
                    .foregroundStyle(LevelUpColor.ink.opacity(0.78))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            Button {
                Task { await purchaseSelectedPlan() }
            } label: {
                Text(isPurchasing ? "Opening Apple Pay..." : "Continue with Pro")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(
                        .black,
                        in: RoundedRectangle(cornerRadius: 15, style: .continuous)
                    )
            }
            .padding(.top, 20)
            .buttonStyle(.plain)
            .disabled(isPurchasing)

            Button {
                Task { await restorePurchases() }
            } label: {
                Text(isRestoringPurchases ? "Restoring..." : "Restore Purchase")
                    .font(LevelUpFont.body2Emphasized())
                    .foregroundStyle(LevelUpColor.ink.opacity(0.78))
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
            }
            .buttonStyle(.plain)
            .disabled(isPurchasing || isRestoringPurchases)
        }
    }

    private func applyPromoCode() {
        let normalized = promoCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard normalized == levelUpTestPromoCode else {
            promoMessage = "Code not found."
            return
        }

        isPro = true
        promoMessage = "Code applied. Pro unlocked for testing."
        dismiss()
    }

    private var selectedStoreKitProductId: String {
        selectedPlan == "annual" ? levelUpAnnualProductId : levelUpMonthlyProductId
    }

    private var annualProduct: Product? {
        storeProducts[levelUpAnnualProductId]
    }

    private var monthlyProduct: Product? {
        storeProducts[levelUpMonthlyProductId]
    }

    private var annualDisplayPrice: String {
        annualProduct?.displayPrice ?? "$39.99"
    }

    private var monthlyDisplayPrice: String {
        monthlyProduct?.displayPrice ?? "$5.99"
    }

    private var monthlyDetailText: String {
        "/month"
    }

    private var annualMonthlyEquivalentText: String {
        let monthlyEquivalent = (annualProduct?.price ?? Decimal(999)) / Decimal(12)
        if let annualProduct {
            return "\(annualProduct.priceFormatStyle.format(monthlyEquivalent))/month"
        }
        return "\(localizedCurrency(monthlyEquivalent))/month"
    }

    private var annualSavingsBadge: String {
        let annual = annualProduct?.price ?? Decimal(999)
        let monthly = monthlyProduct?.price ?? Decimal(149)
        let yearlyMonthlyTotal = monthly * Decimal(12)
        guard yearlyMonthlyTotal > 0 else { return "Save 44%" }

        let savedFraction = max(Decimal(0), Decimal(1) - (annual / yearlyMonthlyTotal))
        let percent = NSDecimalNumber(decimal: savedFraction * Decimal(100)).rounding(accordingToBehavior: nil).intValue
        return "Save \(percent)%"
    }

    private func loadPaywallProducts() async {
        do {
            let products = try await LevelUpStoreKitService.products()
            storeProducts = Dictionary(uniqueKeysWithValues: products.map { ($0.id, $0) })
        } catch {
            storeProducts = [:]
        }
    }

    private func localizedCurrency(_ value: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = .current
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 0

        return formatter.string(from: NSDecimalNumber(decimal: value)) ?? "\(NSDecimalNumber(decimal: value))"
    }

    private func purchaseSelectedPlan() async {
        guard isPurchasing == false else { return }
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.purchaseStarted, [
            "plan": selectedPlan,
            "product_id": selectedStoreKitProductId
        ])
        isPurchasing = true
        promoMessage = ""
        defer { isPurchasing = false }

        do {
            guard let product = try await LevelUpStoreKitService.products().first(where: { $0.id == selectedStoreKitProductId }) else {
                promoMessage = "This subscription is not available yet. Check the product ID in App Store Connect."
                return
            }

            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                switch verification {
                case .verified(let transaction):
                    await transaction.finish()
                    isPro = true
                    LevelUpAnalytics.log(LevelUpAnalyticsEvent.purchaseCompleted, [
                        "plan": selectedPlan,
                        "product_id": product.id
                    ])
                    dismiss()
                case .unverified:
                    LevelUpAnalytics.log(LevelUpAnalyticsEvent.purchaseFailed, [
                        "plan": selectedPlan,
                        "reason": "unverified"
                    ])
                    promoMessage = "Purchase could not be verified."
                }
            case .pending:
                promoMessage = "Purchase is pending approval."
            case .userCancelled:
                LevelUpAnalytics.log(LevelUpAnalyticsEvent.purchaseFailed, [
                    "plan": selectedPlan,
                    "reason": "user_cancelled"
                ])
                promoMessage = ""
            @unknown default:
                LevelUpAnalytics.log(LevelUpAnalyticsEvent.purchaseFailed, [
                    "plan": selectedPlan,
                    "reason": "unknown"
                ])
                promoMessage = "Purchase could not be completed."
            }
        } catch {
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.purchaseFailed, [
                "plan": selectedPlan,
                "reason": "storekit_error"
            ])
            promoMessage = "Purchase is not available right now."
        }
    }

    private func restorePurchases() async {
        guard isRestoringPurchases == false else { return }
        isRestoringPurchases = true
        promoMessage = ""
        defer { isRestoringPurchases = false }

        do {
            if try await LevelUpStoreKitService.restorePurchases() {
                isPro = true
                LevelUpAnalytics.log(LevelUpAnalyticsEvent.purchaseRestored, [
                    "source": "paywall"
                ])
                promoMessage = "Purchase restored."
                dismiss()
            } else {
                promoMessage = "No active Pro purchase was found."
            }
        } catch {
            promoMessage = "Restore is not available right now."
        }
    }

    private func planSummaryCard(title: String, headline: String, subtitle: String, included: [String], excluded: [String], isHighlighted: Bool) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Text(title)
                    .font(LevelUpFont.eyebrow())
                    .tracking(1.7)
                    .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                if isHighlighted {
                    Text(L("Most popular"))
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.78))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(LevelUpColor.sage.opacity(0.24), in: Capsule(style: .continuous))
                }
            }

            Circle()
                .fill(.white.opacity(0.36))
                .frame(width: 58, height: 58)
                .overlay {
                    Image(systemName: isHighlighted ? "star.fill" : "leaf")
                        .font(.system(size: 23, weight: .semibold))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.72))
                }

            VStack(alignment: .leading, spacing: 6) {
                Text(headline)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(LevelUpColor.ink)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                Text(subtitle)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(LevelUpColor.muted)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
            }

            VStack(alignment: .leading, spacing: 11) {
                ForEach(included, id: \.self) { item in
                    paywallFeature(item, systemImage: "checkmark.circle.fill", color: LevelUpColor.ink.opacity(0.76), isIncluded: true)
                }
                ForEach(excluded, id: \.self) { item in
                    paywallFeature(item, systemImage: "xmark.circle.fill", color: .gray.opacity(0.48), isIncluded: false)
                }
            }
            .padding(.top, 2)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(isHighlighted ? .white.opacity(0.24) : .white.opacity(0.06), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(.white.opacity(0.74), lineWidth: 1))
    }

    private func paywallFeature(_ text: String, systemImage: String, color: Color, isIncluded: Bool) -> some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(color)
                .frame(width: 18)
            Text(text)
                .font(.system(size: 18, weight: isIncluded ? .semibold : .regular))
                .foregroundStyle(isIncluded ? LevelUpColor.ink : LevelUpColor.muted)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func planOption(title: String, subtitle: String, price: String, detail: String, badge: String?, id: String) -> some View {
        Button {
            selectedPlan = id
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.paywallPlanSelected, [
                "plan": id
            ])
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 6) {
                        Text(title)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink)
                        if let badge {
                            Text(badge)
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                                .fixedSize(horizontal: true, vertical: false)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(paywallAccentGradient, in: Capsule(style: .continuous))
                                .offset(x: 4)
                        }
                    }
                    Text(subtitle)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(LevelUpColor.muted)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 6) {
                    Text(price)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(LevelUpColor.ink)
                    if detail.isEmpty == false {
                        Text(detail)
                            .font(.system(size: 13, weight: .regular))
                            .foregroundStyle(LevelUpColor.muted)
                    }
                }

                Image(systemName: selectedPlan == id ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(selectedPlan == id ? LevelUpColor.ink.opacity(0.78) : LevelUpColor.muted.opacity(0.42))
                    .padding(.leading, 8)
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background(.white.opacity(selectedPlan == id ? 0.22 : 0.06), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(selectedPlan == id ? LevelUpColor.sage : LevelUpColor.sage.opacity(0.35), lineWidth: selectedPlan == id ? 2 : 1)
                    .shadow(color: selectedPlan == id ? .white.opacity(0.62) : .clear, radius: 8)
            )
            .shadow(color: selectedPlan == id ? .white.opacity(0.24) : .clear, radius: 18, y: 0)
        }
        .buttonStyle(.plain)
    }
}

private struct CategoryPill: View {
    let label: String

    var body: some View {
        Text(label.uppercased())
            .font(LevelUpFont.pill())
            .tracking(1)
            .foregroundStyle(LevelUpColor.ink.opacity(0.74))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(.white.opacity(0.16), in: Capsule(style: .continuous))
            .overlay(
                Capsule(style: .continuous)
                    .stroke(.white.opacity(0.68), lineWidth: 1)
            )
    }
}

private enum TaskScheduleMode: String, CaseIterable, Identifiable {
    case oneTime = "One time"
    case daily = "Every day"
    case weekdays = "Selected days"

    var id: String { rawValue }
}

private struct DailyTaskCreation {
    let newGoal: Goal?
    let tasks: [DailyTask]
}

private struct GoalTaskDraft: Identifiable {
    var id = UUID().uuidString
    var title = ""
    var subtitle = ""
    var scheduleMode: TaskScheduleMode = .oneTime
    var dueDate = Date()
    var hasSpecificTime = false
    var taskTime = Date()
    var repeatWeekdays: Set<Int> = []
    var completed = false
}

private struct LevelUpSwitchControl: View {
    let isOn: Bool

    var body: some View {
        Capsule(style: .continuous)
            .fill(isOn ? LevelUpColor.ink.opacity(0.92) : Color.black.opacity(0.26))
            .frame(width: 58, height: 32)
            .overlay(alignment: isOn ? .trailing : .leading) {
                Circle()
                    .fill(.white)
                    .frame(width: 28, height: 28)
                    .padding(2)
                    .shadow(color: .black.opacity(0.12), radius: 2, x: 0, y: 1)
            }
            .overlay(
                Capsule(style: .continuous)
                    .stroke(.white.opacity(0.38), lineWidth: 1)
            )
            .animation(.spring(response: 0.22, dampingFraction: 0.88), value: isOn)
    }
}

private struct WeekdaySelectionRow: View {
    @Binding var selectedWeekdays: Set<Int>
    private let weekdays = [(1, "M"), (2, "T"), (3, "W"), (4, "T"), (5, "F"), (6, "S"), (7, "S")]

    var body: some View {
        HStack(spacing: 8) {
            ForEach(weekdays, id: \.0) { weekday, label in
                Button {
                    if selectedWeekdays.contains(weekday) {
                        selectedWeekdays.remove(weekday)
                    } else {
                        selectedWeekdays.insert(weekday)
                    }
                } label: {
                    Text(label)
                        .font(LevelUpFont.captionEmphasized())
                        .foregroundStyle(selectedWeekdays.contains(weekday) ? .white : LevelUpColor.ink)
                        .frame(width: 34, height: 34)
                        .background(
                            selectedWeekdays.contains(weekday) ? LevelUpColor.sage : LevelUpColor.cream,
                            in: Circle()
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct AddTaskScreen: View {
    let selectedDate: Date
    let goals: [Goal]
    let lifeAreas: [String]
    let onSave: (DailyTaskCreation) -> Void
    let onCancel: () -> Void

    @State private var title = ""
    @State private var subtitle = ""
    @State private var selectedGoalId = ""
    @State private var newGoalTitle = ""
    @State private var category = "Health"
    @State private var plannedFor: Date
    @State private var hasTaskTime = false
    @State private var taskTime: Date
    @State private var hasTaskEndTime = false
    @State private var taskEndTime: Date
    @State private var repeatEndDate: Date
    @State private var scheduleMode: TaskScheduleMode = .oneTime
    @State private var repeatWeekdays: Set<Int> = []
    @State private var validationMessage = ""

    private let noGoalId = "__no_goal__"
    private let newGoalId = "__new_goal__"
    private let isTaskEndTimeUIVisible = false
    private var categories: [String] {
        uniqueLifeAreas(lifeAreas + ["Health", "Finance", "Personal", "Career", "Relationships"] + goals.map(\.category))
    }

    init(
        selectedDate: Date,
        goals: [Goal],
        lifeAreas: [String],
        onSave: @escaping (DailyTaskCreation) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.selectedDate = selectedDate
        self.goals = goals
        self.lifeAreas = lifeAreas
        self.onSave = onSave
        self.onCancel = onCancel
        _plannedFor = State(initialValue: selectedDate)
        _taskTime = State(initialValue: Date())
        _taskEndTime = State(initialValue: Date())
        _repeatEndDate = State(initialValue: Calendar.current.date(byAdding: .month, value: 1, to: selectedDate) ?? selectedDate)
        _selectedGoalId = State(initialValue: "__no_goal__")
        _category = State(initialValue: lifeAreas.first ?? goals.first?.category ?? "Health")
    }

    private func uniqueLifeAreas(_ values: [String]) -> [String] {
        var seen: [String] = []
        for value in values {
            let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
            guard trimmed.isEmpty == false else { continue }
            if seen.contains(where: { $0.caseInsensitiveCompare(trimmed) == .orderedSame }) == false {
                seen.append(trimmed)
            }
        }
        return seen
    }

    private var goalsForSelectedCategory: [Goal] {
        goals.filter { $0.category.caseInsensitiveCompare(category) == .orderedSame }
    }

    private func ensureGoalMatchesCategory() {
        guard selectedGoalId != noGoalId && selectedGoalId != newGoalId else { return }
        if goalsForSelectedCategory.contains(where: { $0.id == selectedGoalId }) == false {
            selectedGoalId = noGoalId
        }
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ScreenCloseSaveHeader(title: "Add daily task", onClose: onCancel, onSave: save)

                    GlassPanel {
                        VStack(alignment: .leading, spacing: 16) {
                            Text(L("Task title"))
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.5)
                                .foregroundStyle(LevelUpColor.muted)

                            TextField(L("Read a book"), text: $title)
                                .font(LevelUpFont.body1())
                                .textInputAutocapitalization(.sentences)
                                .padding(14)
                                .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
/*
                            TextField(L("Description"), text: $subtitle)
                                .font(LevelUpFont.body1())
                                .textInputAutocapitalization(.sentences)
                                .padding(14)
                                .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
*/
                            Text(L("Life area"))
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.5)
                                .foregroundStyle(LevelUpColor.muted)

                            LifeAreaSelectionPills(categories: categories, selected: $category)
                                .onChange(of: category) { _, _ in
                                    ensureGoalMatchesCategory()
                                }

                            Picker(L("Goal"), selection: $selectedGoalId) {
                                Text(L("No goal")).tag(noGoalId)
                                if goalsForSelectedCategory.isEmpty == false {
                                    ForEach(goalsForSelectedCategory) { goal in
                                        Text(goal.title).tag(goal.id)
                                    }
                                }
                                Text(L("Create new goal")).tag(newGoalId)
                            }
                            .pickerStyle(.menu)
                            .font(LevelUpFont.body1())
                            .foregroundStyle(LevelUpColor.ink)
                            .tint(LevelUpColor.ink)
                            .onChange(of: selectedGoalId) { _, newValue in
                                if let goal = goals.first(where: { $0.id == newValue }) {
                                    category = goal.category
                                }
                            }

                            if selectedGoalId == newGoalId {
                                TextField(L("New goal name"), text: $newGoalTitle)
                                    .font(LevelUpFont.body1())
                                    .textInputAutocapitalization(.sentences)
                                    .padding(14)
                                    .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }

                            DatePicker(L("Date"), selection: $plannedFor, displayedComponents: .date)
                                .font(LevelUpFont.body1())
                                .foregroundStyle(LevelUpColor.ink)
                                .tint(LevelUpColor.ink)

                            Toggle("Set specific time", isOn: $hasTaskTime)
                                .font(LevelUpFont.body1Emphasized())
                                .foregroundStyle(LevelUpColor.ink)
                                .tint(LevelUpColor.ink)

                            if hasTaskTime {
                                DatePicker(L("Start time"), selection: $taskTime, displayedComponents: .hourAndMinute)
                                    .font(LevelUpFont.body1())
                                    .foregroundStyle(LevelUpColor.ink)
                                    .tint(LevelUpColor.ink)

                                if isTaskEndTimeUIVisible {
                                    Toggle("Set end time", isOn: $hasTaskEndTime)
                                        .font(LevelUpFont.body1Emphasized())
                                        .foregroundStyle(LevelUpColor.ink)
                                        .tint(LevelUpColor.ink)

                                    if hasTaskEndTime {
                                        DatePicker(L("End time"), selection: $taskEndTime, displayedComponents: .hourAndMinute)
                                            .font(LevelUpFont.body1())
                                            .foregroundStyle(LevelUpColor.ink)
                                            .tint(LevelUpColor.ink)
                                    }
                                }
                            }

                            Picker(L("Schedule"), selection: $scheduleMode) {
                                ForEach(TaskScheduleMode.allCases) { mode in
                                    Text(mode.rawValue).tag(mode)
                                }
                            }
                            .pickerStyle(.segmented)

                            if scheduleMode == .weekdays {
                                WeekdaySelectionRow(selectedWeekdays: $repeatWeekdays)
                            }

                            if scheduleMode != .oneTime {
                                DatePicker(L("Ends on"), selection: $repeatEndDate, in: plannedFor..., displayedComponents: .date)
                                    .font(LevelUpFont.body1())
                                    .foregroundStyle(LevelUpColor.ink)
                                    .tint(LevelUpColor.ink)
                            }

                            if validationMessage.isEmpty == false {
                                Text(validationMessage)
                                    .font(LevelUpFont.captionEmphasized())
                                    .foregroundStyle(LevelUpColor.destructive)
                            }
                        }
                    }

                    PrimaryGlassSaveButton(title: "Create task", action: save)
                }
                .padding(22)
                .padding(.bottom, 40)
            }
        }
    }

    private func save() {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleanTitle.isEmpty == false else {
            validationMessage = "Add a task title first."
            return
        }
        if scheduleMode == .weekdays && repeatWeekdays.isEmpty {
            validationMessage = "Choose at least one repeat day."
            return
        }
        let selectedGoal = goals.first(where: { $0.id == selectedGoalId })
        let cleanGoalTitle = newGoalTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        if selectedGoalId == newGoalId && cleanGoalTitle.isEmpty {
            validationMessage = "Add a new goal name or choose No goal."
            return
        }

        let createdGoalId = UUID().uuidString
        let goalId = selectedGoal?.id ?? (selectedGoalId == newGoalId ? createdGoalId : nil)
        let weekdays = scheduleMode == .daily ? Array(1...7) : repeatWeekdays.sorted()
        let baseDates = scheduleMode == .oneTime
            ? [Calendar.current.startOfDay(for: plannedFor)]
            : scheduledDates(start: plannedFor, end: repeatEndDate, weekdays: weekdays)
        let dates = hasTaskTime ? baseDates.map { dateByApplyingTaskTime(from: taskTime, to: $0) } : baseDates
        guard dates.isEmpty == false else {
            validationMessage = "Choose a repeat end date that includes at least one task day."
            return
        }
        let groupId = dates.count > 1 ? "manual_\(UUID().uuidString)" : nil
        let cleanSubtitle = subtitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let createdTasks = dates.enumerated().map { index, date in
            DailyTask(
                id: UUID().uuidString,
                title: cleanTitle,
                subtitle: cleanSubtitle,
                category: selectedGoal?.category ?? category,
                completed: false,
                goalId: goalId,
                plannedFor: date,
                dueDate: date,
                repeatGroupId: groupId,
                repeatIndex: index + 1,
                repeatTotal: dates.count,
                repeatWeekdays: weekdays,
                completedAt: nil,
                endTime: hasTaskTime && hasTaskEndTime ? dateByApplyingTaskTime(from: taskEndTime, to: Calendar.current.startOfDay(for: date)) : nil
            )
        }

        let newGoal: Goal?
        if selectedGoalId == newGoalId {
            let deadline = dates.last ?? plannedFor
            newGoal = Goal(
                id: createdGoalId,
                category: category,
                title: cleanGoalTitle,
                detail: cleanTitle,
                progress: 0,
                vision: "",
                timeline: deadline.formatted(date: .abbreviated, time: .omitted),
                completed: false,
                milestones: [
                    Milestone(
                        id: UUID().uuidString,
                        title: cleanTitle,
                        subtitle: cleanSubtitle,
                        completed: false,
                        dueDate: deadline,
                        repeatsDaily: scheduleMode == .daily,
                        repeatWeekdays: scheduleMode == .weekdays ? weekdays : []
                    )
                ],
                startedAt: Date(),
                completedAt: nil,
                paused: false
            )
        } else {
            newGoal = nil
        }
        onSave(DailyTaskCreation(newGoal: newGoal, tasks: createdTasks))
    }

    private func scheduledDates(start: Date, end: Date, weekdays: [Int]) -> [Date] {
        let calendar = Calendar.current
        let normalized = calendar.startOfDay(for: start)
        let normalizedEnd = calendar.startOfDay(for: end)
        guard weekdays.isEmpty == false else { return [normalized] }
        let selected = Set(weekdays)
        var dates: [Date] = []
        var cursor = normalized
        while cursor <= normalizedEnd {
            let systemWeekday = calendar.component(.weekday, from: cursor)
            let mondayBasedWeekday = systemWeekday == 1 ? 7 : systemWeekday - 1
            if selected.contains(mondayBasedWeekday) {
                dates.append(cursor)
            }
            cursor = calendar.date(byAdding: .day, value: 1, to: cursor) ?? cursor.addingTimeInterval(86_400)
        }
        return dates
    }
}

private struct ScreenCloseSaveHeader: View {
    let title: String
    let onClose: () -> Void
    let onSave: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(LevelUpColor.ink)
                        .frame(width: 44, height: 44)
                        .background(.ultraThinMaterial, in: Circle())
                }
                .buttonStyle(.plain)

                Spacer()

                Button(L("Save"), action: onSave)
                    .font(LevelUpFont.body1Emphasized())
                    .foregroundStyle(LevelUpColor.ink)
            }

            Text(title)
                .font(LevelUpFont.titleLarge())
                .foregroundStyle(LevelUpColor.ink)
        }
        .padding(.top, 22)
    }
}

private struct PrimaryGlassSaveButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(LevelUpFont.body1Emphasized())
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(.black, in: Capsule(style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

private struct CreateGoalScreen: View {
    @EnvironmentObject private var state: LevelUpAppState
    @AppStorage("level_up_is_pro") private var isPro = false
    let initialGoal: Goal?
    let onSave: (Goal) -> Void
    let onCancel: () -> Void

    @State private var title = ""
    @State private var category = "Health"
    @State private var deadline = Calendar.current.startOfDay(for: Date())
    @State private var taskDrafts: [GoalTaskDraft] = []
    @State private var validationMessage = ""
    @State private var didHydrate = false
    @State private var isShowingAiOptions = false
    @State private var isShowingPaywall = false
    @State private var isGeneratingAiPlan = false
    @State private var selectedGoalTintHex: Int? = nil

    private let defaultCategories = ["Health", "Finance", "Personal", "Career", "Relationships"]

    private var availableCategories: [String] {
        let selectedAreas = state.user.areaVisions.keys
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.isEmpty == false }

        let source = selectedAreas.isEmpty ? defaultCategories : selectedAreas
        var ordered = defaultCategories.filter { source.contains($0) }
        ordered.append(contentsOf: source.filter { area in
            ordered.contains(where: { $0.caseInsensitiveCompare(area) == .orderedSame }) == false
        }.sorted())

        let currentCategory = initialGoal?.category ?? category
        if currentCategory.isEmpty == false,
           ordered.contains(where: { $0.caseInsensitiveCompare(currentCategory) == .orderedSame }) == false {
            ordered.append(currentCategory)
        }

        return ordered.isEmpty ? defaultCategories : ordered
    }

    private var goalDeadlineRange: ClosedRange<Date> {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let selectedDeadline = calendar.startOfDay(for: deadline)
        let earliestTaskDate = taskDrafts
            .map { calendar.startOfDay(for: $0.dueDate) }
            .min() ?? selectedDeadline
        let latestAllowedDate = calendar.date(byAdding: .year, value: 10, to: today) ?? today
        let lowerBound = [today, selectedDeadline, earliestTaskDate].min() ?? today
        let upperBound = [latestAllowedDate, selectedDeadline].max() ?? latestAllowedDate
        return lowerBound...upperBound
    }

    private func taskDueDateRange(for index: Int) -> ClosedRange<Date> {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let selectedTaskDate = taskDrafts.indices.contains(index)
            ? calendar.startOfDay(for: taskDrafts[index].dueDate)
            : calendar.startOfDay(for: deadline)
        let deadlineDate = calendar.startOfDay(for: deadline)
        let lowerBound = [today, selectedTaskDate, deadlineDate].min() ?? today
        let upperBound = [today, selectedTaskDate, deadlineDate].max() ?? deadlineDate
        return lowerBound...upperBound
    }

    init(initialGoal: Goal? = nil, onSave: @escaping (Goal) -> Void, onCancel: @escaping () -> Void) {
        self.initialGoal = initialGoal
        self.onSave = onSave
        self.onCancel = onCancel
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()
            Color.black.opacity(0.10)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        Spacer()
                        Button {
                            onCancel()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                                .frame(width: 48, height: 48)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 44)

                    Text(initialGoal == nil ? "Add new goal" : "Edit goal")
                        .font(LevelUpFont.heading2())
                        .tracking(-1.1)
                        .foregroundStyle(LevelUpColor.ink)
                        .padding(.top, 18)

                    Text(L("Turn one intention into clear daily action."))
                        .font(LevelUpFont.body())
                        .italic()
                        .foregroundStyle(LevelUpColor.ink.opacity(0.72))
                        .padding(.top, -14)

                    Rectangle()
                        .fill(LevelUpColor.ink.opacity(0.30))
                        .frame(width: 44, height: 1.4)
                        .padding(.top, 10)

                    VStack(alignment: .leading, spacing: 16) {
                            Text(L("Goal name"))
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.5)
                                .foregroundStyle(LevelUpColor.muted)

                            TextField(L("Run 5 km"), text: $title)
                                .font(LevelUpFont.body1())
                                .textInputAutocapitalization(.sentences)
                                .padding(14)
                                .background(.white.opacity(0.42), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(.white.opacity(0.50), lineWidth: 1))

                            Text(L("Life area"))
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.5)
                                .foregroundStyle(LevelUpColor.muted)

                            LifeAreaSelectionPills(categories: availableCategories, selected: $category)
                            .onAppear(perform: ensureValidCategory)
                            .onChange(of: state.user.areaVisions) { _, _ in
                                ensureValidCategory()
                            }

                            DatePicker(L("Deadline"), selection: $deadline, in: goalDeadlineRange, displayedComponents: .date)
                                .font(LevelUpFont.body1())
                                .tint(LevelUpColor.ink)
                                .padding(14)
                                .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                            Divider()
                                .overlay(.white.opacity(0.42))
                                .padding(.vertical, 2)

                            Text(L("Card color"))
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.5)
                                .foregroundStyle(LevelUpColor.muted)

                            LazyVGrid(columns: levelUpCardColorGridColumns, spacing: levelUpCardColorGridSpacing) {
                                ForEach(levelUpCardColorOptions) { option in
                                    Button {
                                        selectedGoalTintHex = option.hex
                                    } label: {
                                        Circle()
                                            .fill(option.color)
                                            .frame(width: levelUpCardColorSwatchSize, height: levelUpCardColorSwatchSize)
                                            .overlay(
                                                Circle()
                                                    .stroke(isTintSelected(option.hex, selectedGoalTintHex) ? LevelUpColor.ink : .white.opacity(0.82), lineWidth: isTintSelected(option.hex, selectedGoalTintHex) ? 2 : 1)
                                            )
                                            .overlay {
                                                if isTintSelected(option.hex, selectedGoalTintHex) {
                                                    Image(systemName: "checkmark")
                                                        .font(.system(size: 10, weight: .bold))
                                                        .foregroundStyle(isLightTint(option.hex) ? LevelUpColor.ink : .white)
                                                }
                                            }
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel(option.name)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .center)

                            taskPlanSection

                            if validationMessage.isEmpty == false {
                                Text(validationMessage)
                                    .font(LevelUpFont.captionEmphasized())
                                    .foregroundStyle(LevelUpColor.destructive)
                            }
                    }

                    PrimaryGlassSaveButton(title: initialGoal == nil ? "Create goal" : "Save changes", action: save)
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 40)
            }
            .scrollDismissesKeyboard(.interactively)
            .simultaneousGesture(TapGesture().onEnded { dismissKeyboard() })
        }
        .onAppear(perform: hydrateIfNeeded)
        .sheet(isPresented: $isShowingAiOptions) {
            AiPlanOptionsSheet { selectedDate, hasSpecificTime, selectedTime, scheduleMode, weekdays in
                isShowingAiOptions = false
                generateAiPlan(
                    selectedDate: selectedDate,
                    hasSpecificTime: hasSpecificTime,
                    selectedTime: selectedTime,
                    scheduleMode: scheduleMode,
                    weekdays: weekdays
                )
            } onCancel: {
                isShowingAiOptions = false
            }
            .presentationDetents([.height(520)])
            .presentationBackground(.ultraThinMaterial)
        }
        .fullScreenCover(isPresented: $isShowingPaywall) {
            LevelUpPaywallView()
        }
    }

    private var taskPlanSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(L("Task plan"))
                    .font(LevelUpFont.eyebrow())
                    .tracking(1.5)
                    .foregroundStyle(LevelUpColor.muted)
                Spacer()
                Button {
                    if isPro || !levelUpStoreKitPaywallEnabled {
                        isShowingAiOptions = true
                    } else {
                        isShowingPaywall = true
                    }
                } label: {
                    Label(isGeneratingAiPlan ? "Drafting..." : "Generate with AI", systemImage: "sparkles")
                        .font(LevelUpFont.captionEmphasized())
                        .foregroundStyle(LevelUpColor.ink)
                }
                .buttonStyle(.bordered)
                .disabled(isGeneratingAiPlan)
            }

            VStack(alignment: .leading, spacing: 14) {
                Button {
                    setTaskPlanEnabled(taskDrafts.isEmpty)
                } label: {
                    HStack(spacing: 12) {
                        Text(L("Add Task"))
                            .font(LevelUpFont.body1Emphasized())
                            .foregroundStyle(LevelUpColor.ink)

                        Spacer()

                        LevelUpSwitchControl(isOn: taskDrafts.isEmpty == false)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L("Add Task"))
                .accessibilityValue(taskDrafts.isEmpty ? "Off" : "On")

                if taskDrafts.isEmpty == false {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(Array(taskDrafts.indices), id: \.self) { index in
                            taskDraftEditor(index)
                        }

                        Button {
                            taskDrafts.append(GoalTaskDraft(dueDate: deadline))
                        } label: {
                            Label(L("Add another task"), systemImage: "plus.circle")
                                .font(LevelUpFont.body1Emphasized())
                                .foregroundStyle(LevelUpColor.ink)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                                .background(.white.opacity(0.34), in: Capsule(style: .continuous))
                                .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.54), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func setTaskPlanEnabled(_ isEnabled: Bool) {
        withAnimation(.spring(response: 0.24, dampingFraction: 0.88)) {
            if isEnabled {
                taskDrafts = taskDrafts.isEmpty ? [GoalTaskDraft(dueDate: deadline)] : taskDrafts
            } else {
                taskDrafts.removeAll()
            }
        }
    }

    private func taskDraftEditor(_ index: Int) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(L("Task %d", index + 1))
                    .font(LevelUpFont.captionEmphasized())
                    .foregroundStyle(LevelUpColor.muted)
                Spacer()
                Button {
                    taskDrafts.remove(at: index)
                } label: {
                    Image(systemName: "trash")
                        .foregroundStyle(LevelUpColor.destructive)
                }
                .buttonStyle(.plain)
            }

            TextField(L("Task title"), text: $taskDrafts[index].title)
                .font(LevelUpFont.body1())
                .textInputAutocapitalization(.sentences)
                .padding(14)
                .background(.white.opacity(0.32), in: RoundedRectangle(cornerRadius: 15, style: .continuous))

            TextField(L("Description"), text: $taskDrafts[index].subtitle)
                .font(LevelUpFont.body1())
                .textInputAutocapitalization(.sentences)
                .padding(14)
                .background(.white.opacity(0.24), in: RoundedRectangle(cornerRadius: 15, style: .continuous))

            Picker(L("Task schedule"), selection: $taskDrafts[index].scheduleMode) {
                ForEach(TaskScheduleMode.allCases) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)

            if taskDrafts[index].scheduleMode == .oneTime {
                DatePicker(L("Task date"), selection: $taskDrafts[index].dueDate, in: taskDueDateRange(for: index), displayedComponents: .date)
                    .font(LevelUpFont.body1())
                    .foregroundStyle(LevelUpColor.ink)
                    .tint(LevelUpColor.ink)
            } else if taskDrafts[index].scheduleMode == .daily {
                DatePicker(L("Ends on"), selection: $taskDrafts[index].dueDate, in: taskDueDateRange(for: index), displayedComponents: .date)
                    .font(LevelUpFont.body1())
                    .foregroundStyle(LevelUpColor.ink)
                    .tint(LevelUpColor.ink)
            } else if taskDrafts[index].scheduleMode == .weekdays {
                WeekdaySelectionRow(selectedWeekdays: $taskDrafts[index].repeatWeekdays)
                DatePicker(L("Ends on"), selection: $taskDrafts[index].dueDate, in: taskDueDateRange(for: index), displayedComponents: .date)
                    .font(LevelUpFont.body1())
                    .foregroundStyle(LevelUpColor.ink)
                    .tint(LevelUpColor.ink)
            }

            Button {
                withAnimation(.spring(response: 0.22, dampingFraction: 0.88)) {
                    taskDrafts[index].hasSpecificTime.toggle()
                }
            } label: {
                HStack(spacing: 12) {
                    Text(L("Set specific time"))
                        .font(LevelUpFont.body1Emphasized())
                        .foregroundStyle(LevelUpColor.ink)

                    Spacer()

                    LevelUpSwitchControl(isOn: taskDrafts[index].hasSpecificTime)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(L("Set specific time"))
            .accessibilityValue(taskDrafts[index].hasSpecificTime ? "On" : "Off")

            if taskDrafts[index].hasSpecificTime {
                DatePicker(L("Task time"), selection: $taskDrafts[index].taskTime, displayedComponents: .hourAndMinute)
                    .font(LevelUpFont.body1())
                    .foregroundStyle(LevelUpColor.ink)
                    .tint(LevelUpColor.ink)
                    .padding(12)
                    .background(.white.opacity(0.24), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
            }
        }
        .padding(14)
        .background(.white.opacity(0.28), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(.white.opacity(0.40), lineWidth: 1))
    }

    private func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private func ensureValidCategory() {
        guard availableCategories.contains(category) == false else { return }
        category = initialGoal?.category ?? availableCategories.first ?? "Health"
    }

    private func dueDate(for draft: GoalTaskDraft) -> Date {
        let calendar = Calendar.current
        let draftDay = calendar.startOfDay(for: draft.dueDate)
        let deadlineDay = calendar.startOfDay(for: deadline)
        let clampedDay = min(draftDay, deadlineDay)
        guard draft.hasSpecificTime else { return clampedDay }
        return dateByApplyingTaskTime(from: draft.taskTime, to: clampedDay)
    }

    private func save() {
        ensureValidCategory()
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleanTitle.isEmpty == false else {
            validationMessage = "Add a goal name first."
            return
        }
        if taskDrafts.contains(where: { $0.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) {
            validationMessage = "Add a title for every task."
            return
        }
        if taskDrafts.contains(where: { $0.scheduleMode == .weekdays && $0.repeatWeekdays.isEmpty }) {
            validationMessage = "Choose at least one repeat day."
            return
        }

        let existingMilestones = Dictionary(uniqueKeysWithValues: (initialGoal?.milestones ?? []).map { ($0.id, $0) })
        let milestones = taskDrafts.map { draft in
            let existing = existingMilestones[draft.id]
            return Milestone(
                id: draft.id,
                title: draft.title.trimmingCharacters(in: .whitespacesAndNewlines),
                subtitle: draft.subtitle.trimmingCharacters(in: .whitespacesAndNewlines),
                completed: existing?.completed ?? draft.completed,
                dueDate: dueDate(for: draft),
                repeatsDaily: draft.scheduleMode == .daily,
                repeatWeekdays: draft.scheduleMode == .weekdays ? draft.repeatWeekdays.sorted() : []
            )
        }
        let firstTaskTitle = milestones.first?.title ?? "Not started"
        let goal = Goal(
            id: initialGoal?.id ?? UUID().uuidString,
            category: category,
            title: cleanTitle,
            detail: firstTaskTitle,
            progress: initialGoal?.progress ?? 0,
            vision: initialGoal?.vision ?? "",
            timeline: deadline.formatted(date: .abbreviated, time: .omitted),
            completed: initialGoal?.completed ?? false,
            milestones: milestones,
            startedAt: initialGoal?.startedAt,
            completedAt: initialGoal?.completedAt,
            paused: initialGoal?.paused ?? false,
            tintHex: selectedGoalTintHex
        )
        onSave(goal)
    }

    private func hydrateIfNeeded() {
        guard didHydrate == false, let initialGoal else { return }
        didHydrate = true
        title = initialGoal.title
        category = initialGoal.category
        selectedGoalTintHex = initialGoal.tintHex
        if let dueDate = initialGoal.milestones.compactMap(\.dueDate).max() {
            deadline = dueDate
        }
        taskDrafts = initialGoal.milestones.map { milestone in
            GoalTaskDraft(
                id: milestone.id,
                title: milestone.title,
                subtitle: milestone.subtitle,
                scheduleMode: milestone.repeatsDaily ? .daily : (milestone.repeatWeekdays.isEmpty ? .oneTime : .weekdays),
                dueDate: milestone.dueDate ?? deadline,
                hasSpecificTime: hasSpecificTaskTime(milestone.dueDate),
                taskTime: milestone.dueDate ?? Date(),
                repeatWeekdays: Set(milestone.repeatWeekdays),
                completed: milestone.completed
            )
        }
        if taskDrafts.isEmpty {
            taskDrafts = []
        }
    }

    private func generateAiPlan(
        selectedDate: Date,
        hasSpecificTime: Bool,
        selectedTime: Date,
        scheduleMode: TaskScheduleMode,
        weekdays: [Int]
    ) {
        isGeneratingAiPlan = true
        validationMessage = ""
        let selectedWeekdays = scheduleMode == .weekdays ? weekdays : []
        let daysPerWeek = scheduleMode == .daily ? 7 : max(1, selectedWeekdays.count)
        Task {
            let result = await state.generateTaskPlan(
                goalTitle: title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "My goal" : title,
                category: category,
                deadline: deadline,
                daysPerWeek: daysPerWeek,
                minutesPerSession: 30,
                preferredWeekdays: selectedWeekdays
            )
            taskDrafts = result.tasks.map { milestone in
                let draftDate = scheduleMode == .oneTime ? selectedDate : (milestone.dueDate ?? deadline)
                return GoalTaskDraft(
                    id: UUID().uuidString,
                    title: milestone.title,
                    subtitle: milestone.subtitle,
                    scheduleMode: scheduleMode,
                    dueDate: draftDate,
                    hasSpecificTime: hasSpecificTime,
                    taskTime: selectedTime,
                    repeatWeekdays: Set(selectedWeekdays),
                    completed: false
                )
            }
            validationMessage = result.note
            isGeneratingAiPlan = false
        }
    }
}

private struct AiPlanOptionsSheet: View {
    let onGenerate: (Date, Bool, Date, TaskScheduleMode, [Int]) -> Void
    let onCancel: () -> Void

    @State private var selectedDate = Date()
    @State private var hasSpecificTime = false
    @State private var selectedTime = Date()
    @State private var scheduleMode: TaskScheduleMode = .oneTime
    @State private var weekdays: Set<Int> = [1, 3, 5]

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text(L("AI task plan"))
                            .font(LevelUpFont.heading3())
                            .foregroundStyle(LevelUpColor.ink)
                        Spacer()
                        Button(action: onCancel) {
                            Image(systemName: "xmark")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                                .frame(width: 42, height: 42)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }

                    Text(L("Lucy will create a draft. You can edit every task before saving."))
                        .font(LevelUpFont.body2())
                        .foregroundStyle(LevelUpColor.muted)

                    DatePicker(L("Date"), selection: $selectedDate, displayedComponents: .date)
                        .font(LevelUpFont.body1())
                        .foregroundStyle(LevelUpColor.ink)
                        .tint(LevelUpColor.ink)
                        .padding(14)
                        .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                    Button {
                        withAnimation(.spring(response: 0.22, dampingFraction: 0.88)) {
                            hasSpecificTime.toggle()
                        }
                    } label: {
                        HStack(spacing: 12) {
                            Text(L("Set specific time"))
                                .font(LevelUpFont.body1Emphasized())
                                .foregroundStyle(LevelUpColor.ink)
                            Spacer()
                            LevelUpSwitchControl(isOn: hasSpecificTime)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    if hasSpecificTime {
                        DatePicker(L("Task time"), selection: $selectedTime, displayedComponents: .hourAndMinute)
                            .font(LevelUpFont.body1())
                            .foregroundStyle(LevelUpColor.ink)
                            .tint(LevelUpColor.ink)
                            .padding(12)
                            .background(.white.opacity(0.24), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                    }

                    Picker(L("Schedule"), selection: $scheduleMode) {
                        ForEach(TaskScheduleMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)

                    if scheduleMode == .weekdays {
                        WeekdaySelectionRow(selectedWeekdays: $weekdays)
                    }

                    PrimaryGlassSaveButton(title: "Generate draft") {
                        onGenerate(selectedDate, hasSpecificTime, selectedTime, scheduleMode, weekdays.sorted())
                    }
                    .disabled(scheduleMode == .weekdays && weekdays.isEmpty)
                }
                .padding(.horizontal, 22)
                .padding(.top, 200)
                .padding(.bottom, 24)
            }
        }
    }
}

private struct GoalDetailScreen: View {
    @EnvironmentObject private var state: LevelUpAppState
    let goal: Goal
    let tasks: [DailyTask]
    let onSave: (Goal) -> Void
    let onToggleTask: (DailyTask) -> Void
    let onComplete: () -> Void
    let onDelete: () -> Void
    let onClose: () -> Void

    @State private var isEditing = false
    @State private var editingTask: DailyTask?

    private var goalTasks: [DailyTask] {
        state.tasks.filter { $0.goalId == goal.id }
    }

    private var visibleGoalDetail: String? {
        let trimmed = goal.detail.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false,
              trimmed.caseInsensitiveCompare("Not started") != .orderedSame else {
            return nil
        }
        return trimmed
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Spacer()

                        Button(action: { isEditing = true }) {
                            Image(systemName: "pencil")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink)
                                .frame(width: 44, height: 44)
                                .background(.ultraThinMaterial, in: Circle())
                        }
                        .buttonStyle(.plain)

                        Button(action: onClose) {
                            Image(systemName: "xmark")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                                .frame(width: 48, height: 48)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        CategoryPill(label: goal.category)

                        Text(goal.title)
                            .font(LevelUpFont.heading2())
                            .foregroundStyle(LevelUpColor.ink)
                            .fixedSize(horizontal: false, vertical: true)

                        if let visibleGoalDetail {
                            Text(visibleGoalDetail)
                                .font(LevelUpFont.body())
                                .lineSpacing(4)
                                .foregroundStyle(LevelUpColor.ink.opacity(0.72))
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        HStack(spacing: 8) {
                            Circle()
                                .fill(progressRingColor)
                                .frame(width: 8, height: 8)
                            Text(goal.completed ? "Completed" : "In progress")
                                .font(LevelUpFont.body2Emphasized())
                                .foregroundStyle(LevelUpColor.ink)
                        }
                        .padding(.top, 2)
                    }
                    .padding(.horizontal, 2)

                    GlassPanel {
                        HStack(spacing: 20) {
                            RingProgressView(
                                progress: goal.progress,
                                label: "\(Int((goal.progress * 100).rounded()))%",
                                color: progressRingColor,
                                size: 104,
                                trackColor: progressRingColor.opacity(0.22),
                                labelColor: progressRingColor,
                                lineWidth: 9,
                                labelFont: .system(size: 24, weight: .semibold, design: .rounded)
                            )

                            VStack(alignment: .leading, spacing: 8) {
                                Text(L("Deadline %@", goal.timeline))
                                    .font(LevelUpFont.body2())
                                    .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                                Text(L("%d of %d tasks done", goalTasks.filter(\.completed).count, goalTasks.count))
                                    .font(LevelUpFont.heading2())
                                    .foregroundStyle(LevelUpColor.glassText)
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 14) {
                        Text(L("TASKS"))
                            .font(LevelUpFont.eyebrow())
                            .tracking(1.8)
                            .foregroundStyle(LevelUpColor.ink.opacity(0.72))

                        if goalTasks.isEmpty {
                            Text(L("No tasks generated yet."))
                                .font(LevelUpFont.body2())
                                .foregroundStyle(LevelUpColor.muted)
                        } else {
                            ForEach(goalTasks) { task in
                                TaskGlassCard(
                                    task: task,
                                    onComplete: { onToggleTask(task) },
                                    onUncomplete: { onToggleTask(task) },
                                    onToggle: { onToggleTask(task) },
                                    onEdit: { editingTask = task },
                                    onDelete: {
                                        Task { await state.deleteTask(task) }
                                    },
                                    onMoveToTomorrow: { moveTaskToTomorrow(task) },
                                    onSwipeActivity: {},
                                    completionIconColor: .black
                                )
                            }
                        }
                    }

                    HStack(spacing: 12) {
                        Button(action: onComplete) {
                            Text(goal.completed ? "Restore goal" : "Mark complete")
                                .font(LevelUpFont.body1Emphasized())
                                .foregroundStyle(LevelUpColor.glassText)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 15)
                                .background(.ultraThinMaterial, in: Capsule(style: .continuous))
                                .overlay(
                                    Capsule(style: .continuous)
                                        .stroke(.white.opacity(0.72), lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)

                        Button(action: onDelete) {
                            Image(systemName: "trash")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.destructive)
                                .frame(width: 56, height: 52)
                                .background(.ultraThinMaterial, in: Capsule(style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(22)
                .padding(.top, 54)
                .padding(.bottom, 50)
            }
        }
        .fullScreenCover(isPresented: $isEditing) {
            CreateGoalScreen(initialGoal: goal) { updatedGoal in
                onSave(updatedGoal)
                isEditing = false
            } onCancel: {
                isEditing = false
            }
        }
        .sheet(item: $editingTask) { task in
            EditDailyTaskSheet(
                task: task,
                goals: state.goals,
                lifeAreas: Array(state.user.areaVisions.keys)
            ) { updatedTask in
                Task {
                    await state.updateTask(updatedTask)
                    editingTask = nil
                }
            } onCancel: {
                editingTask = nil
            }
            .presentationDetents([.height(520)])
            .presentationDragIndicator(.visible)
        }
    }

    private func moveTaskToTomorrow(_ task: DailyTask) {
        let calendar = Calendar.current
        let baseDate = task.plannedFor ?? Date()
        guard let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: baseDate)) else { return }

        var updated = task
        updated.plannedFor = hasSpecificTaskTime(baseDate) ? dateByApplyingTaskTime(from: baseDate, to: tomorrow) : tomorrow
        updated.completed = false
        updated.completedAt = nil

        Task {
            await state.updateTask(updated)
        }
    }

    private var progressRingColor: Color {
        goal.completed || goal.progress >= 1 ? LevelUpColor.sage : LevelUpColor.gold
    }
}

private struct DailyReflectionSnapshot {
    let moodIndex: Int?
    let win: String
    let learn: String
    let next: String

    init(date: Date, defaults: UserDefaults = .standard) {
        let keyPrefix = "level_up_daily_reflection_\(dayKey(date))"
        self.moodIndex = defaults.object(forKey: "\(keyPrefix)_mood") as? Int
        self.win = defaults.string(forKey: "\(keyPrefix)_win") ?? ""
        self.learn = defaults.string(forKey: "\(keyPrefix)_learn") ?? ""
        self.next = defaults.string(forKey: "\(keyPrefix)_next") ?? ""
    }

    var hasContent: Bool {
        moodIndex != nil || [win, learn, next].contains { value in
            value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
        }
    }

    var moodText: String {
        guard let moodIndex else { return "Not added yet" }
        switch moodIndex {
        case 0: return "Great"
        case 1: return "Good"
        case 2: return "Neutral"
        case 3: return "Low"
        case 4: return "Very low"
        default: return "Not added yet"
        }
    }

    func textValue(_ value: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Not added yet" : trimmed
    }
}

private struct LevelUpCalendarScreen: View {
    @State private var selectedDate: Date
    @AppStorage("level_up_calendar_show_mood") private var showMood = false
    let tasks: [DailyTask]
    let goals: [Goal]
    let history: [DailyTaskHistory]
    let onClose: () -> Void

    private let service = CalendarService()
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 7)

    init(
        initialDate: Date,
        tasks: [DailyTask],
        goals: [Goal],
        history: [DailyTaskHistory],
        onClose: @escaping () -> Void
    ) {
        _selectedDate = State(initialValue: Calendar.current.startOfDay(for: initialDate))
        self.tasks = tasks
        self.goals = goals
        self.history = history
        self.onClose = onClose
    }

    private var monthDays: [Date] {
        let calendar = Calendar.current
        let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: selectedDate)) ?? selectedDate
        let range = calendar.range(of: .day, in: .month, for: monthStart) ?? 1..<31
        let leading = (calendar.component(.weekday, from: monthStart) + 5) % 7
        let firstVisible = calendar.date(byAdding: .day, value: -leading, to: monthStart) ?? monthStart
        return (0..<(range.count + leading + 6)).compactMap {
            calendar.date(byAdding: .day, value: $0, to: firstVisible)
        }
    }

    private var selectedSummary: CalendarDaySummary {
        service.summary(for: selectedDate, tasks: tasks, goals: goals, history: history)
    }

    private var selectedReflection: DailyReflectionSnapshot {
        DailyReflectionSnapshot(date: selectedDate)
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Button {
                        shiftMonth(by: -1)
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink)
                            .frame(width: 34, height: 42)
                    }
                    .buttonStyle(.plain)

                    Text(selectedDate.formatted(.dateTime.month(.wide).year()))
                        .font(LevelUpFont.heading4Emphasized())
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                        .foregroundStyle(LevelUpColor.ink)

                    Button {
                        shiftMonth(by: 1)
                    } label: {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink)
                            .frame(width: 34, height: 42)
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Button(action: onClose) {
                        Image(systemName: "xmark")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink)
                            .frame(width: 42, height: 42)
                    }
                    .buttonStyle(.plain)
                }

                ScrollView(.vertical, showsIndicators: false) {
                    LevelUpFrostedGlassCard(cornerRadius: 28) {
                        VStack(alignment: .leading, spacing: 20) {
                        Button {
                            showMood.toggle()
                        } label: {
                            HStack(spacing: 10) {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(showMood ? LevelUpColor.ink : Color(hex: 0xAFAFAF))
                                    .frame(width: 48, height: 28)
                                    .overlay(alignment: showMood ? .trailing : .leading) {
                                        Circle()
                                            .fill(.white)
                                            .frame(width: 24, height: 24)
                                            .padding(.horizontal, 2)
                                    }

                                Text(L("Show mood"))
                                    .font(LevelUpFont.body2Emphasized())
                                    .foregroundStyle(LevelUpColor.ink)

                                Spacer()
                            }
                        }
                        .buttonStyle(.plain)

                        VStack(spacing: 12) {
                            HStack {
                                ForEach(["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"], id: \.self) { label in
                                    Text(label)
                                        .font(LevelUpFont.captionEmphasized())
                                        .foregroundStyle(LevelUpColor.muted)
                                        .frame(maxWidth: .infinity)
                                }
                            }

                            LazyVGrid(columns: columns, spacing: 10) {
                                ForEach(monthDays, id: \.self) { date in
                                    CalendarDayButton(
                                        date: date,
                                        selectedDate: selectedDate,
                                        currentMonthDate: selectedDate,
                                        summary: service.summary(for: date, tasks: tasks, goals: goals, history: history),
                                        moodIndex: DailyReflectionSnapshot(date: date).moodIndex,
                                        showMood: showMood
                                    ) {
                                        selectedDate = Calendar.current.startOfDay(for: date)
                                    }
                                }
                            }
                        }

                        Rectangle()
                            .fill(.white.opacity(0.34))
                            .frame(height: 1)

                        VStack(alignment: .leading, spacing: 12) {
                            Text(selectedDate.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                                .font(LevelUpFont.heading5Emphasized())
                                .foregroundStyle(LevelUpColor.ink)

                            if selectedSummary.tasks.isEmpty && selectedSummary.deadlines.isEmpty {
                                Text(L("No tasks or deadlines for this day."))
                                    .font(LevelUpFont.body2())
                                    .foregroundStyle(LevelUpColor.muted)
                            } else {
                                ForEach(selectedSummary.tasks) { task in
                                    Label(task.title, systemImage: task.completed ? "checkmark.circle.fill" : "circle")
                                        .font(LevelUpFont.body2())
                                        .foregroundStyle(LevelUpColor.ink)
                                        .strikethrough(task.completed, color: LevelUpColor.ink.opacity(0.70))
                                }

                                ForEach(selectedSummary.deadlines) { deadline in
                                    Label(deadline.title, systemImage: "flag.fill")
                                        .font(LevelUpFont.body2())
                                        .foregroundStyle(LevelUpColor.ink)
                                }
                            }

                            if selectedReflection.hasContent {
                                Rectangle()
                                    .fill(.white.opacity(0.24))
                                    .frame(height: 1)
                                    .padding(.vertical, 2)

                                VStack(alignment: .leading, spacing: 8) {
                                    calendarReflectionRow(title: "How did you feel:", value: selectedReflection.moodText)
                                    calendarReflectionRow(title: "What went well:", value: selectedReflection.textValue(selectedReflection.win))
                                    calendarReflectionRow(title: "What did you learn about yourself:", value: selectedReflection.textValue(selectedReflection.learn))
                                    calendarReflectionRow(title: "What was one small step for tomorrow:", value: selectedReflection.textValue(selectedReflection.next))
                                }
                            }
                        }
                            .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                    .padding(.bottom, 24)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            .padding(22)
            .padding(.top, 54)
        }
    }

    private func shiftMonth(by value: Int) {
        let calendar = Calendar.current
        let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: selectedDate)) ?? selectedDate
        if let nextMonth = calendar.date(byAdding: .month, value: value, to: monthStart) {
            selectedDate = calendar.startOfDay(for: nextMonth)
        }
    }

    private func calendarReflectionRow(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(LevelUpFont.captionEmphasized())
                .foregroundStyle(LevelUpColor.ink)
            Text(value)
                .font(LevelUpFont.body2())
                .foregroundStyle(LevelUpColor.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

private struct CalendarDayButton: View {
    let date: Date
    let selectedDate: Date
    let currentMonthDate: Date
    let summary: CalendarDaySummary
    let moodIndex: Int?
    let showMood: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(.white.opacity(isSelected ? 0.32 : 0.14))
                    .frame(width: 40, height: 40)

                if summary.plannedCount > 0 && summary.completedCount > 0 {
                    Circle()
                        .trim(from: 0, to: min(max(Double(summary.completedCount) / Double(summary.plannedCount), 0), 1))
                        .stroke(summary.isComplete ? LevelUpColor.sage : LevelUpColor.gold, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 40, height: 40)
                }

                if isSelected {
                    Circle()
                        .stroke(LevelUpColor.ink.opacity(0.58), lineWidth: 1.4)
                        .frame(width: 46, height: 46)
                }

                Text("\(Calendar.current.component(.day, from: date))")
                    .font(LevelUpFont.body2Emphasized())
                    .foregroundStyle(isInCurrentMonth ? LevelUpColor.ink : LevelUpColor.muted.opacity(0.45))

                if summary.deadlines.isEmpty == false {
                    Image(systemName: "flag.fill")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 15, height: 15)
                        .background(
                            Circle()
                                .fill(LevelUpColor.ink.opacity(0.86))
                        )
                        .offset(x: 14, y: -14)
                        .opacity(isInCurrentMonth ? 1 : 0.42)
                }

                if showMood, let moodIndex {
                    MoodFaceBadge(
                        mood: moodIndex,
                        isSelected: false,
                        size: 20,
                        faceScale: 0.774,
                        featureScale: 0.90
                    )
                        .offset(y: 14)
                        .opacity(isInCurrentMonth ? 1 : 0.42)
                }
            }
            .frame(height: 46)
        }
        .buttonStyle(.plain)
    }

    private var isSelected: Bool {
        Calendar.current.isDate(date, inSameDayAs: selectedDate)
    }

    private var isInCurrentMonth: Bool {
        Calendar.current.component(.month, from: date) == Calendar.current.component(.month, from: currentMonthDate)
    }
}

private struct ProgressLine: View {
    let value: Double
    let color: Color

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(LevelUpColor.cream)
                Capsule()
                    .fill(color)
                    .frame(width: max(8, proxy.size.width * min(max(value, 0), 1)))
            }
        }
        .frame(height: 4)
    }
}

private struct LifeAreaFilterRow: View {
    @EnvironmentObject private var state: LevelUpAppState
    @Binding var selectedArea: String
    private let defaultFilters = ["Health", "Finance", "Personal", "Career", "Relationships"]

    private var filters: [String] {
        let selectedAreas = state.user.areaVisions.keys
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.isEmpty == false }
        let source = selectedAreas.isEmpty ? defaultFilters : selectedAreas
        var ordered = defaultFilters.filter { defaultArea in
            source.contains { $0.caseInsensitiveCompare(defaultArea) == .orderedSame }
        }
        ordered.append(contentsOf: source.filter { area in
            ordered.contains { $0.caseInsensitiveCompare(area) == .orderedSame } == false
        }.sorted())
        return ["All"] + ordered
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(filters, id: \.self) { filter in
                    Button {
                        selectedArea = filter
                    } label: {
                        Text(filter)
                            .font(LevelUpFont.bodyStrong())
                            .foregroundStyle(filter == selectedArea ? LevelUpColor.glassText : LevelUpColor.glassText.opacity(0.74))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background((filter == selectedArea ? Color.white.opacity(0.30) : Color.clear), in: Capsule(style: .continuous))
                            .overlay(
                                Capsule(style: .continuous)
                                    .stroke(filter == selectedArea ? Color.white.opacity(0.86) : .white.opacity(0.7), lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .onChange(of: filters) { _, updatedFilters in
            if updatedFilters.contains(where: { $0.caseInsensitiveCompare(selectedArea) == .orderedSame }) == false {
                selectedArea = "All"
            }
        }
    }
}

private struct LifeAreaSelectionPills: View {
    let categories: [String]
    @Binding var selected: String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(categories, id: \.self) { area in
                    Button {
                        selected = area
                    } label: {
                        Text(area)
                            .font(LevelUpFont.body2Emphasized())
                            .foregroundStyle(LevelUpColor.glassText)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(
                                isSelected(area) ? Color.white.opacity(0.30) : Color.clear,
                                in: Capsule(style: .continuous)
                            )
                            .overlay(
                                Capsule(style: .continuous)
                                    .stroke(isSelected(area) ? Color.white.opacity(0.86) : Color.white.opacity(0.70), lineWidth: isSelected(area) ? 1.2 : 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func isSelected(_ area: String) -> Bool {
        area.caseInsensitiveCompare(selected) == .orderedSame
    }
}

private struct CompletedGoalsHero: View {
    let completedCount: Int

    var body: some View {
        GlassPanel {
            HStack(alignment: .center, spacing: 10) {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Amazing work!\nYou've completed \(completedCount) \(completedCount == 1 ? "goal" : "goals")")
                        .font(LevelUpFont.heading5Emphasized())
                        .foregroundStyle(LevelUpColor.glassText)
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(L("Every goal completed is a step toward your best future self."))
                        .font(LevelUpFont.body2())
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.78))
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Spacer(minLength: 2)

                BundledImage(name: "completed_goals_trophy", contentMode: .fit)
                    .frame(width: 126, height: 132)
            }
        }
    }
}

private struct GlassActionButton: View {
    let icon: String
    let label: String
    let strong: Bool

    var body: some View {
        Button {
        } label: {
            HStack(spacing: 8) {
                Image(systemName: icon)
                Text(label)
                    .font(LevelUpFont.bodyStrong())
            }
            .foregroundStyle(strong ? .white : LevelUpColor.clay)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background {
                if strong {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(LevelUpColor.clay)
                } else {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay(.white.opacity(0.14))
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

private enum GoalsStatusFilter: String, CaseIterable, Identifiable {
    case active
    case completed

    var id: String { rawValue }

    func title(count: Int) -> String {
        switch self {
        case .active:
            return "Active (\(count))"
        case .completed:
            return "Completed (\(count))"
        }
    }
}

// MARK: - Future Me Tab

struct FutureMePlaceholderView: View {
    @EnvironmentObject private var state: LevelUpAppState
    @State private var isEditingVision = false
    @State private var isShowingCurrentImagePicker = false
    @State private var isShowingFutureVisualizationPicker = false
    @AppStorage("level_up_future_visualization_image_path") private var futureVisualizationImagePath = ""
    @State private var isShowingEditOptions = false
    @State private var isShowingFutureLetter = false
    @State private var selectedGoal: Goal?
    @State private var selectedLifeArea: LifeAreaGoalsSelection?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                LevelUpTopBar()
                    .padding(.top, 8)

                HStack(alignment: .top, spacing: 14) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(L("Future Me"))
                            .font(LevelUpFont.titleLarge())
                            .foregroundStyle(LevelUpColor.ink)
                        Text(L("Design the life you want."))
                            .font(LevelUpFont.body())
                            .foregroundStyle(LevelUpColor.ink.opacity(0.72))
                    }
                    Spacer()
                }

                FutureIdentitySnapshotPanel {
                    VStack(alignment: .leading, spacing: 18) {
                        ZStack {
                            VStack(spacing: 4) {
                                Text(levelUpResolvedFirstName(userName: state.user.name, accountName: state.authSession?.displayName))
                                    .font(LevelUpFont.heading3Emphasized())
                                    .foregroundStyle(LevelUpColor.glassText)
                                Text(L("Future identity snapshot"))
                                    .font(LevelUpFont.body2())
                                    .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                            }
                            .frame(maxWidth: .infinity)

                            HStack {
                                Spacer()
                                Button {
                                    isEditingVision = true
                                } label: {
                                    HStack(spacing: 4) {
                                        Text(L("Edit"))
                                        Image(systemName: "chevron.right")
                                    }
                                    .font(LevelUpFont.captionEmphasized())
                                    .foregroundStyle(LevelUpColor.glassText.opacity(0.78))
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(L("Edit Future Me"))
                            }
                        }

                        FutureImagePair(
                            currentImagePath: state.user.futureImagePath,
                            futureImagePath: futureVisualizationImagePath,
                            onChooseCurrent: { isShowingCurrentImagePicker = true },
                            onChooseFuture: { isShowingFutureVisualizationPicker = true },
                            onRemoveCurrent: {
                                var updated = state.user
                                updated.futureImagePath = ""
                                state.saveUser(updated)
                            },
                            onRemoveFuture: { futureVisualizationImagePath = "" }
                        )

                        VStack(alignment: .leading, spacing: 10) {
                            Text(L("WHO AM I BECOMING?"))
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.8)
                                .foregroundStyle(LevelUpColor.glassText.opacity(0.72))

                            Text(becomingStatement)
                                .font(LevelUpFont.body1())
                                .foregroundStyle(LevelUpColor.glassText.opacity(0.92))
                                .lineSpacing(5)
                        }
                        .padding(.top, 2)

                        Rectangle()
                            .fill(LevelUpColor.glassText.opacity(0.46))
                            .frame(height: 1)
                            .padding(.vertical, 2)

                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Text(L("MY IDENTITY PILLARS"))
                                    .font(LevelUpFont.eyebrow())
                                    .tracking(1.8)
                                    .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                                Image(systemName: "info.circle")
                                    .font(.system(size: 16))
                                    .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                                Spacer()
                            }

                            VStack(spacing: 8) {
                                ForEach(Array(identityPillarRows.enumerated()), id: \.offset) { _, row in
                                    HStack(spacing: 8) {
                                        if row.count < 3 {
                                            Spacer(minLength: 0)
                                        }

                                        ForEach(row, id: \.area) { item in
                                            Button {
                                                selectedLifeArea = LifeAreaGoalsSelection(area: item.area, vision: item.vision, goals: item.goals)
                                            } label: {
                                                LifeAreaSummaryCard(area: item.area, vision: item.vision, iconName: item.iconName, goals: item.goals) { goal in
                                                    selectedGoal = goal
                                                }
                                            }
                                            .buttonStyle(.plain)
                                        }

                                        if row.count < 3 {
                                            Spacer(minLength: 0)
                                        }
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                            }
                        }
                    }
                }

                Button {
                    isShowingFutureLetter = true
                } label: {
                    FutureLetterCard(userName: levelUpResolvedFirstName(userName: state.user.name, accountName: state.authSession?.displayName))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 110)
        }
        .background {
            LevelUpAppBackground()
                .ignoresSafeArea()
        }
        .fullScreenCover(isPresented: $isEditingVision) {
            EditFutureVisionScreen(user: state.user) { updated in
                state.saveUser(updated)
                isEditingVision = false
            } onCancel: {
                isEditingVision = false
            }
        }
        .confirmationDialog(L("Edit Future Me"), isPresented: $isShowingEditOptions, titleVisibility: .visible) {
            Button(L("Edit visions")) {
                isEditingVision = true
            }
            Button(L("Choose current image")) {
                isShowingCurrentImagePicker = true
            }
            Button(L("Choose future visualization")) {
                isShowingFutureVisualizationPicker = true
            }
            if state.user.futureImagePath.isEmpty == false {
                Button(L("Remove current image"), role: .destructive) {
                    var updated = state.user
                    updated.futureImagePath = ""
                    state.saveUser(updated)
                }
            }
            if futureVisualizationImagePath.isEmpty == false {
                Button(L("Remove future visualization"), role: .destructive) {
                    futureVisualizationImagePath = ""
                }
            }
            Button(L("Cancel"), role: .cancel) {}
        }
        #if canImport(PhotosUI) && canImport(UIKit)
        .sheet(isPresented: $isShowingCurrentImagePicker) {
            FutureImagePicker { url in
                if let url {
                    var updated = state.user
                    updated.futureImagePath = url.path
                    state.saveUser(updated)
                }
                isShowingCurrentImagePicker = false
            }
        }
        .sheet(isPresented: $isShowingFutureVisualizationPicker) {
            FutureImagePicker { url in
                if let url {
                    futureVisualizationImagePath = url.path
                }
                isShowingFutureVisualizationPicker = false
            }
        }
        #endif
        .fullScreenCover(item: $selectedGoal) { goal in
            GoalDetailScreen(
                goal: goal,
                tasks: state.tasks.filter { $0.goalId == goal.id }
            ) { updatedGoal in
                Task {
                    await state.updateGoal(updatedGoal, regenerateMissingTasks: true)
                    selectedGoal = nil
                }
            } onToggleTask: { task in
                Task {
                    await state.toggleTask(task)
                }
            } onComplete: {
                Task {
                    if goal.completed {
                        await state.restoreGoal(goal.id)
                    } else {
                        await state.completeGoal(goal.id)
                    }
                    selectedGoal = nil
                }
            } onDelete: {
                Task {
                    await state.deleteGoal(goal.id)
                    selectedGoal = nil
                }
            } onClose: {
                selectedGoal = nil
            }
        }
        .fullScreenCover(isPresented: $isShowingFutureLetter) {
            FutureLetterScreen(userName: levelUpResolvedFirstName(userName: state.user.name, accountName: state.authSession?.displayName))
        }
        .fullScreenCover(item: $selectedLifeArea) { selection in
            LifeAreaGoalsScreen(selection: selection) { goal in
                selectedLifeArea = nil
                selectedGoal = goal
            } onClose: {
                selectedLifeArea = nil
            }
        }
    }

    private var visibleLifeAreas: [(area: String, vision: String, iconName: String, goals: [Goal])] {
        let defaultAreas = ["Health", "Finance", "Personal", "Career", "Relationships"]
        let savedAreas = state.user.areaVisions.keys
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.isEmpty == false }

        var areaNames = defaultAreas.filter { defaultArea in
            savedAreas.contains { $0.caseInsensitiveCompare(defaultArea) == .orderedSame }
        }
        areaNames.append(contentsOf: savedAreas.filter { savedArea in
            areaNames.contains { $0.caseInsensitiveCompare(savedArea) == .orderedSame } == false
        }.sorted())
        if areaNames.isEmpty {
            areaNames = defaultAreas
        }

        return areaNames.map { area in
            let realGoals = state.goals.filter { $0.category.caseInsensitiveCompare(area) == .orderedSame }
            let savedVision = state.user.areaVisions.first { $0.key.caseInsensitiveCompare(area) == .orderedSame }?.value ?? ""
            let vision = savedVision.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Add your vision for \(area.lowercased())" : savedVision
            return (area: area, vision: vision.withTrailingSentencePeriod(), iconName: defaultLifeAreaIcon(area, customIcons: state.user.areaIcons ?? [:]), goals: realGoals)
        }
    }

    private var identityPillarRows: [[(area: String, vision: String, iconName: String, goals: [Goal])]] {
        stride(from: 0, to: visibleLifeAreas.count, by: 3).map { start in
            Array(visibleLifeAreas[start..<min(start + 3, visibleLifeAreas.count)])
        }
    }

    private var timelineItems: [FutureTimelineItem] {
        visibleLifeAreas
            .flatMap { areaItem in
                areaItem.goals.map { goal in
                    FutureTimelineItem(
                        id: "\(areaItem.area)_\(goal.id)",
                        area: areaItem.area,
                        title: goal.title,
                        date: goalDate(goal) ?? sampleDeadline(for: areaItem.area, index: 0),
                        isComplete: goal.completed,
                        progress: goal.progress
                    )
                }
            }
            .sorted { $0.date < $1.date }
    }

    private var timelineScopeLabel: String {
        "All"
    }

    private var becomingStatement: String {
        let statement = state.user.vision.trimmingCharacters(in: .whitespacesAndNewlines)
        if statement.isEmpty {
            return "I am becoming the person I choose to be."
        }
        return statement
            .components(separatedBy: ".")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.isEmpty == false }
            .map { $0.withTrailingSentencePeriod() }
            .joined(separator: " ")
    }

    private func defaultVision(for area: String) -> String {
        switch area {
        case "Health": return "Run a half marathon"
        case "Finance": return "Build financial freedom"
        case "Personal": return "Become disciplined and calm"
        case "Career": return "Create my own mobile app"
        case "Relationships": return "Build deeper relationships"
        default: return "Design the life you want"
        }
    }

    private func sampleDeadline(for area: String, index: Int) -> Date {
        let monthOffset: Int
        switch area {
        case "Health": monthOffset = 1 + index * 2
        case "Finance": monthOffset = 2 + index * 3
        case "Personal": monthOffset = 1 + index
        case "Career": monthOffset = 2 + index * 2
        default: monthOffset = 1 + index
        }
        return Calendar.current.date(byAdding: .month, value: monthOffset, to: Date()) ?? Date()
    }

    private func goalDate(_ goal: Goal) -> Date? {
        if let dueDate = goal.milestones.compactMap(\.dueDate).min() {
            return dueDate
        }
        if let completedAt = goal.completedAt {
            return completedAt
        }
        return nil
    }
}

private struct MultiLifeAreaFilterRow: View {
    @Binding var selectedAreas: Set<String>
    private let filters = ["All", "Health", "Finance", "Personal", "Career", "Relationships"]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(filters, id: \.self) { filter in
                    Button {
                        toggle(filter)
                    } label: {
                        Text(filter)
                            .font(LevelUpFont.bodyStrong())
                            .foregroundStyle(selectedAreas.contains(filter) ? LevelUpColor.glassText : LevelUpColor.glassText.opacity(0.74))
                            .padding(.horizontal, 18)
                            .padding(.vertical, 11)
                            .background((selectedAreas.contains(filter) ? Color.white.opacity(0.30) : Color.clear), in: Capsule(style: .continuous))
                            .overlay(
                                Capsule(style: .continuous)
                                    .stroke(selectedAreas.contains(filter) ? Color.white.opacity(0.86) : .white.opacity(0.7), lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func toggle(_ filter: String) {
        if filter == "All" {
            selectedAreas = ["All"]
            return
        }
        selectedAreas.remove("All")
        if selectedAreas.contains(filter) {
            selectedAreas.remove(filter)
        } else {
            selectedAreas.insert(filter)
        }
        if selectedAreas.isEmpty {
            selectedAreas = ["All"]
        }
    }
}

private struct EditableLifeAreaDraft: Identifiable, Equatable {
    let id: String
    var name: String
    var vision: String
    var iconName: String

    init(id: String = UUID().uuidString, name: String, vision: String, iconName: String) {
        self.id = id
        self.name = name
        self.vision = vision
        self.iconName = iconName
    }
}

private struct EditVisionIconAnchorPreferenceKey: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]

    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { $1 })
    }
}

private struct EditFutureVisionScreen: View {
    let onSave: (UserProfile) -> Void
    let onCancel: () -> Void

    @State private var becomingVision: String
    @State private var areaDrafts: [EditableLifeAreaDraft]
    @State private var newAreaName = ""
    @State private var newAreaIcon = "sparkles"
    @State private var isChoosingNewAreaIcon = false
    @State private var editingIconAreaID: String?
    @State private var iconPickerAnchors: [String: CGRect] = [:]
    @State private var isShowingPaywall = false
    @FocusState private var focusedField: String?
    @AppStorage("level_up_is_pro") private var isPro = false

    private let originalUser: UserProfile

    init(user: UserProfile, onSave: @escaping (UserProfile) -> Void, onCancel: @escaping () -> Void) {
        self.originalUser = user
        self.onSave = onSave
        self.onCancel = onCancel
        _becomingVision = State(initialValue: user.vision)
        let defaultAreas = ["Health", "Finance", "Personal", "Career", "Relationships"]
        let savedAreas = user.areaVisions.keys
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.isEmpty == false }
        let orderedAreas = defaultAreas.filter { defaultArea in
            savedAreas.contains { $0.caseInsensitiveCompare(defaultArea) == .orderedSame }
        } + savedAreas.filter { savedArea in
            defaultAreas.contains { $0.caseInsensitiveCompare(savedArea) == .orderedSame } == false
        }.sorted()
        let fallbackAreas = orderedAreas.isEmpty ? defaultAreas : orderedAreas
        let icons = user.areaIcons ?? [:]
        _areaDrafts = State(initialValue: fallbackAreas.map { area in
            let storedVision = user.areaVisions.first { $0.key.caseInsensitiveCompare(area) == .orderedSame }?.value ?? ""
            return EditableLifeAreaDraft(
                name: area,
                vision: storedVision,
                iconName: defaultLifeAreaIcon(area, customIcons: icons)
            )
        })
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollViewReader { scrollProxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        ScreenCloseSaveHeader(title: "Edit vision", onClose: onCancel, onSave: save)

                    GlassPanel {
                        VStack(alignment: .leading, spacing: 16) {
                            Text(L("FUTURE IDENTITY"))
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.5)
                                .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                                .padding(.top, 6)

                            labeledField("Who am I becoming?", text: $becomingVision, placeholder: "I am a happy person surrounded by meaningful relationships")

                            Text(L("LIFE AREA VISIONS"))
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.5)
                                .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                                .padding(.top, 10)

                            ForEach($areaDrafts) { $draft in
                                editableLifeAreaRow(draft: $draft)
                            }

                            addLifeAreaRow
                        }
                    }

                        PrimaryGlassSaveButton(title: "Save vision", action: save)
                    }
                    .padding(22)
                    .padding(.bottom, focusedField == nil ? 40 : 260)
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: focusedField) { _, newValue in
                    guard newValue == "newAreaName" else { return }
                    withAnimation(.easeOut(duration: 0.22)) {
                        scrollProxy.scrollTo("add-life-area-field", anchor: .center)
                    }
                }
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    keyboardDoneButton { dismissKeyboard() }
                }
            }
            .simultaneousGesture(TapGesture().onEnded { dismissKeyboard() })

        }

        // Keep the picker above the scroll view and place it where it fully fits.
        .overlay {
            GeometryReader { proxy in
                if let activeID = activeIconPickerID,
                   let anchor = iconPickerAnchors[activeID] {
                    let panelWidth: CGFloat = 232
                    let panelHeight: CGFloat = 286
                    let margin: CGFloat = 8
                    let opensBelow = proxy.size.height - anchor.maxY >= panelHeight + margin
                    let proposedY = opensBelow
                        ? anchor.maxY + margin + panelHeight / 2
                        : anchor.minY - margin - panelHeight / 2
                    let y = min(
                        max(panelHeight / 2 + margin, proposedY),
                        proxy.size.height - panelHeight / 2 - margin
                    )
                    let x = min(
                        max(panelWidth / 2 + margin, anchor.midX),
                        proxy.size.width - panelWidth / 2 - margin
                    )

                    lifeAreaIconPickerPanel(selection: activeIconSelection) {
                        closeActiveIconPicker()
                    }
                    .position(x: x, y: y)
                    .zIndex(1000)
                }
            }
        }
        .coordinateSpace(name: "editVision")
        .onPreferenceChange(EditVisionIconAnchorPreferenceKey.self) { anchors in
            iconPickerAnchors = anchors
        }
        .fullScreenCover(isPresented: $isShowingPaywall) {
            LevelUpPaywallView()
        }
    }

    private func labeledField(_ label: String, text: Binding<String>, placeholder: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(LevelUpFont.eyebrow())
                .tracking(1.2)
                .foregroundStyle(LevelUpColor.glassText.opacity(0.72))

            TextField(placeholder, text: text, axis: .vertical)
                .font(LevelUpFont.body1())
                .foregroundStyle(LevelUpColor.glassText)
                .lineLimit(1...4)
                .textInputAutocapitalization(.sentences)
                .submitLabel(.done)
                .onSubmit { dismissKeyboard() }
                .padding(14)
                .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    private func editableLifeAreaRow(draft: Binding<EditableLifeAreaDraft>) -> some View {
        VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    Button {
                        withAnimation(.easeOut(duration: 0.18)) {
                            editingIconAreaID = editingIconAreaID == draft.wrappedValue.id ? nil : draft.wrappedValue.id
                        }
                    } label: {
                        Image(systemName: draft.wrappedValue.iconName)
                            .font(.system(size: 19, weight: .medium))
                            .foregroundStyle(LevelUpColor.glassText)
                            .frame(width: 44, height: 44)
                            .background(.white.opacity(0.22), in: Circle())
                            .overlay(Circle().stroke(.white.opacity(0.54), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(L("Choose icon"))
                    .background(
                        GeometryReader { proxy in
                            Color.clear.preference(
                                key: EditVisionIconAnchorPreferenceKey.self,
                                value: [draft.wrappedValue.id: proxy.frame(in: .named("editVision"))]
                            )
                        }
                    )

                    TextField(L("Life area"), text: draft.name)
                        .font(LevelUpFont.body1Emphasized())
                        .foregroundStyle(LevelUpColor.glassText)
                        .textInputAutocapitalization(.words)
                        .submitLabel(.done)
                        .onSubmit { dismissKeyboard() }
                        .padding(12)
                        .background(.white.opacity(0.24), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                    Button {
                        areaDrafts.removeAll { $0.id == draft.wrappedValue.id }
                        editingIconAreaID = nil
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(LevelUpColor.destructive)
                            .frame(width: 40, height: 40)
                            .background(.white.opacity(0.22), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(L("Delete life area"))
                }

            labeledField("Vision", text: draft.vision, placeholder: defaultVision(for: draft.wrappedValue.name))

        }
        .padding(.vertical, 4)
    }

    private func lifeAreaIconPickerPanel(selection: Binding<String>, onSelect: @escaping () -> Void) -> some View {
        let columns = Array(repeating: GridItem(.fixed(34), spacing: 8, alignment: .leading), count: 5)
        return LazyVGrid(columns: columns, spacing: 8) {
            ForEach(levelUpLifeAreaIconOptions, id: \.self) { icon in
                Button {
                    selection.wrappedValue = icon
                    withAnimation(.easeOut(duration: 0.18)) {
                        onSelect()
                    }
                } label: {
                    Image(systemName: icon)
                        .font(.system(size: 19, weight: .medium))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.82))
                        .frame(width: 34, height: 34)
                        .background(
                            selection.wrappedValue == icon ? .white.opacity(0.58) : .white.opacity(0.22),
                            in: Circle()
                        )
                        .overlay(Circle().stroke(.white.opacity(0.54), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(12)
        .frame(width: 232, height: 286, alignment: .topLeading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .background(.white.opacity(0.32), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(.white.opacity(0.62), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.12), radius: 18, y: 10)
    }

    private var addLifeAreaRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L("ADD LIFE AREA"))
                .font(LevelUpFont.eyebrow())
                .tracking(1.2)
                .foregroundStyle(LevelUpColor.glassText.opacity(0.72))

            HStack(spacing: 10) {
                Button {
                    guard requiresPaywallForAdditionalLifeArea == false else {
                        isShowingPaywall = true
                        return
                    }
                    dismissKeyboard()
                    withAnimation(.easeOut(duration: 0.18)) {
                        isChoosingNewAreaIcon.toggle()
                    }
                } label: {
                    Image(systemName: newAreaIcon)
                        .font(.system(size: 19, weight: .medium))
                        .foregroundStyle(LevelUpColor.glassText)
                        .frame(width: 44, height: 44)
                        .background(.white.opacity(0.22), in: Circle())
                        .overlay(Circle().stroke(.white.opacity(0.54), lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L("Choose icon"))
                .background(
                    GeometryReader { proxy in
                        Color.clear.preference(
                            key: EditVisionIconAnchorPreferenceKey.self,
                            value: ["add-life-area": proxy.frame(in: .named("editVision"))]
                        )
                    }
                )

                TextField(L("Name"), text: $newAreaName)
                    .font(LevelUpFont.body1())
                    .foregroundStyle(LevelUpColor.glassText)
                    .textInputAutocapitalization(.words)
                    .focused($focusedField, equals: "newAreaName")
                    .submitLabel(.done)
                    .onSubmit { dismissKeyboard() }
                    .padding(12)
                    .background(.white.opacity(0.24), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .disabled(requiresPaywallForAdditionalLifeArea)

                Button(action: addLifeArea) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundStyle(LevelUpColor.glassText)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L("Add life area"))
            }
            .contentShape(Rectangle())
            .onTapGesture {
                if requiresPaywallForAdditionalLifeArea {
                    isShowingPaywall = true
                }
            }
            .overlay {
                if requiresPaywallForAdditionalLifeArea {
                    Button {
                        isShowingPaywall = true
                    } label: {
                        Color.clear
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(L("Unlock more life areas"))
                }
            }
        }
        .padding(.top, 4)
        .id("add-life-area-field")
    }

    private var requiresPaywallForAdditionalLifeArea: Bool {
        levelUpStoreKitPaywallEnabled && !isPro && areaDrafts.count >= 5
    }

    private var activeIconPickerID: String? {
        if let editingIconAreaID {
            return editingIconAreaID
        }
        return isChoosingNewAreaIcon ? "add-life-area" : nil
    }

    private var activeIconSelection: Binding<String> {
        Binding(
            get: {
                if let editingIconAreaID,
                   let draft = areaDrafts.first(where: { $0.id == editingIconAreaID }) {
                    return draft.iconName
                }
                return newAreaIcon
            },
            set: { value in
                if let editingIconAreaID,
                   let index = areaDrafts.firstIndex(where: { $0.id == editingIconAreaID }) {
                    areaDrafts[index].iconName = value
                } else {
                    newAreaIcon = value
                }
            }
        )
    }

    private func closeActiveIconPicker() {
        withAnimation(.easeOut(duration: 0.18)) {
            editingIconAreaID = nil
            isChoosingNewAreaIcon = false
        }
    }

    private func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private func defaultVision(for area: String) -> String {
        switch area {
        case "Finance": return "Build financial freedom"
        case "Relationships": return "Build deeper relationships"
        case "Fitness": return "Feel strong and energized"
        case "Mindset": return "Build confidence and calm"
        case "Adventure": return "Explore more of the world"
        case "Personal growth": return "Become disciplined and calm"
        case "Personal": return "Become disciplined and calm"
        case "Career": return "Build my own mobile app"
        case "Health": return "Run a half marathon"
        default: return "Define who I want to become"
        }
    }

    private func save() {
        var updated = originalUser
        updated.vision = becomingVision.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanedDrafts = areaDrafts.compactMap { draft -> EditableLifeAreaDraft? in
            let name = draft.name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard name.isEmpty == false else { return nil }
            return EditableLifeAreaDraft(id: draft.id, name: name, vision: draft.vision.trimmingCharacters(in: .whitespacesAndNewlines), iconName: draft.iconName)
        }
        var visions: [String: String] = [:]
        var icons: [String: String] = [:]
        for draft in cleanedDrafts {
            visions[draft.name] = draft.vision
            icons[draft.name] = draft.iconName
        }
        updated.areaVisions = visions
        updated.areaIcons = icons
        onSave(updated)
    }

    private func addLifeArea() {
        if requiresPaywallForAdditionalLifeArea {
            isShowingPaywall = true
            return
        }
        let name = newAreaName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard name.isEmpty == false else { return }
        guard areaDrafts.contains(where: { $0.name.caseInsensitiveCompare(name) == .orderedSame }) == false else {
            newAreaName = ""
            return
        }
        areaDrafts.append(EditableLifeAreaDraft(name: name, vision: "", iconName: newAreaIcon))
        newAreaName = ""
        newAreaIcon = "sparkles"
        isChoosingNewAreaIcon = false
        dismissKeyboard()
    }
}

private struct FutureImagePlaceholder: View {
    let imagePath: String
    let onChoose: () -> Void
    let onRemove: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            Button(action: onChoose) {
                ZStack {
                    if imagePath.isEmpty == false, let image = UIImage(contentsOfFile: imagePath) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 164, height: 164)
                            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                    } else {
                        VStack(spacing: 10) {
                            Image(systemName: "photo")
                                .font(.system(size: 24, weight: .regular))
                                .foregroundStyle(LevelUpColor.glassText)
                                .frame(width: 54, height: 54)
                                .background(.white.opacity(0.34), in: Circle())
                                .overlay(Circle().stroke(.white.opacity(0.7), lineWidth: 1))
                            Text(L("Add image"))
                                .font(LevelUpFont.bodyStrong())
                                .foregroundStyle(LevelUpColor.glassText)
                            Text(L("Tap to choose"))
                                .font(LevelUpFont.caption())
                                .foregroundStyle(LevelUpColor.glassText.opacity(0.68))
                        }
                    }
                }
                .frame(width: 164, height: 164)
                .background(.white.opacity(0.2), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .stroke(.white.opacity(0.7), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)

        }
        .frame(maxWidth: .infinity)
    }
}

private struct FutureImagePair: View {
    let currentImagePath: String
    let futureImagePath: String
    let onChooseCurrent: () -> Void
    let onChooseFuture: () -> Void
    let onRemoveCurrent: () -> Void
    let onRemoveFuture: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            FutureImageSlot(
                title: "Current me",
                imagePath: currentImagePath,
                placeholderIcon: "person.crop.square",
                onChoose: onChooseCurrent,
                onRemove: onRemoveCurrent
            )
            FutureImageSlot(
                title: "Future visualization",
                imagePath: futureImagePath,
                placeholderIcon: "sparkles",
                onChoose: onChooseFuture,
                onRemove: onRemoveFuture
            )
        }
    }
}

private struct FutureImageSlot: View {
    let title: String
    let imagePath: String
    let placeholderIcon: String
    let onChoose: () -> Void
    let onRemove: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(LevelUpFont.captionEmphasized())
                .foregroundStyle(LevelUpColor.glassText.opacity(0.76))

            Button(action: onChoose) {
                GeometryReader { proxy in
                    let side = proxy.size.width
                    ZStack(alignment: .topTrailing) {
                        if imagePath.isEmpty == false, let image = UIImage(contentsOfFile: imagePath) {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: side, height: side)
                                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                        } else {
                            VStack(spacing: 8) {
                                Image(systemName: placeholderIcon)
                                    .font(.system(size: 22, weight: .regular))
                                Text(L("Add image"))
                                    .font(LevelUpFont.captionEmphasized())
                            }
                            .foregroundStyle(LevelUpColor.glassText.opacity(0.84))
                            .frame(width: side, height: side)
                        }

                        if imagePath.isEmpty == false {
                            Button(action: onRemove) {
                                Image(systemName: "xmark")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundStyle(LevelUpColor.glassText)
                                    .frame(width: 24, height: 24)
                                    .background(.black.opacity(0.28), in: Circle())
                            }
                            .buttonStyle(.plain)
                            .padding(8)
                        }
                    }
                    .frame(width: side, height: side)
                    .background(.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.white.opacity(0.64), lineWidth: 1))
                }
                .aspectRatio(1, contentMode: .fit)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct LifeAreaSummaryCard: View {
    let area: String
    let vision: String
    let iconName: String
    let goals: [Goal]
    let onSelectGoal: (Goal) -> Void

    var body: some View {
        VStack(spacing: 12) {
            Circle()
                .fill(.white.opacity(0.20))
                .frame(width: 54, height: 54)
                .overlay(
                    Image(systemName: iconName)
                        .font(.system(size: 21, weight: .semibold))
                        .foregroundStyle(LevelUpColor.glassText)
                )

            Text(area)
                .font(LevelUpFont.body1Emphasized())
                .foregroundStyle(LevelUpColor.glassText)
                .multilineTextAlignment(.center)
                .lineLimit(2)

            Text(vision)
                .font(LevelUpFont.body2())
                .foregroundStyle(LevelUpColor.glassText.opacity(0.76))
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .lineLimit(3)
        }
        .frame(width: 106, height: 154, alignment: .top)
        .padding(.vertical, 6)
        .overlay(alignment: .trailing) {
            Rectangle()
                .fill(.white.opacity(0.24))
                .frame(width: 1)
                .padding(.vertical, 18)
        }
    }

}

private struct LifeAreaGoalsSelection: Identifiable {
    let area: String
    let vision: String
    let goals: [Goal]

    var id: String { area }
}

private struct LifeAreaGoalsScreen: View {
    let selection: LifeAreaGoalsSelection
    let onSelectGoal: (Goal) -> Void
    let onClose: () -> Void

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(selection.area)
                                .font(LevelUpFont.titleLarge())
                                .foregroundStyle(LevelUpColor.ink)
                            Text(selection.vision)
                                .font(LevelUpFont.body())
                                .foregroundStyle(LevelUpColor.ink.opacity(0.72))
                                .lineLimit(3)
                        }
                        Spacer()
                        Button(action: onClose) {
                            Image(systemName: "xmark")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                                .frame(width: 48, height: 48)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 58)

                    if selection.goals.isEmpty == false {
                        LifeAreaGoalPathTimeline(goals: selection.goals)
                    }

                    if selection.goals.isEmpty {
                        EmptyGlassState(icon: "flag", title: "No goals yet", subtitle: "Create your first goal for this area.", colorScheme: .lightOnGlass)
                    } else {
                        VStack(spacing: 12) {
                            ForEach(selection.goals) { goal in
                                Button {
                                    onSelectGoal(goal)
                                } label: {
                                    LifeAreaGoalRow(goal: goal)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 40)
            }
        }
    }
}

private struct LifeAreaGoalPathTimeline: View {
    let goals: [Goal]
    private let calendar = Calendar.current

    private var sortedGoals: [Goal] {
        goals.sorted { goalDate($0) < goalDate($1) }
    }

    var body: some View {
        LevelUpFrostedGlassCard(cornerRadius: 24, contentPadding: 16, glassOverlayOpacity: 0.12) {
            VStack(alignment: .leading, spacing: 14) {
                Text(L("GOAL PATH"))
                    .font(LevelUpFont.eyebrow())
                    .tracking(1.6)
                    .foregroundStyle(LevelUpColor.glassText.opacity(0.74))

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .bottom, spacing: 0) {
                        ForEach(Array(sortedGoals.enumerated()), id: \.element.id) { index, goal in
                            goalStep(goal, index: index)

                            if index < sortedGoals.count - 1 {
                                ascendingConnector(index: index)
                            }
                        }
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 2)
                }
            }
        }
    }

    private func goalStep(_ goal: Goal, index: Int) -> some View {
        let isComplete = goal.completed
        return VStack(spacing: 8) {
            Circle()
                .fill(isComplete ? LevelUpColor.glassText.opacity(0.90) : .white.opacity(0.12))
                .frame(width: 34, height: 34)
                .overlay(
                    Image(systemName: isComplete ? "checkmark" : "flag")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(isComplete ? LevelUpColor.ink : LevelUpColor.glassText)
                )
                .overlay(Circle().stroke(LevelUpColor.glassText.opacity(0.74), lineWidth: 1.1))

            Text(goal.title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(LevelUpColor.glassText)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(width: 86)

            Text(shortDate(goalDate(goal)))
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(LevelUpColor.glassText.opacity(0.68))
        }
        .offset(y: CGFloat(max(0, 3 - index)) * 8)
        .frame(width: 92)
    }

    private func ascendingConnector(index: Int) -> some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: 48))
            path.addLine(to: CGPoint(x: 42, y: 30))
        }
        .stroke(LevelUpColor.glassText.opacity(0.50), style: StrokeStyle(lineWidth: 1.4, lineCap: .round, dash: [4, 5]))
        .frame(width: 42, height: 70)
        .offset(y: CGFloat(max(0, 2 - index)) * 8)
    }

    private func goalDate(_ goal: Goal) -> Date {
        if let dueDate = goal.milestones.compactMap(\.dueDate).min() { return dueDate }
        if let completedAt = goal.completedAt { return completedAt }
        return Date()
    }

    private func shortDate(_ date: Date) -> String {
        date.formatted(.dateTime.month(.abbreviated).day().year())
    }
}

private struct LifeAreaGoalRow: View {
    let goal: Goal

    var body: some View {
        LevelUpFrostedGlassCard(cornerRadius: 24, contentPadding: 16, glassOverlayOpacity: 0.12) {
            HStack(spacing: 14) {
                Circle()
                    .fill(.white.opacity(0.22))
                    .frame(width: 46, height: 46)
                    .overlay(
                        Image(systemName: iconName)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(LevelUpColor.glassText)
                    )

                VStack(alignment: .leading, spacing: 5) {
                    Text(goal.title)
                        .font(LevelUpFont.heading5Emphasized())
                        .foregroundStyle(LevelUpColor.glassText)
                    Text(goal.timeline)
                        .font(LevelUpFont.caption())
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                }

                Spacer()

                RingProgressView(
                    progress: goal.progress,
                    label: "\(Int((goal.progress * 100).rounded()))%",
                    color: LevelUpColor.glassText,
                    size: 52,
                    trackColor: LevelUpColor.glassText.opacity(0.18),
                    labelColor: LevelUpColor.glassText,
                    lineWidth: 5,
                    labelFont: .system(size: 12, weight: .regular)
                )
            }
        }
    }


    private var iconName: String {
        switch goal.category {
        case "Health": return "dumbbell"
        case "Finance": return "dollarsign.circle"
        case "Personal": return "heart"
        case "Career": return "briefcase"
        case "Relationships": return "person.2"
        default: return "sparkles"
        }
    }
}

private struct FutureLetterCard: View {
    let userName: String

    var body: some View {
        LevelUpFrostedGlassCard(cornerRadius: 24, contentPadding: 18, glassOverlayOpacity: 0.10) {
            HStack(spacing: 16) {
                Circle()
                    .fill(.white.opacity(0.18))
                    .frame(width: 58, height: 58)
                    .overlay(
                        Image(systemName: "book")
                            .font(.system(size: 24, weight: .regular))
                            .foregroundStyle(LevelUpColor.glassText)
                    )

                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Text(L("FUTURE JOURNAL"))
                            .font(LevelUpFont.eyebrow())
                            .tracking(1.4)
                        Image(systemName: "sparkles")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundStyle(LevelUpColor.glassText.opacity(0.74))

                    Text(L("Write a letter to\nyour future self"))
                        .font(LevelUpFont.body1Emphasized())
                        .foregroundStyle(LevelUpColor.glassText)
                        .lineSpacing(2)

                    Text(L("Capture your dreams and remind Future %@ who she is becoming.", userName))
                        .font(LevelUpFont.caption())
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.70))
                        .lineLimit(2)
                }

                Spacer(minLength: 8)

                Image(systemName: "chevron.right")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(LevelUpColor.glassText.opacity(0.82))
            }
        }
    }
}

// MARK: - Future Journal

private struct FutureLetterScreen: View {
    @Environment(\.dismiss) private var dismiss
    let userName: String

    @AppStorage("level_up_future_letter_text") private var letterText = ""
    @AppStorage("level_up_future_letter_reminder_timestamp") private var reminderTimestamp: Double = 0
    @AppStorage("level_up_future_letter_delivery") private var deliveryMode = "app"
    @AppStorage("level_up_future_letter_email") private var deliveryEmail = ""
    @AppStorage("level_up_future_letter_draft_saved_at") private var draftSavedAt: Double = 0
    @AppStorage("level_up_future_letter_saved_at") private var savedAt: Double = 0
    @AppStorage("level_up_is_pro") private var isPro = false
    @State private var reminderDate = Calendar.current.date(byAdding: .month, value: 3, to: Date()) ?? Date()
    @State private var isShowingPaywall = false
    @State private var isEditingSavedLetter = false
    @FocusState private var isLetterEditorFocused: Bool

    var body: some View {
    ZStack {
        LevelUpAppBackground()
            .ignoresSafeArea()

        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 12) {

                // MARK: - Close button
                HStack {
                    Spacer()

                    Button {
                        saveDraft()
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                            .frame(width: 48, height: 48)
                            .background(
                                .ultraThinMaterial,
                                in: RoundedRectangle(
                                    cornerRadius: 18,
                                    style: .continuous
                                )
                            )
                            .overlay(
                                RoundedRectangle(
                                    cornerRadius: 18,
                                    style: .continuous
                                )
                                .stroke(.white.opacity(0.70), lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 62)

                // MARK: - Header
                Text(L("Letter to your future self"))
                    .font(LevelUpFont.heading2())
                    .tracking(-1.1)
                    .foregroundStyle(LevelUpColor.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(0.82)
                    .padding(.top, 18)

                Text(L("Write to Future %@. Choose when she should read it.", userName))
                    .font(LevelUpFont.body())
                    .italic()
                    .foregroundStyle(LevelUpColor.ink.opacity(0.72))
                    .padding(.top, -8)

                Rectangle()
                    .fill(LevelUpColor.ink.opacity(0.30))
                    .frame(width: 44, height: 1.4)
                    .padding(.top, 10)

                Text(letterStatusText)
                    .font(LevelUpFont.caption())
                    .foregroundStyle(LevelUpColor.ink.opacity(0.58))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 4)

                if hasSavedLetter && !isEditingSavedLetter {

                    savedLetterPreview

                } else {

                    // MARK: - Letter editor
                    LevelUpFrostedGlassCard(
                        cornerRadius: 22,
                        contentPadding: 12,
                        glassOverlayOpacity: 0.12
                    ) {
                        TextEditor(text: $letterText)
                            .font(.system(size: 17, weight: .regular))
                            .foregroundStyle(LevelUpColor.ink)
                            .tint(LevelUpColor.ink)
                            .frame(height: 300)
                            .focused($isLetterEditorFocused)
                            .scrollContentBackground(.hidden)
                            .overlay(alignment: .topLeading) {
                                if letterText
                                    .trimmingCharacters(in: .whitespacesAndNewlines)
                                    .isEmpty {

                                    Text(L("Dear future me..."))
                                        .font(.system(size: 17, weight: .regular))
                                        .foregroundStyle(
                                            LevelUpColor.ink.opacity(0.38)
                                        )
                                        .padding(.top, 8)
                                        .padding(.leading, 5)
                                        .allowsHitTesting(false)
                                }
                            }
                    }

                    // MARK: - Delivery
                    LevelUpFrostedGlassCard(
                        cornerRadius: 22,
                        contentPadding: 12,
                        glassOverlayOpacity: 0.10
                    ) {
                        VStack(alignment: .leading, spacing: 12) {

                            Text(L("DELIVERY"))
                                .font(.system(size: 12, weight: .semibold))
                                .tracking(1.4)
                                .foregroundStyle(
                                    LevelUpColor.ink.opacity(0.64)
                                )

                            HStack(spacing: 10) {
                                deliveryButton(
                                    title: "In app",
                                    icon: "bell",
                                    mode: "app"
                                )
                            }

                            HStack(
                                alignment: .center,
                                spacing: 10
                            ) {
                                Text(L("Remind me on"))
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(LevelUpColor.ink)
                                    .frame(
                                        width: 110,
                                        alignment: .leading
                                    )

                                compactDatePicker
                                    .frame(maxWidth: .infinity)

                                compactTimePicker
                                    .frame(width: 94)
                            }
                            .tint(LevelUpColor.ink)
                        }
                    }

                    // MARK: - Actions
                    HStack(spacing: 10) {

                        letterActionButton(
                            title: "Save draft",
                            isPrimary: false
                        ) {
                            saveDraft()
                            dismiss()
                        }

                        letterActionButton(
                            title: "Save",
                            isPrimary: true
                        ) {
                            saveLetter()
                            isEditingSavedLetter = false
                        }
                    }
                    .padding(.top, 4)
                    .padding(.bottom, 22)
                }
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 24)
            .frame(
                maxWidth: .infinity,
                alignment: .topLeading
            )
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            if isLetterEditorFocused {
                HStack {
                    Spacer()

                    keyboardDoneButton {
                        isLetterEditorFocused = false
                        dismissKeyboard()
                    }
                }
                .padding(.horizontal, 18)
                .frame(height: 44)
                .background(.ultraThinMaterial)
            }
        }
        .simultaneousGesture(
            TapGesture().onEnded {
                dismissKeyboard()
            }
        )
    }
    .onAppear {
        deliveryMode = "app"

        if reminderTimestamp > 0 {
            reminderDate = Date(
                timeIntervalSince1970: reminderTimestamp
            )
        }
    }
    .fullScreenCover(isPresented: $isShowingPaywall) {
        LevelUpPaywallView()
    }
}

    private var hasSavedLetter: Bool {
        savedAt > 0 && letterText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
    }

    private var savedLetterPreview: some View {
        VStack(alignment: .leading, spacing: 14) {
            LevelUpFrostedGlassCard(cornerRadius: 26, contentPadding: 18, glassOverlayOpacity: 0.12) {
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Label(L("Saved letter"), systemImage: "checkmark.circle")
                            .font(LevelUpFont.body2Emphasized())
                            .foregroundStyle(LevelUpColor.ink.opacity(0.76))
                        Spacer()
                        Text(formattedReminderDate)
                            .font(LevelUpFont.captionEmphasized())
                            .foregroundStyle(LevelUpColor.ink.opacity(0.56))
                    }

                    ScrollView(showsIndicators: false) {
                        Text(letterText)
                            .font(.system(size: 18, weight: .regular))
                            .lineSpacing(6)
                            .foregroundStyle(LevelUpColor.ink.opacity(0.88))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(height: 270)
                }
            }

            HStack(spacing: 12) {
                letterActionButton(title: "Delete", isPrimary: false) {
                    deleteSavedLetter()
                }

                letterActionButton(title: "Edit", isPrimary: true) {
                    isEditingSavedLetter = true
                }
            }
        }
        .padding(.bottom, 22)
    }

    private var formattedReminderDate: String {
        guard reminderTimestamp > 0 else { return "No reminder" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: Date(timeIntervalSince1970: reminderTimestamp))
    }

    private var compactDatePicker: some View {
        DatePicker(
            "",
            selection: $reminderDate,
            in: Date()...,
            displayedComponents: [.date]
        )
        .datePickerStyle(.compact)
        .labelsHidden()
        .environment(\.locale, Locale(identifier: "en_US"))
        .font(LevelUpFont.body2Emphasized())
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 8)
        .frame(height: 40)
        .background(.white.opacity(0.22), in: Capsule(style: .continuous))
    }

    private var compactTimePicker: some View {
        DatePicker(
            "",
            selection: $reminderDate,
            displayedComponents: [.hourAndMinute]
        )
        .datePickerStyle(.compact)
        .labelsHidden()
        .font(LevelUpFont.body2Emphasized())
        .padding(.horizontal, 8)
        .frame(height: 40)
        .background(.white.opacity(0.22), in: Capsule(style: .continuous))
    }

    private func letterActionButton(title: String, isPrimary: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(isPrimary ? .white : LevelUpColor.ink.opacity(0.74))
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(
                    isPrimary ? LevelUpColor.ink.opacity(0.68) : .white.opacity(0.12),
                    in: Capsule(style: .continuous)
                )
                .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func deliveryButton(title: String, icon: String, mode: String) -> some View {
        Button {
            if mode == "email", !levelUpStoreKitPaywallEnabled {
                return
            }
            if mode == "email", !isPro {
                isShowingPaywall = true
                return
            }
            deliveryMode = mode
        } label: {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundStyle(deliveryMode == mode ? .white : LevelUpColor.ink.opacity(0.72))
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(deliveryMode == mode ? LevelUpColor.ink.opacity(0.72) : .white.opacity(0.20), in: Capsule(style: .continuous))
            .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.56), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var letterStatusText: String {
        if savedAt > 0 {
            return "Saved. Lucy will remind you on the selected date."
        }
        if draftSavedAt > 0 || letterText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
            return "Draft saved. Come back here anytime to continue."
        }
        return ""
    }

    private func saveDraft() {
        guard letterText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false else { return }
        draftSavedAt = Date().timeIntervalSince1970
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.futureLetterSaved, [
            "mode": "draft",
            "has_reminder": reminderTimestamp > 0
        ])
    }

    private func saveLetter() {
        savedAt = Date().timeIntervalSince1970
        draftSavedAt = 0
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.futureLetterSaved, [
            "mode": "saved",
            "delivery_mode": deliveryMode
        ])
        saveReminder()
    }

    private func deleteSavedLetter() {
        letterText = ""
        savedAt = 0
        draftSavedAt = 0
        reminderTimestamp = 0
        deliveryEmail = ""
        deliveryMode = "app"
        isEditingSavedLetter = true
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [LucyNotificationService.futureLetterReminderId])
    }

    private func saveReminder() {
        reminderTimestamp = reminderDate.timeIntervalSince1970
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.futureLetterReminderSet, [
            "delivery_mode": deliveryMode,
            "days_until": max(0, Calendar.current.dateComponents([.day], from: Date(), to: reminderDate).day ?? 0)
        ])
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [LucyNotificationService.futureLetterReminderId])

        guard deliveryMode == "app", reminderDate > Date() else { return }
        let content = UNMutableNotificationContent()
        content.title = "A letter from your past self"
        content.body = "Future \(userName), you left yourself something important."
        content.sound = .default
        content.userInfo = ["route": "future_letter"]

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: LucyNotificationService.futureLetterReminderId, content: content, trigger: trigger)

        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else { return }
            UNUserNotificationCenter.current().add(request)
        }
    }

    private func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

private struct FutureLetterReadOnlyScreen: View {
    @Environment(\.dismiss) private var dismiss
    let userName: String

    @AppStorage("level_up_future_letter_text") private var letterText = ""

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()
            Color.black.opacity(0.10)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                                .frame(width: 48, height: 48)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 72)

                    Text("A letter for\nFuture \(userName)")
                        .font(LevelUpFont.heading2())
                        .tracking(-1.1)
                        .foregroundStyle(LevelUpColor.ink)
                        .lineSpacing(-1)

                    LevelUpFrostedGlassCard(cornerRadius: 26, contentPadding: 22, glassOverlayOpacity: 0.12) {
                        Text(letterText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "No letter saved yet." : letterText)
                            .font(.system(size: 19, weight: .regular))
                            .lineSpacing(6)
                            .foregroundStyle(LevelUpColor.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    Spacer(minLength: 34)
                }
                .padding(.horizontal, 28)
            }
        }
    }
}

private struct FutureTimelineItem: Identifiable {
    let id: String
    let area: String
    let title: String
    let date: Date
    let isComplete: Bool
    let progress: Double
}

private struct LifeAreaTimelineCard: View {
    let items: [FutureTimelineItem]
    let scopeLabel: String

    var body: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Text(L("TIMELINE"))
                        .font(LevelUpFont.eyebrow())
                        .tracking(1.8)
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                    Image(systemName: "info.circle")
                        .font(.system(size: 16))
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                    Spacer()
                    Text(scopeLabel)
                        .font(LevelUpFont.caption())
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.62))
                        .lineLimit(1)
                }

                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(items.prefix(8).enumerated()), id: \.element.id) { index, item in
                        FutureTimelineRow(
                            item: item,
                            isLast: index == min(items.count, 8) - 1
                        )
                    }
                }
            }
        }
    }
}

private struct FutureTimelineRow: View {
    let item: FutureTimelineItem
    let isLast: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(item.isComplete ? .white.opacity(0.86) : .white.opacity(0.24))
                        .frame(width: 30, height: 30)
                    Circle()
                        .stroke(.white.opacity(0.86), lineWidth: 2)
                        .frame(width: 30, height: 30)
                    if item.isComplete {
                        Image(systemName: "checkmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(LevelUpColor.ink)
                    }
                }

                if isLast == false {
                    Rectangle()
                        .fill(.white.opacity(0.35))
                        .frame(width: 2, height: 58)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(item.date.formatted(date: .abbreviated, time: .omitted))
                    .font(LevelUpFont.body1Emphasized())
                    .foregroundStyle(LevelUpColor.glassText)
                Text(item.title)
                    .font(LevelUpFont.body1())
                    .foregroundStyle(LevelUpColor.glassText)
                    .lineLimit(2)
                Text(item.area)
                    .font(LevelUpFont.body2Emphasized())
                    .foregroundStyle(LevelUpColor.glassText)
            }
            .padding(.bottom, isLast ? 0 : 14)

            Spacer()
        }
    }
}

struct MotivatePlaceholderView: View {
    @EnvironmentObject private var state: LevelUpAppState
    @State private var selectedTopic: MotivateTopic = .all
    @State private var selectedVideo: PresentedLucyVideo?
    @State private var isShowingBoxBreathing = false
    @State private var isShowingDailyReflection = false
    @State private var isShowingGrounding = false
    @State private var isShowingIkigai = false
    @AppStorage("level_up_daily_reflection_text") private var dailyReflectionText = ""
    private let tiktokProfileURL = URL(string: "https://www.tiktok.com/@levelupbylucy")!

    private var videos: [LucyVideo] {
        let filtered = state.lucyVideos.filter { selectedTopic.matches($0) }
        return filtered
    }

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    MotivateHeader()
                        .padding(.horizontal, 16)

                    motivateTopicFilterBar(width: geometry.size.width)

                    activityContent(width: geometry.size.width)

                    if selectedTopic != .all {
                        fromLucyVideosBlock(width: geometry.size.width)
                    }
                }
                .frame(width: geometry.size.width, alignment: .leading)
                .padding(.bottom, 110)
            }
            .background {
                LevelUpAppBackground()
                    .ignoresSafeArea()
            }
        }
        .fullScreenCover(item: $selectedVideo) { video in
            LucyFullScreenVideoPlayer(url: video.url, tiktokURL: video.tiktokURL)
        }
        .fullScreenCover(isPresented: $isShowingBoxBreathing) {
            BoxBreathingSessionView()
        }
        .fullScreenCover(isPresented: $isShowingDailyReflection) {
            DailyReflectionScreen(text: $dailyReflectionText)
        }
        .fullScreenCover(isPresented: $isShowingGrounding) {
            Grounding54321Screen()
        }
        .fullScreenCover(isPresented: $isShowingIkigai) {
            IkigaiScreen()
        }
        .onAppear {
            LevelUpAnalytics.screen("motivate", class: "MotivatePlaceholderView")
        }
    }

    private func shows(_ topic: MotivateTopic) -> Bool {
        selectedTopic == .all || selectedTopic == topic
    }

    @ViewBuilder
    private func activityContent(width: CGFloat) -> some View {
        if selectedTopic == .all {
            HStack(spacing: 10) {
                DailyQuoteMotivateCard(quote: state.quoteOfTheDay)
                    .frame(width: (width - 26) / 2)
                    .frame(height: 192)

                VStack(spacing: 10) {
                    Button {
                        LevelUpAnalytics.screen("box_breathing", class: "BoxBreathingSessionView")
                        isShowingBoxBreathing = true
                    } label: {
                        BoxBreathingBannerCard()
                    }
                    .buttonStyle(.plain)

                    Button {
                        LevelUpAnalytics.screen("daily_reflection", class: "DailyReflectionScreen")
                        isShowingDailyReflection = true
                    } label: {
                        DailyReflectionBannerCard()
                    }
                    .buttonStyle(.plain)
                }
                .frame(width: (width - 26) / 2)
                .frame(height: 192)
            }
            .padding(.horizontal, 8)

            fromLucyVideosBlock(width: width)
                .padding(.top, -16)

            FocusSessionCard()
                .padding(.horizontal, 8)
                .padding(.top, -10)

            Button {
                LevelUpAnalytics.screen("grounding_54321", class: "Grounding54321Screen")
                isShowingGrounding = true
            } label: {
                Grounding54321BannerCard()
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 8)
            .padding(.top, -10)

            Button {
                LevelUpAnalytics.screen("ikigai", class: "IkigaiScreen")
                isShowingIkigai = true
            } label: {
                IkigaiBannerCard()
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 8)
            .padding(.top, -10)
        } else {
            VStack(alignment: .leading, spacing: 10) {
                if selectedTopic == .motivation {
                    DailyQuoteMotivateCard(quote: state.quoteOfTheDay)
                        .frame(width: (width - 26) / 2)
                }

                if selectedTopic == .mindset {
                    Button {
                        LevelUpAnalytics.screen("box_breathing", class: "BoxBreathingSessionView")
                        isShowingBoxBreathing = true
                    } label: {
                        BoxBreathingBannerCard()
                            .frame(width: (width - 26) / 2)
                    }
                    .buttonStyle(.plain)

                    Button {
                        LevelUpAnalytics.screen("grounding_54321", class: "Grounding54321Screen")
                        isShowingGrounding = true
                    } label: {
                        Grounding54321BannerCard()
                    }
                    .buttonStyle(.plain)
                }

                if selectedTopic == .growth {
                    Button {
                        LevelUpAnalytics.screen("daily_reflection", class: "DailyReflectionScreen")
                        isShowingDailyReflection = true
                    } label: {
                        DailyReflectionBannerCard()
                            .frame(width: (width - 26) / 2)
                    }
                    .buttonStyle(.plain)

                    Button {
                        LevelUpAnalytics.screen("ikigai", class: "IkigaiScreen")
                        isShowingIkigai = true
                    } label: {
                        IkigaiBannerCard()
                    }
                    .buttonStyle(.plain)
                }

                if selectedTopic == .discipline {
                    FocusSessionCard()
                }
            }
            .padding(.horizontal, 8)
        }
    }

    private func fromLucyVideosBlock(width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            FromLucySectionHeader()
                .padding(.horizontal, 14)
                .padding(.top, 6)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(videos) { video in
                        LucyVideoCoverCard(video: video, width: width * 0.62, height: 238) {
                            if let url = await state.videoURL(for: video) {
                                await MainActor.run {
                                    LevelUpAnalytics.log(LevelUpAnalyticsEvent.lucyVideoOpened, [
                                        "video_id": video.id,
                                        "topic": selectedTopic.rawValue
                                    ])
                                    selectedVideo = PresentedLucyVideo(url: url, tiktokURL: tiktokProfileURL)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 8)
            }
            .frame(width: width, alignment: .leading)

            if videos.isEmpty {
                Text(L("More videos are coming soon."))
                    .font(LevelUpFont.bodyStrong())
                    .foregroundStyle(LevelUpColor.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 12)
            }
        }
        .padding(.top, 10)
        .padding(.bottom, 10)
        .background(.white.opacity(0))
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(.white.opacity(0.72), lineWidth: 0)
        )
        
    }

    private func motivateTopicFilterBar(width: CGFloat) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(MotivateTopic.displayOrder) { topic in
                    Button {
                        selectedTopic = topic
                        LevelUpAnalytics.log(LevelUpAnalyticsEvent.motivateTopicViewed, [
                            "topic": topic.rawValue
                        ])
                    } label: {
                        Text(topic.title)
                            .font(LevelUpFont.body2Emphasized())
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .foregroundStyle(LevelUpColor.glassText)
                            .background(
                                selectedTopic == topic ? Color.white.opacity(0.30) : Color.clear,
                                in: Capsule(style: .continuous)
                            )
                            .overlay(
                                Capsule(style: .continuous)
                                    .stroke(selectedTopic == topic ? Color.white.opacity(0.86) : .white.opacity(0.7), lineWidth: selectedTopic == topic ? 1.2 : 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 2)
            .padding(.horizontal, 16)
        }
        .frame(width: width, alignment: .leading)
    }
}

private struct FocusSessionCard: View {
    @State private var selectedMinutes = 5
    @State private var isRunning = false
    @State private var endDate = Date()
    @State private var remainingSeconds = 5 * 60
    @State private var isShowingFocusSession = false

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        LevelUpFrostedGlassCard(
            cornerRadius: 26,
            contentPadding: 16,
            glassOverlayColor: Color(hex: 0x575757),
            glassOverlayOpacity: 0.22
        ) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(L("%d MIN FOCUS SESSION", selectedMinutes))
                        .font(LevelUpFont.body1Emphasized())
                        .tracking(0.7)
                        .foregroundStyle(LevelUpColor.glassText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                    ScienceBasedTag(
                        title: L("Focus Session"),
                        evidence: .focusSession
                    )
                }

                Text(L("Short focused sessions boost productivity\nand reduce stress."))
                    .font(.system(size: 14, weight: .regular))
                    .lineSpacing(4)
                    .foregroundStyle(LevelUpColor.glassText.opacity(0.82))

                HStack(alignment: .top, spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(.ultraThinMaterial)
                            .frame(width: 104, height: 104)
                            .overlay(Circle().stroke(.white.opacity(0.82), lineWidth: 2))
                            .shadow(color: .white.opacity(0.24), radius: 18)

                        Circle()
                            .stroke(.white.opacity(0.28), style: StrokeStyle(lineWidth: 1, dash: [1, 8]))
                            .frame(width: 90, height: 90)

                        VStack(spacing: 2) {
                            Text(timeLabel)
                                .font(.system(size: 27, weight: .light))
                                .foregroundStyle(LevelUpColor.glassText)
                            Text(L("Focus time"))
                                .font(.system(size: 11, weight: .regular))
                                .foregroundStyle(LevelUpColor.glassText.opacity(0.78))
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text(L("Set focus time"))
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(LevelUpColor.glassText)

                        HStack(spacing: 8) {
                            ForEach([5, 10, 15, 25, 60], id: \.self) { minute in
                                Button {
                                    setMinutes(minute)
                                } label: {
                                    Text("\(minute)")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(LevelUpColor.glassText)
                                        .frame(width: 38, height: 34)
                                        .background(
                                            selectedMinutes == minute ? .white.opacity(0.26) : .white.opacity(0.09),
                                            in: RoundedRectangle(cornerRadius: 13, style: .continuous)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        HStack(spacing: 10) {
                            Button { adjustMinutes(by: -5) } label: {
                                Image(systemName: "minus")
                                    .font(.system(size: 13, weight: .bold))
                                    .frame(width: 34, height: 30)
                            }
                            .disabled(selectedMinutes <= 1)

                            Spacer(minLength: 8)

                            Text(L("%d min", selectedMinutes))
                                .font(.system(size: 13, weight: .semibold))
                                .frame(minWidth: 68)

                            Spacer(minLength: 8)

                            Button { adjustMinutes(by: 5) } label: {
                                Image(systemName: "plus")
                                    .font(.system(size: 13, weight: .bold))
                                    .frame(width: 34, height: 30)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .foregroundStyle(LevelUpColor.glassText)
                        .padding(5)
                        .background(.white.opacity(0.10), in: Capsule(style: .continuous))

                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }

                Button {
                    toggleTimer()
                } label: {
                    HStack {
                        Spacer()
                        Text(isRunning ? L("Pause Focus Session") : L("Start Focus Session"))
                            .font(.system(size: 16, weight: .semibold))
                        Image(systemName: isRunning ? "pause.fill" : "play.fill")
                            .font(.system(size: 15, weight: .semibold))
                        Spacer()
                    }
                    .foregroundStyle(LevelUpColor.glassText)
                    .frame(height: 44)
                    .background(.white.opacity(0.20), in: Capsule(style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .onReceive(timer) { _ in
            guard isRunning else { return }
            remainingSeconds = max(0, Int(endDate.timeIntervalSinceNow.rounded(.up)))
            if remainingSeconds <= 0 {
                isRunning = false
                remainingSeconds = selectedMinutes * 60
            }
        }
        .fullScreenCover(isPresented: $isShowingFocusSession) {
            FocusSessionFullScreenView(minutes: selectedMinutes)
        }
    }

    private var timeLabel: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func setMinutes(_ minute: Int) {
        selectedMinutes = min(120, max(1, minute))
        if !isRunning { remainingSeconds = selectedMinutes * 60 }
    }

    private func adjustMinutes(by value: Int) {
        setMinutes(selectedMinutes + value)
    }

    private func toggleTimer() {
        if isRunning {
            isRunning = false
            return
        }
        remainingSeconds = selectedMinutes * 60
        isShowingFocusSession = true
    }
}

private struct FocusSessionFullScreenView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    let minutes: Int

    @State private var startedAt = Date()
    @State private var remainingSeconds = 0
    @State private var isPaused = false
    @State private var didFinish = false
    @State private var pauseStartedAt: Date?
    @State private var liveActivity: Activity<FocusSessionActivityAttributes>?

    private let timer = Timer.publish(every: 0.2, on: .main, in: .common).autoconnect()

    private var totalSeconds: Int {
        max(1, minutes * 60)
    }

    private var progress: Double {
        1 - Double(max(0, remainingSeconds)) / Double(totalSeconds)
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            Color(hex: 0x575757)
                .opacity(0.18)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            GeometryReader { proxy in
                let isLandscape = verticalSizeClass == .compact || proxy.size.width > proxy.size.height
                let diameter = focusCircleDiameter(for: proxy.size)

                let ringWidth: CGFloat = isLandscape ? 4 : 8

                let timeFontSize: CGFloat = isLandscape
                    ? max(34, min(52, diameter * 0.20))
                    : 58

                let labelFontSize: CGFloat = isLandscape
                    ? max(14, min(18, diameter * 0.07))
                    : 18
                let landscapePauseX = min(
                    max(104, proxy.size.width * 0.88),
                    proxy.size.width - 104
                )
                let landscapePauseY = proxy.size.height * 0.50

                if isLandscape {

    // MARK: - LANDSCAPE

    ZStack {

        // Timer circle
        focusCircleView(
            diameter: diameter,
            ringWidth: ringWidth,
            timeFontSize: timeFontSize,
            labelFontSize: labelFontSize
        )
            .position(
                x: proxy.size.width * 0.50,
                y: proxy.size.height * 0.50
            )
            .zIndex(0)

        // Pause / Resume button
        if !didFinish {
            focusPauseButton(
                width: 176,
                height: 52
            )
            .position(
                x: landscapePauseX,
                y: landscapePauseY
            )
            .zIndex(2)
        }

        // Close button
        closeButton
            .position(
                x: landscapePauseX,
                y: landscapePauseY - 82
            )
            .zIndex(3)

        // Done button after focus completes
        if didFinish {
            Button {
                dismiss()
            } label: {
                Text(actionTitle)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 260)
                    .frame(height: 58)
                    .background(
                        .ultraThinMaterial,
                        in: Capsule(style: .continuous)
                    )
                    .overlay(
                        Capsule(style: .continuous)
                            .stroke(
                                .white.opacity(0.70),
                                lineWidth: 1
                            )
                    )
            }
            .buttonStyle(.plain)
            .position(
                x: proxy.size.width * 0.78,
                y: proxy.size.height * 0.50
            )
        }
    }
    .frame(
        width: proxy.size.width,
        height: proxy.size.height
    )

} else {

                    // MARK: - PORTRAIT

                    VStack {
                        HStack {
                            Spacer()

                            closeButton
                        }
                        .padding(.top, 62)
                        .padding(.horizontal, 24)

                        Spacer()

                        focusCircleView(
                            diameter: diameter,
                            ringWidth: ringWidth,
                            timeFontSize: timeFontSize,
                            labelFontSize: labelFontSize
                        )

                        if !didFinish {
                            focusPauseButton(
                                width: 176,
                                height: 52
                            )
                            .padding(.top, 18)
                        }

                        Spacer()

                        if didFinish {
                            Button {
                                dismiss()
                            } label: {
                                Text(actionTitle)
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 62)
                                    .background(
                                        .ultraThinMaterial,
                                        in: Capsule(style: .continuous)
                                    )
                                    .overlay(
                                        Capsule(style: .continuous)
                                            .stroke(
                                                .white.opacity(0.70),
                                                lineWidth: 1
                                            )
                                    )
                            }
                            .buttonStyle(.plain)
                            .padding(.horizontal, 34)
                            .padding(.bottom, 34)
                        }
                    }
                }
            }
        }
        .onAppear {
            LevelUpOrientationLock.set(.allButUpsideDown)
            startedAt = Date()
            remainingSeconds = totalSeconds
            didFinish = false
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.focusStarted, [
                "minutes": minutes,
                "source": "fullscreen"
            ])
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.focusSessionStarted, [
                "minutes": minutes,
                "source": "fullscreen"
            ])
            startLiveActivity()
        }
        .onDisappear {
            LevelUpOrientationLock.set(.portrait)
            endLiveActivity(afterCompletion: didFinish)
        }
        .onReceive(timer) { _ in
            guard !isPaused, !didFinish else { return }

            remainingSeconds = max(
                0,
                totalSeconds - Int(
                    Date()
                        .timeIntervalSince(startedAt)
                        .rounded(.down)
                )
            )

            if remainingSeconds <= 0 {
                remainingSeconds = 0
                didFinish = true
                LevelUpAnalytics.log(LevelUpAnalyticsEvent.focusCompleted, [
                    "minutes": minutes
                ])
                LevelUpAnalytics.log(LevelUpAnalyticsEvent.focusSessionCompleted, [
                    "minutes": minutes
                ])
                updateLiveActivity(isPaused: false)
                endLiveActivity(afterCompletion: true)
            }
        }
    }

    private var closeButton: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                .frame(width: 48, height: 48)
                .background(
                    .ultraThinMaterial,
                    in: RoundedRectangle(
                        cornerRadius: 18,
                        style: .continuous
                    )
                )
                .overlay(
                    RoundedRectangle(
                        cornerRadius: 18,
                        style: .continuous
                    )
                    .stroke(
                        .white.opacity(0.70),
                        lineWidth: 1
                    )
                )
        }
        .buttonStyle(.plain)
    }

    private var timeLabel: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60

        return String(
            format: "%02d:%02d",
            minutes,
            seconds
        )
    }

    private func focusCircleView(
        diameter: CGFloat,
        ringWidth: CGFloat,
        timeFontSize: CGFloat,
        labelFontSize: CGFloat
    ) -> some View {
        ZStack {
            Circle()
                .stroke(
                    .white.opacity(0.18),
                    lineWidth: ringWidth
                )

            Circle()
                .trim(
                    from: 0,
                    to: progress
                )
                .stroke(
                    .white.opacity(0.92),
                    style: StrokeStyle(
                        lineWidth: ringWidth,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))

            FocusGlowLight()
                .offset(
                    glowOffset(
                        size: diameter * 0.96
                    )
                )

            VStack(spacing: 8) {
                Text(timeLabel)
                    .font(
                        .system(
                            size: timeFontSize,
                            weight: .light
                        )
                    )
                    .foregroundStyle(LevelUpColor.ink)

                Text(
                    didFinish
                        ? L("Focus complete")
                        : L("%d min focus", minutes)
                )
                .font(
                    .system(
                        size: labelFontSize,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    LevelUpColor.ink.opacity(0.70)
                )

                if didFinish {
                    Text(L("Nice work. Take one breath before you return."))
                        .font(
                            .system(
                                size: 15,
                                weight: .regular
                            )
                        )
                        .multilineTextAlignment(.center)
                        .foregroundStyle(
                            LevelUpColor.ink.opacity(0.62)
                        )
                        .padding(.horizontal, 28)
                }
            }
        }
        .frame(
            width: diameter,
            height: diameter
        )
        .contentShape(Circle())
        .onTapGesture {
            guard didFinish == false else { return }
            togglePause()
        }
    }

    private func focusPauseButton(
        width: CGFloat,
        height: CGFloat
    ) -> some View {
        Button {
            togglePause()
        } label: {
            HStack(spacing: 10) {
                Text(
                    isPaused
                        ? L("Resume")
                        : L("Pause")
                )

                Image(
                    systemName: isPaused
                        ? "play.fill"
                        : "pause.fill"
                )
            }
            .font(
                .system(
                    size: 18,
                    weight: .semibold
                )
            )
            .foregroundStyle(.white)
            .frame(
                width: width,
                height: height
            )
            .background(
                .ultraThinMaterial,
                in: Capsule(style: .continuous)
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(
                        .white.opacity(0.70),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private func togglePause() {
        if isPaused {
            if let pauseStartedAt {
                startedAt = startedAt.addingTimeInterval(
                    Date()
                        .timeIntervalSince(pauseStartedAt)
                )
            }

            pauseStartedAt = nil
            isPaused = false
            updateLiveActivity(isPaused: false)

        } else {
            pauseStartedAt = Date()
            isPaused = true
            updateLiveActivity(isPaused: true)
        }
    }

    private var actionTitle: String {
        if didFinish {
            return L("Done")
        }

        return isPaused
            ? L("Resume")
            : L("Pause")
    }

    private func glowOffset(
        size: CGFloat
    ) -> CGSize {
        let radius = size / 2
        let angle =
            progress * 2 * Double.pi
            - Double.pi / 2

        return CGSize(
            width: CGFloat(cos(angle)) * radius,
            height: CGFloat(sin(angle)) * radius
        )
    }

    private func focusCircleDiameter(
        for size: CGSize
    ) -> CGFloat {
        let isLandscape =
            size.width > size.height

        if isLandscape {
            return min(
                size.height * 0.72,
                570
            )
        } else {
            return min(
                size.width * 0.82,
                340
            )
        }
    }

    private func liveActivityState(
        isPaused: Bool
    ) -> FocusSessionActivityAttributes.ContentState {
        FocusSessionActivityAttributes.ContentState(
            endDate: Date().addingTimeInterval(
                TimeInterval(
                    max(
                        0,
                        remainingSeconds
                    )
                )
            ),
            isPaused: isPaused,
            title: L("%d min focus", minutes)
        )
    }

    private func startLiveActivity() {
        guard liveActivity == nil else { return }
        guard #available(iOS 16.2, *) else { return }

        let attributes =
            FocusSessionActivityAttributes(
                title: L("%d min focus", minutes)
            )

        let state =
            liveActivityState(
                isPaused: false
            )

        do {
            liveActivity =
                try Activity<
                    FocusSessionActivityAttributes
                >.request(
                    attributes: attributes,
                    content: ActivityContent(
                        state: state,
                        staleDate: state.endDate
                            .addingTimeInterval(30)
                    ),
                    pushType: nil
                )

        } catch {
            liveActivity = nil
        }
    }

    private func updateLiveActivity(
        isPaused: Bool
    ) {
        guard #available(iOS 16.2, *),
              let liveActivity
        else {
            return
        }

        let state =
            liveActivityState(
                isPaused: isPaused
            )

        Task {
            await liveActivity.update(
                ActivityContent(
                    state: state,
                    staleDate: state.endDate
                        .addingTimeInterval(30)
                )
            )
        }
    }

    private func endLiveActivity(
        afterCompletion: Bool
    ) {
        guard #available(iOS 16.2, *),
              let liveActivity
        else {
            return
        }

        let state =
            liveActivityState(
                isPaused: didFinish
            )

        self.liveActivity = nil

        Task {
            await liveActivity.end(
                ActivityContent(
                    state: state,
                    staleDate: nil
                ),
                dismissalPolicy:
                    afterCompletion
                    ? .after(
                        Date()
                            .addingTimeInterval(60)
                    )
                    : .immediate
            )
        }
    }
}

private struct FocusGlowLight: View {
    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [.white.opacity(0.90), .white.opacity(0.36), .clear],
                    center: .center,
                    startRadius: 0,
                    endRadius: 28
                )
            )
            .frame(width: 56, height: 56)
            .blur(radius: 2)
            .blendMode(.screen)
            .allowsHitTesting(false)
    }
}

private struct Grounding54321BannerCard: View {
    var body: some View {
        LevelUpFrostedGlassCard(
            cornerRadius: 22,
            contentPadding: 14,
            glassOverlayColor: .white,
            glassOverlayOpacity: 0.08
        ) {
            HStack(spacing: 14) {
                Circle()
                    .fill(.white.opacity(0.16))
                    .frame(width: 54, height: 54)
                    .overlay(
                        Image(systemName: "hand.raised")
                            .font(.system(size: 22, weight: .medium))
                            .foregroundStyle(LevelUpColor.glassText)
                    )

                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(L("5-4-3-2-1 RESET"))
                            .font(LevelUpFont.body1Emphasized())
                            .tracking(0.8)
                            .foregroundStyle(LevelUpColor.glassText)
                            .lineLimit(1)
                            .minimumScaleFactor(0.78)

                        ScienceBasedTag(
                            title: L("5-4-3-2-1 Reset"),
                            evidence: .sensoryGrounding
                        )
                    }

                    Text(L("Ground yourself through your senses."))
                        .font(LevelUpFont.body2())
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.78))
                }

                Spacer(minLength: 10)

                Image(systemName: "arrow.right")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(LevelUpColor.glassText)
            }
        }
    }
}

private struct SavedGrounding54321Card: View {
    let text: String
    let savedAt: Double
    let onEdit: () -> Void
    let onDelete: () -> Void
    @State private var dragOffset: CGFloat = 0
    @State private var isShowingActions = false

    var body: some View {
        ZStack(alignment: .trailing) {
            HStack(spacing: 0) {
                Button(action: onEdit) {
                    Image(systemName: "pencil")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.86))
                        .frame(width: 58)
                        .frame(maxHeight: .infinity)
                        .background(.white.opacity(0.72))
                }
                .buttonStyle(.plain)

                Button(role: .destructive, action: onDelete) {
                    Image(systemName: "trash")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(LevelUpColor.glassText)
                        .frame(width: 58)
                        .frame(maxHeight: .infinity)
                        .background(LevelUpColor.destructive.opacity(0.88))
                }
                .buttonStyle(.plain)
            }
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .opacity(isShowingActions || dragOffset < -12 ? 1 : 0)

            LevelUpFrostedGlassCard(
                cornerRadius: 22,
                contentPadding: 14,
                glassOverlayColor: Color(hex: 0x575757),
                glassOverlayOpacity: 0.18
            ) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Label(L("Saved reset"), systemImage: "checkmark.circle")
                            .font(LevelUpFont.body2Emphasized())
                            .foregroundStyle(LevelUpColor.glassText)
                        Spacer()
                        Text(savedDateText)
                            .font(LevelUpFont.caption())
                            .foregroundStyle(LevelUpColor.glassText.opacity(0.68))
                    }

                    Text(text)
                        .font(LevelUpFont.caption())
                        .lineSpacing(3)
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.82))
                        .lineLimit(4)
                }
            }
            .offset(x: dragOffset)
        }
        .contentShape(Rectangle())
        .highPriorityGesture(
            DragGesture(minimumDistance: 18)
                .onChanged { value in
                    let horizontal = value.translation.width
                    let vertical = value.translation.height
                    guard abs(horizontal) > abs(vertical) else { return }
                    if horizontal < 0 {
                        dragOffset = max(horizontal, -116)
                        isShowingActions = true
                    } else if isShowingActions {
                        dragOffset = min(horizontal - 116, 0)
                    }
                }
                .onEnded { value in
                    let horizontal = value.translation.width
                    withAnimation(.spring(response: 0.24, dampingFraction: 0.86)) {
                        if horizontal < -70 {
                            dragOffset = -116
                            isShowingActions = true
                        } else {
                            dragOffset = 0
                            isShowingActions = false
                        }
                    }
                }
        )
    }

    private var savedDateText: String {
        guard savedAt > 0 else { return L("Today") }
        return Date(timeIntervalSince1970: savedAt).formatted(date: .abbreviated, time: .shortened)
    }
}

private struct IkigaiBannerCard: View {
    var body: some View {
        LevelUpFrostedGlassCard(
            cornerRadius: 22,
            contentPadding: 14,
            glassOverlayColor: .black,
            glassOverlayOpacity: 0.92
        ) {
            HStack(spacing: 14) {
                Circle()
                    .fill(.white.opacity(0.14))
                    .frame(width: 54, height: 54)
                    .overlay(
                        Image(systemName: "sparkles")
                            .font(.system(size: 22, weight: .medium))
                            .foregroundStyle(.white)
                    )

                VStack(alignment: .leading, spacing: 5) {
                    Text(L("IKIGAI"))
                        .font(LevelUpFont.body1Emphasized())
                        .tracking(0.8)
                        .foregroundStyle(.white)

                    Text(L("Find what pulls you forward."))
                        .font(LevelUpFont.body2())
                        .foregroundStyle(.white.opacity(0.76))
                        .lineLimit(2)
                }

                Spacer(minLength: 10)

                Image(systemName: "arrow.right")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
            }
        }
    }
}

private struct FromLucySectionHeader: View {
    var body: some View {
        Text(L("FROM LUCY"))
            .font(LevelUpFont.body1())
            .foregroundStyle(LevelUpColor.ink)
            .tracking(2.2)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct IkigaiScreen: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 22) {
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.86))
                            .frame(width: 48, height: 48)
                            .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.32), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }

                Text(L("Ikigai"))
                    .font(LevelUpFont.heading2())
                    .foregroundStyle(.white)

                Text(L("Explore Ikigai, a Japanese concept that means \"a reason for being.\" It is the intersection of what you love, what you are good at, what the world needs, and what you can be paid for."))
                    .font(LevelUpFont.body1())
                    .lineSpacing(6)
                    .foregroundStyle(.white.opacity(0.76))

                BundledImage(name: "ikigai", contentMode: .fit)
                    .padding(.top, 16)
                    .padding(.horizontal, -20)
                    .frame(maxWidth: .infinity)
                    .frame(height: 370)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(.white.opacity(0.18), lineWidth: 0)
                    )

               /* VStack(spacing: 12) {
                    ikigaiPrompt("What do I love?")
                    ikigaiPrompt("What am I naturally good at?")
                    ikigaiPrompt("What does my world need from me?")
                    ikigaiPrompt("What can I build or offer sustainably?")
                }*/

                Spacer()
            }
            .padding(.horizontal, 28)
            .padding(.top, 32)
            .padding(.bottom, 34)
        }
    }

    private func ikigaiPrompt(_ title: String) -> some View {
        Text(title)
            .font(LevelUpFont.body1Emphasized())
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.24), lineWidth: 1))
    }
}

private struct Grounding54321Screen: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("level_up_grounding_54321_saved_text") private var savedGroundingText = ""
    @AppStorage("level_up_grounding_54321_saved_at") private var savedGroundingAt: Double = 0
    @State private var answers = Array(repeating: "", count: 5)
    @FocusState private var focusedPrompt: Int?

    private let prompts: [(count: String, title: String, subtitle: String, icon: String)] = [
        ("5", "Things you can see", "Look around and name five visible details.", "eye"),
        ("4", "Things you can touch", "Notice textures, temperature, pressure or weight.", "hand.tap"),
        ("3", "Things you can hear", "Listen for three sounds near or far.", "ear"),
        ("2", "Things you can smell", "Find two scents, even very subtle ones.", "nose"),
        ("1", "Thing you can taste", "Notice one taste or sensation in your mouth.", "mouth")
    ]

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()
            Color.black.opacity(0.10)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                                .frame(width: 48, height: 48)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 62)

                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 8) {
                            Text(L("5-4-3-2-1"))
                                .font(LevelUpFont.heading2())
                                .tracking(-1.1)
                                .foregroundStyle(LevelUpColor.ink)
                            ScienceBasedTag(
                                title: L("5-4-3-2-1 Reset"),
                                evidence: .sensoryGrounding
                            )
                        }

                        Text(L("Reset through your senses."))
                            .font(LevelUpFont.heading2())
                            .tracking(-1.1)
                            .italic()
                            .foregroundStyle(LevelUpColor.ink)
                    }

                    Text(L("Let your attention land on the world around you."))
                        .font(LevelUpFont.body1())
                        .lineSpacing(5)
                        .foregroundStyle(LevelUpColor.ink.opacity(0.76))

                    if savedGroundingText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
                        SavedGrounding54321Card(
                            text: savedGroundingText,
                            savedAt: savedGroundingAt,
                            onEdit: loadSavedGroundingForEditing,
                            onDelete: deleteSavedGrounding
                        )
                    }

                    VStack(spacing: 12) {
                        ForEach(prompts.indices, id: \.self) { index in
                            groundingPrompt(index)
                        }
                    }

                    HStack(spacing: 12) {
                        Button {
                            answers = Array(repeating: "", count: prompts.count)
                            dismissKeyboard()
                        } label: {
                            Text(L("Clear"))
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink.opacity(0.72))
                                .frame(maxWidth: .infinity)
                                .frame(height: 58)
                                .background(.white.opacity(0.12), in: Capsule(style: .continuous))
                                .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)

                        Button {
                            dismissKeyboard()
                            saveGroundingReset()
                        } label: {
                            Text(L("Save"))
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(LevelUpColor.glassText)
                                .frame(maxWidth: .infinity)
                                .frame(height: 58)
                                .background(.ultraThinMaterial, in: Capsule(style: .continuous))
                                .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.bottom, 34)
                }
                .padding(.horizontal, 28)
            }
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    keyboardDoneButton { dismissKeyboard() }
                }
            }
            .simultaneousGesture(TapGesture().onEnded { dismissKeyboard() })
            .ignoresSafeArea(.keyboard, edges: .bottom)
        }
    }

    private func groundingPrompt(_ index: Int) -> some View {
        let prompt = prompts[index]
        return LevelUpFrostedGlassCard(cornerRadius: 22, contentPadding: 16, glassOverlayOpacity: 0.10) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    Circle()
                        .fill(.white.opacity(0.18))
                        .frame(width: 50, height: 50)
                        .overlay(Text(prompt.count).font(.system(size: 22, weight: .bold)).foregroundStyle(LevelUpColor.glassText))

                    VStack(alignment: .leading, spacing: 4) {
                        Label(L(prompt.title), systemImage: prompt.icon)
                            .font(LevelUpFont.body1Emphasized())
                            .foregroundStyle(LevelUpColor.glassText)
                        Text(L(prompt.subtitle))
                            .font(LevelUpFont.caption())
                            .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                    }
                }

                TextField(L("Write here"), text: $answers[index], axis: .vertical)
                    .font(LevelUpFont.body1())
                    .textInputAutocapitalization(.sentences)
                    .focused($focusedPrompt, equals: index)
                    .submitLabel(.done)
                    .foregroundStyle(LevelUpColor.glassText)
                    .padding(14)
                    .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
    }

    private func dismissKeyboard() {
        focusedPrompt = nil
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private func saveGroundingReset() {
        let rows = prompts.indices.compactMap { index -> String? in
            let answer = answers[index].trimmingCharacters(in: .whitespacesAndNewlines)
            guard answer.isEmpty == false else { return nil }
            return "\(prompts[index].count). \(prompts[index].title): \(answer)"
        }
        savedGroundingText = rows.joined(separator: "\n")
        savedGroundingAt = Date().timeIntervalSince1970
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.groundingSaved, [
            "answer_count": rows.count
        ])
    }

    private func loadSavedGroundingForEditing() {
        let lines = savedGroundingText.components(separatedBy: .newlines)
        answers = prompts.map { prompt in
            let prefix = "\(prompt.count). \(prompt.title): "
            guard let line = lines.first(where: { $0.hasPrefix(prefix) }) else { return "" }
            return String(line.dropFirst(prefix.count))
        }
    }

    private func deleteSavedGrounding() {
        savedGroundingText = ""
        savedGroundingAt = 0
        answers = Array(repeating: "", count: prompts.count)
    }
}

// MARK: - Daily Reflection

private struct DailyReflectionScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var text: String
    @State private var selectedDate = Calendar.current.startOfDay(for: Date())
    @State private var displayedMonth = Calendar.current.startOfDay(for: Date())
    @State private var isShowingMonthCalendar = false
    @State private var moodIndex: Int? = nil
    @State private var win = ""
    @State private var learn = ""
    @State private var next = ""
    @FocusState private var focusedReflectionField: ReflectionField?

    private let defaults = UserDefaults.standard
    private let calendar = Calendar.current

    private enum ReflectionField: Hashable {
        case win
        case learn
        case next
    }

    var body: some View {
        ZStack {
            Color(hex: 0xaea8a4)
                .opacity(0.52)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 10) {
                        Spacer()
                        Button {
                            saveCurrentReflection()
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                                .frame(width: 48, height: 48)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 28)

                    Text(L("Daily reflection"))
                        .font(LevelUpFont.heading2())
                        .tracking(-1.1)
                        .foregroundStyle(LevelUpColor.ink)
                        .padding(.top, -8)

                    Text(L("Reflect. Learn. Grow."))
                        .font(LevelUpFont.body())
                        .italic()
                        .foregroundStyle(LevelUpColor.ink.opacity(0.72))
                        .padding(.top, 6)

                    Rectangle()
                        .fill(LevelUpColor.ink.opacity(0.30))
                        .frame(width: 44, height: 1.4)
                        .padding(.top, 30)

                    reflectionWeekOverview
                        .padding(.top, 24)

                    moodPrompt
                        .padding(.top, 10)
                    reflectionPrompt("What went well today?", text: $win, field: .win)
                        .padding(.top, 18)
                    reflectionPrompt("What did I learn about myself?", text: $learn, field: .learn)
                        .padding(.top, 16)
                    reflectionPrompt("What is one small step for tomorrow?", text: $next, field: .next)
                        .padding(.top, 16)

                    Button {
                        saveCurrentReflection()
                        dismiss()
                    } label: {
                        Text(L("Save reflection"))
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(LevelUpColor.glassText)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(.ultraThinMaterial, in: Capsule(style: .continuous))
                            .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
                .padding(.horizontal, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    keyboardDoneButton { dismissKeyboard() }
                }
            }
            .simultaneousGesture(TapGesture().onEnded { dismissKeyboard() })
        }
        .onAppear {
            displayedMonth = calendar.startOfDay(for: selectedDate)
            loadReflection(for: selectedDate)
        }
        .onChange(of: selectedDate) { _, newValue in
            loadReflection(for: newValue)
        }
        .sheet(isPresented: $isShowingMonthCalendar) {
            ZStack {
                LevelUpAppBackground()
                    .ignoresSafeArea()

                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Spacer()
                        Button {
                            isShowingMonthCalendar = false
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                                .frame(width: 48, height: 48)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }

                    Text(L("Reflection calendar"))
                        .font(LevelUpFont.heading3())
                        .foregroundStyle(LevelUpColor.ink)

                    reflectionCalendar
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 30)
            }
            .presentationDetents([.large])
        }
    }
private var reflectionWeekOverview: some View {
    GeometryReader { geometry in
        let spacing: CGFloat = 6
        let horizontalInset: CGFloat = 6
        let dayWidth = max(36, (geometry.size.width - horizontalInset * 2 - spacing * 6) / 7)

        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: spacing) {
                    ForEach(reflectionTimelineDates, id: \.self) { day in
                        reflectionDayButton(for: day)
                            .frame(width: dayWidth)
                            .id(dayKey(day))
                    }
                }
                .padding(.horizontal, horizontalInset)
                .padding(.vertical, 5)
            }
            .onAppear {
                proxy.scrollTo(dayKey(startOfReflectionWeek(for: Date())), anchor: .leading)
            }
        }
    }
    .frame(height: 94)
    .contentShape(Rectangle())
    .animation(.easeOut(duration: 0.18), value: selectedDate)
    .highPriorityGesture(reflectionDaySwipeGesture)
}

private func reflectionDayButton(for day: Date) -> some View {
    let isSelected = calendar.isDate(day, inSameDayAs: selectedDate)
    let isToday = calendar.isDateInToday(day)
    let mood = moodForDay(day)

    return Button {
        saveCurrentReflection()
        selectedDate = calendar.startOfDay(for: day)
    } label: {
        VStack(spacing: 8) {
            Text(weekLabel(for: day))
                .font(LevelUpFont.captionEmphasized())
                .foregroundStyle(isSelected ? LevelUpColor.ink : LevelUpColor.ink.opacity(0.58))
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            ZStack {
                if let mood {
                    MoodFaceBadge(mood: mood, isSelected: isSelected, size: isSelected ? 44 : 38)
                } else {
                    Circle()
                        .fill(.white.opacity(isSelected ? 0.24 : 0.12))
                        .frame(width: 38, height: 38)

                    Circle()
                        .stroke(.white.opacity(isSelected ? 0.74 : 0.32), lineWidth: isSelected ? 1.4 : 1)
                        .frame(width: isSelected ? 44 : 38, height: isSelected ? 44 : 38)

                    Text("\(calendar.component(.day, from: day))")
                        .font(LevelUpFont.body1Emphasized())
                        .foregroundStyle(LevelUpColor.ink.opacity(0.84))
                }
            }

            Circle()
                .fill((isToday || hasReflection(on: day)) ? LevelUpColor.ink.opacity(0.70) : .clear)
                .frame(width: 4, height: 4)
        }
    }
    .buttonStyle(.plain)
}

private var reflectionDaySwipeGesture: some Gesture {
    DragGesture(minimumDistance: 44)
        .onEnded { value in
            let horizontal = value.translation.width
            let vertical = value.translation.height
            guard abs(horizontal) > abs(vertical), abs(horizontal) > 54 else { return }
            shiftReflectionDate(by: horizontal < 0 ? 1 : -1)
        }
}

private var reflectionTimelineDates: [Date] {
    let currentWeekStart = startOfReflectionWeek(for: Date())
    guard let start = calendar.date(byAdding: .day, value: -14, to: currentWeekStart) else { return [] }
    return (0..<42).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
}

private func startOfReflectionWeek(for date: Date) -> Date {
    let day = calendar.startOfDay(for: date)
    let weekday = calendar.component(.weekday, from: day)
    let daysFromMonday = (weekday + 5) % 7
    return calendar.date(byAdding: .day, value: -daysFromMonday, to: day) ?? day
}

private func weekLabel(for date: Date) -> String {
    if calendar.isDateInToday(date) { return L("Today") }
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.dateFormat = "E"
    return formatter.string(from: date)
}

private func shiftReflectionDate(by days: Int) {
    saveCurrentReflection()
    selectedDate = calendar.startOfDay(for: calendar.date(byAdding: .day, value: days, to: selectedDate) ?? selectedDate)
}

private func moodForDay(_ date: Date) -> Int? {
    defaults.object(forKey: reflectionKey("mood", date: date)) as? Int
}

    private func moodColor(for mood: Int) -> Color {
        levelUpMoodColor(for: mood)
}

private var reflectionCalendar: some View {

        LevelUpFrostedGlassCard(cornerRadius: 22, contentPadding: 14, glassOverlayOpacity: 0.10) {
            VStack(spacing: 12) {
                HStack {
                    Button { changeMonth(by: -1) } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Text(displayedMonth.formatted(.dateTime.month(.wide).year()))
                        .font(.system(size: 15, weight: .semibold))

                    Spacer()

                    Button { changeMonth(by: 1) } label: {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .buttonStyle(.plain)
                }
                .foregroundStyle(LevelUpColor.ink)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7), spacing: 8) {
                    ForEach(["M", "T", "W", "T", "F", "S", "S"], id: \.self) { weekday in
                        Text(weekday)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink.opacity(0.48))
                    }

                    ForEach(monthDays, id: \.self) { day in
                        Button {
                            saveCurrentReflection()
                            selectedDate = day
                        } label: {
                            VStack(spacing: 4) {
                                Text("\(calendar.component(.day, from: day))")
                                    .font(.system(size: 13, weight: calendar.isDate(day, inSameDayAs: selectedDate) ? .bold : .semibold))
                                Circle()
                                    .fill(hasReflection(on: day) ? LevelUpColor.ink.opacity(0.68) : .clear)
                                    .frame(width: 4, height: 4)
                            }
                            .foregroundStyle(LevelUpColor.ink.opacity(calendar.isDate(day, equalTo: displayedMonth, toGranularity: .month) ? 1 : 0.26))
                            .frame(height: 40)
                            .frame(maxWidth: .infinity)
                            .background(
                                calendar.isDate(day, inSameDayAs: selectedDate) ? .white.opacity(0.28) : .clear,
                                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var monthDays: [Date] {
        guard let interval = calendar.dateInterval(of: .month, for: displayedMonth) else { return [] }
        let startWeekday = calendar.component(.weekday, from: interval.start)
        let mondayOffset = (startWeekday + 5) % 7
        let gridStart = calendar.date(byAdding: .day, value: -mondayOffset, to: interval.start) ?? interval.start
        return (0..<42).compactMap { calendar.date(byAdding: .day, value: $0, to: gridStart) }
    }

    private func changeMonth(by value: Int) {
        saveCurrentReflection()
        displayedMonth = calendar.date(byAdding: .month, value: value, to: displayedMonth) ?? displayedMonth
    }

    private func reflectionKey(_ suffix: String, date: Date) -> String {
        "level_up_daily_reflection_\(dayKey(date))_\(suffix)"
    }

    private func hasReflection(on date: Date) -> Bool {
        if defaults.object(forKey: reflectionKey("mood", date: date)) is Int {
            return true
        }
        return ["mood", "win", "learn", "next"].contains { suffix in
            let value = defaults.string(forKey: reflectionKey(suffix, date: date)) ?? ""
            return value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
        }
    }

    private func loadReflection(for date: Date) {
        moodIndex = defaults.object(forKey: reflectionKey("mood", date: date)) as? Int
        win = defaults.string(forKey: reflectionKey("win", date: date)) ?? ""
        learn = defaults.string(forKey: reflectionKey("learn", date: date)) ?? ""
        next = defaults.string(forKey: reflectionKey("next", date: date)) ?? ""
    }

    private func saveCurrentReflection() {
        if let moodIndex {
            defaults.set(moodIndex, forKey: reflectionKey("mood", date: selectedDate))
        } else {
            defaults.removeObject(forKey: reflectionKey("mood", date: selectedDate))
        }
        defaults.set(win, forKey: reflectionKey("win", date: selectedDate))
        defaults.set(learn, forKey: reflectionKey("learn", date: selectedDate))
        defaults.set(next, forKey: reflectionKey("next", date: selectedDate))
        text = [win, learn, next]
            .filter { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false }
            .joined(separator: "\n\n")
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.reflectionSaved, [
            "has_mood": moodIndex != nil,
            "answer_count": [win, learn, next].filter { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false }.count
        ])
    }

    private var moodPrompt: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L("How did you feel today?"))
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(LevelUpColor.ink)

            HStack(spacing: 14) {
                ForEach([4, 3, 2, 1, 0], id: \.self) { index in
                    Button {
                        moodIndex = index
                    } label: {
                        MoodFaceBadge(
                            mood: index,
                            isSelected: index == moodIndex,
                            size: 52,
                            usesMoodColorWhenUnselected: false
                        )
                            .scaleEffect(index == moodIndex ? 1.08 : 1)
                            .shadow(color: index == moodIndex ? LevelUpColor.ink.opacity(0.16) : .clear, radius: 10, y: 3)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func reflectionPrompt(_ question: String, text: Binding<String>, field: ReflectionField) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(question)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(LevelUpColor.ink)
            TextEditor(text: text)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(LevelUpColor.ink)
                .focused($focusedReflectionField, equals: field)
                .frame(height: 54)
                .scrollContentBackground(.hidden)
                .padding(10)
                .background(.white.opacity(0.24), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.48), lineWidth: 1))
        }
    }

    private func dismissKeyboard() {
        focusedReflectionField = nil
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

private struct MoodFaceIcon: View {
    let mood: Int
    let isSelected: Bool
    let featureScale: CGFloat

    init(mood: Int, isSelected: Bool, featureScale: CGFloat = 1) {
        self.mood = mood
        self.isSelected = isSelected
        self.featureScale = featureScale
    }

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            let faceColor = LevelUpColor.ink.opacity(isSelected ? 0.88 : 0.58)

            ZStack {
                // Eyes
                HStack(spacing: side * 0.22 * featureScale) {
                    Circle()
                        .fill(faceColor)
                        .frame(
                            width: side * 0.15 * featureScale,
                            height: side * 0.15 * featureScale
                        )

                    Circle()
                        .fill(faceColor)
                        .frame(
                            width: side * 0.15 * featureScale,
                            height: side * 0.15 * featureScale
                        )
                }
                .offset(y: -side * 0.14)

                // Mouth
                MoodMouth(mood: mood)
                    .stroke(
                        faceColor,
                        style: StrokeStyle(
                            lineWidth: max(0.65, side * 0.06 * featureScale),
                            lineCap: .round,
                            lineJoin: .round
                        )
                    )
                    .frame(
                        width: side * 0.76,
                        height: side * 0.46
                    )
                    .offset(y: side * 0.17)
            }
            .frame(
                width: proxy.size.width,
                height: proxy.size.height
            )
        }
        .accessibilityLabel(
            ["Very good", "Good", "Okay", "Low", "Very low"][mood]
        )
    }
}

private struct MoodFaceBadge: View {
    let mood: Int
    let isSelected: Bool
    let size: CGFloat
    let faceScale: CGFloat
    let featureScale: CGFloat
    let usesMoodColorWhenUnselected: Bool

    init(
        mood: Int,
        isSelected: Bool,
        size: CGFloat,
        faceScale: CGFloat = 0.63,
        featureScale: CGFloat = 1,
        usesMoodColorWhenUnselected: Bool = true
    ) {
        self.mood = mood
        self.isSelected = isSelected
        self.size = size
        self.faceScale = faceScale
        self.featureScale = featureScale
        self.usesMoodColorWhenUnselected = usesMoodColorWhenUnselected
    }

    var body: some View {
        MoodFaceIcon(mood: mood, isSelected: isSelected, featureScale: featureScale)
            .frame(width: size * faceScale, height: size * faceScale)
            .frame(width: size, height: size)
            .background(
                (isSelected || usesMoodColorWhenUnselected
                    ? levelUpMoodColor(for: mood).opacity(isSelected ? 0.42 : 0.24)
                    : Color.white.opacity(0.18)),
                in: Circle()
            )
            .overlay(
                Circle()
                    .stroke(.white.opacity(isSelected ? 0.74 : (usesMoodColorWhenUnselected ? 0.32 : 0.42)), lineWidth: isSelected ? 1.4 : 1)
            )
    }
}

private struct MoodMouth: Shape {
    let mood: Int

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let horizontalInset = rect.width * 0.10
        let start = CGPoint(x: rect.minX + horizontalInset, y: rect.midY)
        let end = CGPoint(x: rect.maxX - horizontalInset, y: rect.midY)
        let curveY: CGFloat
        switch mood {
        case 0: curveY = rect.maxY + rect.height * 0.20
        case 1: curveY = rect.maxY - rect.height * 0.05
        case 2: curveY = rect.midY
        case 3: curveY = rect.minY + rect.height * 0.05
        default: curveY = rect.minY - rect.height * 0.20
        }
        path.move(to: start)
        if mood == 2 {
            path.addLine(to: end)
        } else {
            path.addQuadCurve(to: end, control: CGPoint(x: rect.midX, y: curveY))
        }
        return path
    }
}

private struct DailyQuoteMotivateCard: View {
    let quote: String

    var body: some View {
        LevelUpFrostedGlassCard(
            cornerRadius: 24,
            contentPadding: 18,
            glassOverlayColor: .black,
            glassOverlayOpacity: 0.92
        ) {
            ZStack(alignment: .topLeading) {
                Text("“")
                    .font(.system(size: 72, weight: .bold))
                    .foregroundStyle(.white.opacity(0.18))
                    .offset(x: -2, y: -18)

                VStack(alignment: .leading, spacing: 0) {
                    Spacer(minLength: 0)
                    quoteText
                        .font(.system(size: quoteFontSize, weight: .regular))
                        .foregroundStyle(.white)
                        .lineSpacing(quoteLineSpacing)
                        .lineLimit(5)
                        .minimumScaleFactor(0.68)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 156, alignment: .topLeading)
        }
    }

    private var quoteText: Text {
        let words = quote.split(separator: " ").map(String.init)
        guard words.count > 2 else {
            return Text(quote)
        }
        let highlightIndex = min(2, words.count - 1)
        var result = Text("")
        for index in words.indices {
            let token = words[index] + (index == words.indices.last ? "" : " ")
            if index == highlightIndex {
                result = result + Text(token).bold()
            } else {
                result = result + Text(token)
            }
        }
        return result
    }

    private var quoteFontSize: CGFloat {
        switch quote.count {
        case 0...24:
            return 28
        case 25...38:
            return 25
        case 39...56:
            return 22
        case 57...76:
            return 19
        default:
            return 17
        }
    }

    private var quoteLineSpacing: CGFloat {
        switch quote.count {
        case 0...38:
            return 6
        case 39...56:
            return 5
        case 57...76:
            return 4
        default:
            return 2
        }
    }
}

private struct BoxBreathingBannerCard: View {
    var body: some View {
        LevelUpFrostedGlassCard(
            cornerRadius: 22,
            contentPadding: 12,
            glassOverlayColor: Color(hex: 0x373737),
            glassOverlayOpacity: 0.22
        ) {
            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(L("Box breathing"))
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(LevelUpColor.glassText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)

                    ScienceBasedTag(
                        title: L("Box Breathing"),
                        evidence: .boxBreathing
                    )

                    Text(L("Reset. Focus. Breathe."))
                        .font(.system(size: 12, weight: .regular))
                        .italic()
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                        .lineLimit(1)
                        .minimumScaleFactor(0.76)
                }
                Spacer()
                Image(systemName: "arrow.right")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(LevelUpColor.glassText)
            }
            .frame(maxWidth: .infinity, minHeight: 67, alignment: .leading)
        }
    }
}

private struct DailyReflectionBannerCard: View {
    var body: some View {
        // Daily reflection color
        LevelUpFrostedGlassCard(
            cornerRadius: 22,
            contentPadding: 12,
            glassOverlayColor: Color(hex: 0xaea8a4),
            glassOverlayOpacity: 0.52
        ) {
            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(L("Daily reflection"))
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.9))
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                    Text(L("Reflect. Learn. Grow."))
                        .font(.system(size: 12, weight: .regular))
                        .italic()
                        .foregroundStyle(LevelUpColor.ink.opacity(0.62))
                        .lineLimit(1)
                        .minimumScaleFactor(0.76)
                        .textInputAutocapitalization(.sentences)
                }
                Spacer()
                Image(systemName: "arrow.right")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(LevelUpColor.ink.opacity(0.82))
            }
            .frame(maxWidth: .infinity, minHeight: 67, alignment: .leading)
        }
    }
}

private struct ScienceBasedEvidence {
    let explanation: String
    let whyItHelps: String
    let source: String
    let sourceURL: URL?

    static let habitFormation = ScienceBasedEvidence(
        explanation: "The 66 Day Challenge is based on a real-world habit-formation study. Participants repeated a behavior in a consistent context; the time to reach near-asymptotic automaticity averaged 66 days, but varied widely from 18 to 254 days.",
        whyItHelps: "The app uses 66 days as a practical tracking horizon, not a deadline. Repeating a behavior in a stable context and returning after a missed day matters more than being perfect.",
        source: "Lally, van Jaarsveld, Potts & Wardle (2010), How are habits formed: Modelling habit formation in the real world, European Journal of Social Psychology, 40, 998-1009. DOI: 10.1002/ejsp.674",
        sourceURL: URL(string: "https://doi.org/10.1002/ejsp.674")
    )

    static let focusSession = ScienceBasedEvidence(
        explanation: "A focus session combines a clear task goal with a time-bounded work block and a deliberate finish line. Research on sustained attention found that brief, infrequent mental breaks can help maintain focus by reactivating task goals; it does not show that exactly five minutes is optimal for everyone.",
        whyItHelps: "Five minutes is a low-friction starting point. A short, defined commitment makes it easier to begin, protects one block of attention, and gives you a natural moment to decide whether to continue or pause.",
        source: "Ariga & Lleras (2011), Brief and rare mental breaks keep you focused: Deactivation and reactivation of task goals preempt vigilance decrements, Cognition, 118, 439-443. DOI: 10.1016/j.cognition.2010.12.007",
        sourceURL: URL(string: "https://doi.org/10.1016/j.cognition.2010.12.007")
    )

    static let boxBreathing = ScienceBasedEvidence(
        explanation: "Box breathing is a form of paced breathing with equal phases for inhale, hold, exhale, and hold. Research on slow-paced breathing suggests it can reduce perceived stress and influence physiological stress responses, while the exact four-count box protocol is less specifically studied.",
        whyItHelps: "The repeated count gives attention one simple anchor. Slowing and regularizing the breath can make it easier to step out of an escalating stress response and return to the present moment.",
        source: "Box breathing and prolonged exhalation reduces markers of physiological stress reactivity in response to a virtual Trier Social Stress Test (2026), Comprehensive Psychoneuroendocrinology. DOI: 10.1016/j.cpnec.2026.100360",
        sourceURL: URL(string: "https://doi.org/10.1016/j.cpnec.2026.100360")
    )

    static let sensoryGrounding = ScienceBasedEvidence(
        explanation: "The 5-4-3-2-1 Reset uses sensory grounding: deliberately naming sights, sounds, bodily sensations, smells, and taste brings attention back to present sensory information. Evidence for this exact sequence is still emerging, so it is presented as a grounding aid rather than a treatment.",
        whyItHelps: "Moving through the senses gives the mind a concrete sequence to follow when thoughts feel overwhelming. It can interrupt rumination and help you reconnect with what is happening around you right now.",
        source: "Ground yourself: Using five senses technique to cope with test anxiety among nursing students (2026), Teaching and Learning in Nursing. DOI: 10.1016/j.teln.2025.09.022",
        sourceURL: URL(string: "https://doi.org/10.1016/j.teln.2025.09.022")
    )
}

private struct ScienceBasedTag: View {
    let title: String
    let evidence: ScienceBasedEvidence
    @State private var isShowingInfo = false

    var body: some View {
        Text(L("SCIENCE BASED"))
            .font(.system(size: 8, weight: .semibold))
            .tracking(0.25)
            .foregroundStyle(LevelUpColor.glassText.opacity(0.88))
            .lineLimit(1)
            .fixedSize(horizontal: true, vertical: false)
            .padding(.horizontal, 5)
            .padding(.vertical, 2.5)
            .overlay(
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .stroke(LevelUpColor.glassText.opacity(0.64), lineWidth: 1)
            )
            .contentShape(Rectangle())
            .highPriorityGesture(TapGesture().onEnded { isShowingInfo = true })
            .sheet(isPresented: $isShowingInfo) {
                ScienceBasedInfoScreen(title: title, evidence: evidence)
            }
    }
}

private struct ScienceBasedInfoScreen: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    let evidence: ScienceBasedEvidence
    @State private var isShowingSource = false

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Spacer()
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                                .frame(width: 48, height: 48)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }

                    Text(title)
                        .font(LevelUpFont.heading2())
                        .tracking(-1.1)
                        .foregroundStyle(LevelUpColor.ink)

                    Text(evidence.explanation)
                        .font(LevelUpFont.body1())
                        .lineSpacing(6)
                        .foregroundStyle(LevelUpColor.ink.opacity(0.78))

                    Text(L("Why it helps"))
                        .font(LevelUpFont.body1Emphasized())
                        .foregroundStyle(LevelUpColor.ink)
                        .padding(.top, 8)

                    Text(evidence.whyItHelps)
                        .font(LevelUpFont.body1())
                        .lineSpacing(6)
                        .foregroundStyle(LevelUpColor.ink.opacity(0.78))

                    Divider()
                        .overlay(LevelUpColor.ink.opacity(0.18))
                        .padding(.top, 8)

                    Text(L("Source"))
                        .font(LevelUpFont.body1Emphasized())
                        .foregroundStyle(LevelUpColor.ink)

                    Text(evidence.source)
                        .font(LevelUpFont.caption())
                        .lineSpacing(4)
                        .foregroundStyle(LevelUpColor.ink.opacity(0.66))

                    if evidence.sourceURL != nil {
                        Button(L("Read the study")) {
                            isShowingSource = true
                        }
                            .font(LevelUpFont.body2Emphasized())
                            .foregroundStyle(LevelUpColor.ink)
                            .buttonStyle(.plain)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 28)
            .padding(.top, 62)
            .padding(.bottom, 28)
        }
        .fullScreenCover(isPresented: $isShowingSource) {
            if let sourceURL = evidence.sourceURL {
                SafariWebView(url: sourceURL)
                    .ignoresSafeArea()
            }
        }
    }
}

// MARK: - Motivate Activity Screens

private struct BoxBreathingSessionView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(LevelUpHaptics.enabledKey) private var hapticsEnabled = true
    @State private var isPaused = false
    @State private var pausedDate = Date()
    @State private var sessionStart = Date()
    @State private var didFinish = false

    private let sideDuration: TimeInterval = 4
    private let rounds = 4
    private var totalSeconds: Int { Int(sideDuration * 4) * rounds }

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()
            Color.black.opacity(0.10)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                                .frame(width: 48, height: 48)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 62)

                    Text(L("Box breathing"))
                        .font(LevelUpFont.heading2())
                        .tracking(-1.1)
                        .foregroundStyle(LevelUpColor.ink)
                        .padding(.top, 18)

                    Text(L("Reset. Focus. Breathe."))
                        .font(LevelUpFont.body())
                        .italic()
                        .foregroundStyle(LevelUpColor.ink.opacity(0.72))
                        .padding(.top, 6)

                    Rectangle()
                        .fill(LevelUpColor.ink.opacity(0.30))
                        .frame(width: 44, height: 1.4)
                        .padding(.top, 30)

                    Text(L("Breathe in sync.\nFollow the light around\nthe square."))
                        .font(.system(size: 17, weight: .regular))
                        .lineSpacing(6)
                        .foregroundStyle(LevelUpColor.ink.opacity(0.82))
                        .padding(.top, 30)

                    BreathingSessionSquare(
                        sideDuration: sideDuration,
                        totalSeconds: totalSeconds,
                        rounds: rounds,
                        startDate: sessionStart,
                        frozenDate: isPaused ? pausedDate : nil
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.top, 28)

                    HStack(spacing: 12) {
                        Button {
                            if didFinish {
                                sessionStart = Date()
                                didFinish = false
                                isPaused = false
                            } else if isPaused {
                                sessionStart = sessionStart.addingTimeInterval(Date().timeIntervalSince(pausedDate))
                                isPaused = false
                            } else {
                                pausedDate = Date()
                                isPaused = true
                            }
                        } label: {
                            HStack {
                                Spacer()
                                Text(primaryActionTitle)
                                    .font(.system(size: 20, weight: .semibold))
                                Image(systemName: primaryActionIcon)
                                    .font(.system(size: 19, weight: .semibold))
                                Spacer()
                            }
                            .foregroundStyle(.white)
                            .frame(height: 64)
                            .background(.ultraThinMaterial, in: Capsule(style: .continuous))
                            .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)

                        Button {
                            dismiss()
                        } label: {
                            Text(L("End session"))
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 64)
                                .background(.ultraThinMaterial, in: Capsule(style: .continuous))
                                .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 22)
                    .padding(.bottom, 30)

                    if didFinish {
                        Text(L("Session complete. Your nervous system got a reset."))
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink.opacity(0.78))
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.bottom, 26)
                    }
                }
                .padding(.horizontal, 28)
            }
        }
        .onAppear {
            sessionStart = Date()
            didFinish = false
        }
        .task(id: sessionStart) {
            await runBreathingHaptics()
        }
    }

    private func runBreathingHaptics() async {
        while !Task.isCancelled {
            if isPaused {
                try? await Task.sleep(for: .milliseconds(250))
                continue
            }

            let elapsed = Date().timeIntervalSince(sessionStart)
            if elapsed >= TimeInterval(totalSeconds) {
                await MainActor.run {
                    didFinish = true
                    LevelUpAnalytics.log(LevelUpAnalyticsEvent.breathingSessionCompleted, [
                        "rounds": rounds,
                        "total_seconds": totalSeconds
                    ])
                }
                break
            }

            if !didFinish && hapticsEnabled {
                let shiftedElapsed = min(elapsed + 0.5, TimeInterval(totalSeconds))
                let cycleElapsed = shiftedElapsed.truncatingRemainder(dividingBy: sideDuration * 4)
                let phase = Int(cycleElapsed / sideDuration)
                if phase == 0 || phase == 2 {
                    let progress = CGFloat((cycleElapsed - Double(phase) * sideDuration) / sideDuration)
                    let intensity = phase == 0 ? progress : (1 - progress)
                    await MainActor.run {
                        UIImpactFeedbackGenerator(style: .heavy).impactOccurred(intensity: min(1, max(0.35, intensity)))
                    }
                }
            }
            try? await Task.sleep(for: .milliseconds(250))
        }
    }

    private var primaryActionTitle: String {
        if didFinish { return L("Restart") }
        return isPaused ? L("Resume") : L("Pause")
    }

    private var primaryActionIcon: String {
        if didFinish { return "arrow.clockwise" }
        return isPaused ? "play.fill" : "pause.fill"
    }
}

private struct BreathingSessionSquare: View {
    let sideDuration: TimeInterval
    let totalSeconds: Int
    let rounds: Int
    let startDate: Date
    let frozenDate: Date?

    @Environment(\.verticalSizeClass) private var verticalSizeClass
    private var squareSize: CGFloat { verticalSizeClass == .compact ? 168 : 228 }
    private var cornerRadius: CGFloat { verticalSizeClass == .compact ? 30 : 42 }

    var body: some View {
        TimelineView(.animation) { timeline in
            let currentDate = frozenDate ?? timeline.date
            let state = breathingState(at: currentDate)
            let elapsed = min(max(0, currentDate.timeIntervalSince(startDate)), TimeInterval(totalSeconds))
            let remaining = max(0, totalSeconds - Int(elapsed.rounded(.down)))
            let currentRound = min(rounds, Int(elapsed / (sideDuration * 4)) + 1)

            ZStack {
                VStack {
                    Text(L("Inhale\n4 sec"))
                        .multilineTextAlignment(.center)
                        .font(.system(size: 17, weight: .regular))
                        .foregroundStyle(LevelUpColor.ink)
                    Spacer()
                    Text(L("Exhale\n4 sec"))
                        .multilineTextAlignment(.center)
                        .font(.system(size: 17, weight: .regular))
                        .foregroundStyle(LevelUpColor.ink)
                }
                .frame(height: squareSize + 132)

                HStack {
                    Text(L("Hold\n4 sec"))
                        .multilineTextAlignment(.leading)
                        .font(.system(size: 17, weight: .regular))
                        .foregroundStyle(LevelUpColor.ink)
                    Spacer()
                    Text(L("Hold\n4 sec"))
                        .multilineTextAlignment(.leading)
                        .font(.system(size: 17, weight: .regular))
                        .foregroundStyle(LevelUpColor.ink)
                }
                .frame(width: squareSize + 112)

                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(.white.opacity(0.96), lineWidth: 3)
                        .frame(width: squareSize, height: squareSize)

                    Rectangle()
                        .fill(LevelUpColor.ink.opacity(0.16))
                        .frame(width: 52, height: 1.2)
                        .offset(x: -4, y: -squareSize * 0.30)
                    Image(systemName: "arrow.right")
                        .font(.system(size: 18, weight: .light))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.28))
                        .offset(x: 36, y: -squareSize * 0.30)

                    Image(systemName: "arrow.down")
                        .font(.system(size: 26, weight: .light))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.28))
                        .offset(x: squareSize * 0.34, y: 4)

                    Image(systemName: "arrow.left")
                        .font(.system(size: 26, weight: .light))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.28))
                        .offset(x: 0, y: squareSize * 0.36)

                    Image(systemName: "arrow.up")
                        .font(.system(size: 26, weight: .light))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.28))
                        .offset(x: -squareSize * 0.42, y: 0)

                    VStack(spacing: 7) {
                        Text(timeLabel(remaining))
                            .font(.system(size: 37, weight: .light))
                            .foregroundStyle(LevelUpColor.ink)
                        Text(remaining == 0 ? L("Complete") : L("%d of %d rounds", currentRound, rounds))
                            .font(.system(size: 16, weight: .regular))
                            .foregroundStyle(LevelUpColor.ink.opacity(0.44))
                    }

                    BreathingGlowLight()
                        .offset(state.offset)
                }
            }
            .frame(height: squareSize + 148)
        }
    }

    private func breathingState(at date: Date) -> (label: String, offset: CGSize, phase: Int, progress: Double) {
        let cycle = sideDuration * 4
        let rawElapsed = min(max(0, date.timeIntervalSince(startDate)), TimeInterval(totalSeconds))
        let elapsed = rawElapsed >= TimeInterval(totalSeconds)
            ? cycle - 0.001
            : rawElapsed.truncatingRemainder(dividingBy: cycle)
        let phase = min(3, Int(elapsed / sideDuration))
        let progress = (elapsed - Double(phase) * sideDuration) / sideDuration
        let offset = roundedSquareOffset(phase: phase, progress: progress)

        switch phase {
        case 0:
            return (L("Breathe in"), offset, phase, progress)
        case 1:
            return (L("Hold"), offset, phase, progress)
        case 2:
            return (L("Breathe out"), offset, phase, progress)
        default:
            return (L("Hold"), offset, phase, progress)
        }
    }

    private func timeLabel(_ remaining: Int) -> String {
        let minutes = remaining / 60
        let seconds = remaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func roundedSquareOffset(phase: Int, progress: Double) -> CGSize {
        let half = squareSize / 2
        let radius = min(cornerRadius, half)
        let straightLength = max(0, squareSize - radius * 2)
        let arcLength = Double.pi * radius / 2
        let phaseDistance = (straightLength + arcLength) * progress

        switch phase {
        case 0:
            if phaseDistance <= straightLength {
                return CGSize(width: -half + radius + phaseDistance, height: -half)
            }
            let angle = -Double.pi / 2 + ((phaseDistance - straightLength) / arcLength) * (Double.pi / 2)
            return arcOffset(center: CGPoint(x: half - radius, y: -half + radius), radius: radius, angle: angle)
        case 1:
            if phaseDistance <= straightLength {
                return CGSize(width: half, height: -half + radius + phaseDistance)
            }
            let angle = ((phaseDistance - straightLength) / arcLength) * (Double.pi / 2)
            return arcOffset(center: CGPoint(x: half - radius, y: half - radius), radius: radius, angle: angle)
        case 2:
            if phaseDistance <= straightLength {
                return CGSize(width: half - radius - phaseDistance, height: half)
            }
            let angle = Double.pi / 2 + ((phaseDistance - straightLength) / arcLength) * (Double.pi / 2)
            return arcOffset(center: CGPoint(x: -half + radius, y: half - radius), radius: radius, angle: angle)
        default:
            if phaseDistance <= straightLength {
                return CGSize(width: -half, height: half - radius - phaseDistance)
            }
            let angle = Double.pi + ((phaseDistance - straightLength) / arcLength) * (Double.pi / 2)
            return arcOffset(center: CGPoint(x: -half + radius, y: -half + radius), radius: radius, angle: angle)
        }
    }

    private func arcOffset(center: CGPoint, radius: CGFloat, angle: Double) -> CGSize {
        CGSize(
            width: center.x + CGFloat(cos(angle)) * radius,
            height: center.y + CGFloat(sin(angle)) * radius
        )
    }
}

private struct BreathingGlowLight: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            .white.opacity(0.88),
                            .white.opacity(0.34),
                            .clear
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 30
                    )
                )
                .frame(width: 60, height: 60)
                .blur(radius: 3)

            Circle()
                .fill(.white.opacity(0.92))
                .frame(width: 14, height: 14)
                .blur(radius: 2)

            Capsule(style: .continuous)
                .fill(.white.opacity(0.44))
                .frame(width: 34, height: 8)
                .blur(radius: 6)
        }
        .compositingGroup()
        .blendMode(.screen)
        .allowsHitTesting(false)
    }
}

private struct BreathingSquare: View {
    @AppStorage(LevelUpHaptics.enabledKey) private var hapticsEnabled = true

    private let sideDuration: TimeInterval = 4
    private let squareSize: CGFloat = 82
    private let cornerRadius: CGFloat = 18

    var body: some View {
        TimelineView(.animation) { timeline in
            let state = breathingState(at: timeline.date)

            VStack(spacing: 7) {
                Text(state.label)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(LevelUpColor.glassText.opacity(0.88))

                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(LevelUpColor.glassText.opacity(0.70), lineWidth: 2)
                        .frame(width: squareSize, height: squareSize)

                    Circle()
                        .fill(.white)
                        .frame(width: 10, height: 10)
                        .shadow(color: .white.opacity(0.95), radius: 9)
                        .offset(state.offset)

                    Text(L("4s"))
                        .font(.system(size: 20, weight: .light))
                        .foregroundStyle(LevelUpColor.glassText)
                }
                .frame(width: squareSize + 18, height: squareSize + 18)
            }
        }
        .task {
            await runBreathingHaptics()
        }
    }

    private func breathingState(at date: Date) -> (label: String, offset: CGSize, phase: Int, progress: Double) {
        let cycle = sideDuration * 4
        let elapsed = date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: cycle)
        let phase = min(3, Int(elapsed / sideDuration))
        let progress = (elapsed - Double(phase) * sideDuration) / sideDuration
        let half = squareSize / 2

        switch phase {
        case 0:
            return (L("Breathe in"), CGSize(width: -half + squareSize * progress, height: -half), phase, progress)
        case 1:
            return (L("Hold"), CGSize(width: half, height: -half + squareSize * progress), phase, progress)
        case 2:
            return (L("Breathe out"), CGSize(width: half - squareSize * progress, height: half), phase, progress)
        default:
            return (L("Hold"), CGSize(width: -half, height: half - squareSize * progress), phase, progress)
        }
    }

    @MainActor
    private func triggerBreathingHaptic(phase: Int, step: Int) {
        guard hapticsEnabled else { return }
        guard phase == 0 || phase == 2 else { return }

        let normalized = CGFloat(step) / 4
        let intensity = phase == 0 ? normalized : (1 - normalized)
        UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: max(0.18, intensity))
    }

    private func runBreathingHaptics() async {
        var step = 0
        while !Task.isCancelled {
            let phase = Int(Date().timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: sideDuration * 4) / sideDuration)
            triggerBreathingHaptic(phase: phase, step: step % 4)
            step += 1
            try? await Task.sleep(for: .seconds(1))
        }
    }
}

private struct PresentedLucyVideo: Identifiable {
    let id = UUID()
    let url: URL
    let tiktokURL: URL
}

private struct LucyFullScreenVideoPlayer: View {
    let url: URL
    let tiktokURL: URL
    @Environment(\.dismiss) private var dismiss
    @State private var player: AVPlayer
    @State private var didOpenTikTok = false

    init(url: URL, tiktokURL: URL) {
        self.url = url
        self.tiktokURL = tiktokURL
        _player = State(initialValue: AVPlayer(url: url))
    }

    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()

            VideoPlayer(player: player)
                .ignoresSafeArea()

            VStack {
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(LevelUpColor.glassText)
                            .frame(width: 46, height: 46)
                            .background(.ultraThinMaterial, in: Circle())
                            .overlay(Circle().stroke(.white.opacity(0.50), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 62)
                    .padding(.trailing, 22)
                    .accessibilityLabel(L("Close video"))
                }

                Spacer()

                SwipeUpTikTokPrompt()
                    .padding(.bottom, 42)
            }
        }
        .contentShape(Rectangle())
        .highPriorityGesture(
            DragGesture(minimumDistance: 24)
                .onEnded { value in
                    let isSwipeUp = value.translation.height < -80 || value.predictedEndTranslation.height < -140
                    guard isSwipeUp, !didOpenTikTok else { return }
                    didOpenTikTok = true
                    UIApplication.shared.open(tiktokURL)
                }
        )
        .onAppear {
            LevelUpAudioSession.configureForPlayback()
            player.isMuted = false
            player.volume = 1
            player.play()
        }
        .onDisappear {
            player.pause()
        }
    }
}

private struct SwipeUpTikTokPrompt: View {
    @State private var animate = false

    var body: some View {
        VStack(spacing: 8) {
            VStack(spacing: -5) {
                Image(systemName: "chevron.up")
                Image(systemName: "chevron.up")
            }
            .font(.system(size: 20, weight: .bold))
            .foregroundStyle(.white)
            .opacity(animate ? 1 : 0.42)
            .offset(y: animate ? -8 : 4)

            Text(L("Swipe up for more from Lucy"))
                .font(LevelUpFont.body2Emphasized())
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(.black, in: Capsule(style: .continuous))
        .overlay(
            Capsule(style: .continuous)
                .stroke(.white.opacity(0.35), lineWidth: 1)
        )
        .onAppear {
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
    }
}

private struct MotivateHeader: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            LevelUpTopBar()

            VStack(alignment: .leading, spacing: 8) {
                Text(L("Stay motivated"))
                    .font(LevelUpFont.titleLarge())
                    .tracking(-1.04)
                    .foregroundStyle(LevelUpColor.ink)
                Text(L("Your daily fuel to stay motivated."))
                    .font(LevelUpFont.body2())
                    .tracking(-0.56)
                    .foregroundStyle(LevelUpColor.ink.opacity(0.72))
            }
        }
        .padding(.top, 8)
    }
}

private enum MotivateTopic: String, CaseIterable, Identifiable {
    case all
    case mindset
    case discipline
    case growth
    case motivation

    var id: String { rawValue }

    static let displayOrder: [MotivateTopic] = [.all, .discipline, .growth, .mindset, .motivation]

    var title: String {
        switch self {
        case .all: return L("All")
        case .mindset: return L("Mindset")
        case .discipline: return L("Discipline")
        case .growth: return L("Growth")
        case .motivation: return L("Motivation")
        }
    }

    func matches(_ video: LucyVideo) -> Bool {
        switch self {
        case .all:
            return true
        case .mindset:
            return video.id == "video_02"
        case .discipline:
            return false
        case .growth:
            return video.id == "video_03"
        case .motivation:
            return video.id == "video_01"
        }
    }
}

private struct LucyVideoCoverCard: View {
    let video: LucyVideo
    let width: CGFloat
    let height: CGFloat
    let openVideo: () async -> Void

    var body: some View {
        Button {
            Task {
                await openVideo()
            }
        } label: {
            ZStack(alignment: .bottomLeading) {
                VideoThumbnail(video: video)
                    .frame(width: width, height: height)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

                LinearGradient(
                    colors: [.clear, .black.opacity(0.1), .black.opacity(0.82)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

                VStack(alignment: .leading, spacing: 16) {
                    ZStack {
                        Circle()
                            .stroke(.white.opacity(0.86), lineWidth: 2)
                            .frame(width: 64, height: 64)
                        Circle()
                            .fill(.white.opacity(0.12))
                            .frame(width: 64, height: 64)
                        Image(systemName: "play.fill")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(LevelUpColor.glassText)
                            .offset(x: 2)
                    }

                    Text(video.title)
                        .font(LevelUpFont.heading4Emphasized())
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)
                        .frame(maxWidth: 300, alignment: .leading)
                        .shadow(color: .black.opacity(0.55), radius: 8, y: 2)

                    Text(topicLabel)
                        .font(LevelUpFont.caption())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(.black.opacity(0.28), in: Capsule(style: .continuous))
                        .overlay(
                            Capsule(style: .continuous)
                                .stroke(.white.opacity(0.40), lineWidth: 1)
                        )
                        .shadow(color: .black.opacity(0.38), radius: 5, y: 1)
                }
                .padding(20)
                .padding(.bottom, 2)
            }
            .frame(width: width, height: height)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(.white.opacity(0.55), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var topicLabel: String {
        switch video.id {
        case "video_01": return L("Mindset")
        case "video_03": return L("Discipline")
        default: return L("Motivation")
        }
    }
}

private struct VideoThumbnail: View {
    @EnvironmentObject private var state: LevelUpAppState
    let video: LucyVideo
    @State private var thumbnailURL: URL?
    @State private var generatedThumbnailImage: UIImage?

    var body: some View {
        Group {
            if let thumbnailURL {
                AsyncImage(url: thumbnailURL) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    default:
                        fallback
                    }
                }
            } else if let generatedThumbnailImage {
                Image(uiImage: generatedThumbnailImage)
                    .resizable()
                    .scaledToFill()
            } else {
                fallback
            }
        }
        .task(id: video.id) {
            thumbnailURL = nil
            generatedThumbnailImage = nil

            thumbnailURL = await state.thumbnailURL(for: video)
            if thumbnailURL == nil, let videoURL = await state.videoURL(for: video) {
                generatedThumbnailImage = await Self.randomThumbnailImage(from: videoURL)
            }
        }
    }

    private var fallback: some View {
        ZStack {
            BundledImage(name: localFallbackImageName, contentMode: .fill)
            LinearGradient(
                colors: [.clear, .black.opacity(0.16)],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    private var localFallbackImageName: String {
        switch video.id {
        case "video_01": return "video_02"
        case "video_02": return "video_01"
        case "video_03": return "video_03"
        default: return "video_01"
        }
    }

    private static func randomThumbnailImage(from url: URL) async -> UIImage? {
        await Task.detached(priority: .utility) {
            let asset = AVURLAsset(url: url)
            let duration = (try? await asset.load(.duration)) ?? .zero
            let durationSeconds = CMTimeGetSeconds(duration)
            let targetSecond = durationSeconds.isFinite && durationSeconds > 2
                ? Double.random(in: 1...(durationSeconds - 1))
                : 0

            let generator = AVAssetImageGenerator(asset: asset)
            generator.appliesPreferredTrackTransform = true

            let requestedTime = CMTime(seconds: targetSecond, preferredTimescale: 600)
            let image = await withCheckedContinuation { continuation in
                generator.generateCGImageAsynchronously(for: requestedTime) { image, _, _ in
                    continuation.resume(returning: image)
                }
            }

            return image.map { UIImage(cgImage: $0) }
        }.value
    }
}

private struct BundledImage: View {
    enum ContentMode {
        case fit
        case fill
    }

    let name: String
    let contentMode: ContentMode

    var body: some View {
        Group {
            if let image = bundledUIImage(named: name) {
                Image(uiImage: image)
                    .resizable()
                    .modifier(BundledImageMode(contentMode: contentMode))
            } else {
                Color.clear
            }
        }
    }
}

private struct BundledImageMode: ViewModifier {
    let contentMode: BundledImage.ContentMode

    func body(content: Content) -> some View {
        switch contentMode {
        case .fit:
            content.scaledToFit()
        case .fill:
            content.scaledToFill()
        }
    }
}

private func bundledUIImage(named name: String) -> UIImage? {
    for subdirectory in ["NativeAssets/onboarding", "NativeAssets/images", "NativeAssets/images/video_tumbnails"] {
        for fileExtension in ["png", "jpg", "jpeg"] {
            if let url = Bundle.main.url(
                forResource: name,
                withExtension: fileExtension,
                subdirectory: subdirectory
            ),
               let image = UIImage(contentsOfFile: url.path) {
                return image
            }
        }
    }
    return UIImage(named: name)
}

private func bundledVideoURL(named name: String) -> URL? {
    for fileExtension in ["mp4", "mov", "m4v"] {
        if let url = Bundle.main.url(
            forResource: name,
            withExtension: fileExtension,
            subdirectory: "NativeAssets/videos"
        ) {
            return url
        }
    }
    return Bundle.main.url(forResource: name, withExtension: "mp4")
}

struct LevelUpHeader: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            LevelUpTopBar()

            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(LevelUpFont.hero())
                    .foregroundStyle(LevelUpColor.ink)
                Text(subtitle)
                    .font(LevelUpFont.body2())
                    .tracking(-0.56)
                    .foregroundStyle(LevelUpColor.muted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
        .padding(.bottom, 2)
    }
}

struct LevelUpTopBar: View {
    @EnvironmentObject private var state: LevelUpAppState
    @State private var isShowingSettings = false

    var body: some View {
        HStack {
            BundledImage(name: "levelup_logo", contentMode: .fit)
                .frame(width: 130, height: 42)

            Spacer()

            LucyFloatingButton(size: 48) {
                NotificationCenter.default.post(name: .levelUpLucyMessageRequested, object: nil)
            }

            Button {
                isShowingSettings = true
            } label: {
                ProfileAvatar(size: 48)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(L("Profile"))
        }
        .frame(height: 48)
        .fullScreenCover(isPresented: $isShowingSettings) {
            AccountSettingsSheet()
                .environmentObject(state)
        }
    }
}

private struct ProfileAvatar: View {
    let size: CGFloat
    var session: AuthSession? = nil

    var body: some View {
        ZStack {
            Circle()
                .fill(.white.opacity(0.55))

            if let url = photoURL {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFill()
                    } else {
                        fallbackIcon
                    }
                }
            } else {
                fallbackIcon
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay(Circle().stroke(.white.opacity(0.78), lineWidth: 1))
    }

    private var photoURL: URL? {
        guard let session, session.photoUrl.isEmpty == false else { return nil }
        return URL(string: session.photoUrl)
    }

    private var fallbackIcon: some View {
        Image(systemName: "person")
            .font(.system(size: size * 0.44, weight: .regular))
            .foregroundStyle(LevelUpColor.ink)
    }
}

private enum SettingsRoute: String, Identifiable {
    case account
    case notifications
    case language
    case about

    var id: String { rawValue }
}

private struct AccountSettingsSheet: View {
    @EnvironmentObject private var state: LevelUpAppState
    @Environment(\.dismiss) private var dismiss
    @AppStorage(LevelUpColor.darkTextModeKey) private var darkTextMode = true
    @State private var activeRoute: SettingsRoute?

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 14) {
                        ProfileAvatar(size: 64, session: state.authSession)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(accountTitle)
                                .font(LevelUpFont.heading5Emphasized())
                                .foregroundStyle(LevelUpColor.ink)
                            Text(accountSubtitle)
                                .font(LevelUpFont.body2())
                                .foregroundStyle(LevelUpColor.muted)
                        }

                        Spacer()

                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink)
                                .frame(width: 40, height: 40)
                                .background(.ultraThinMaterial, in: Circle())
                        }
                        .buttonStyle(.plain)
                    }

                    VStack(spacing: 12) {
                        Button {
                            activeRoute = .account
                        } label: {
                            settingsButtonLabel(L("Account"), systemImage: "person.crop.circle")
                        }
                        .buttonStyle(.plain)

                        Button {
                            activeRoute = .notifications
                        } label: {
                            settingsButtonLabel(L("Notifications"), systemImage: "bell.badge")
                        }
                        .buttonStyle(.plain)

                        Button {
                            activeRoute = .language
                        } label: {
                            settingsButtonLabel(L("Language"), systemImage: "globe")
                        }
                        .buttonStyle(.plain)

                        Button {
                            activeRoute = .about
                        } label: {
                            settingsButtonLabel(L("About"), systemImage: "info.circle")
                        }
                        .buttonStyle(.plain)
                    }

                    // Dark font setting stays available in code via darkTextMode, but is hidden from Settings UI for now.
                }
                .padding(22)
                .padding(.top, 54)
            }
        }
        .fullScreenCover(item: $activeRoute) { route in
            switch route {
            case .account:
                AccountManagementSheet()
                    .environmentObject(state)
            case .notifications:
                NotificationSettingsSheet()
                    .environmentObject(state)
            case .language:
                LanguageSettingsSheet()
            case .about:
                AboutSettingsSheet()
            }
        }
    }

    private var accountTitle: String {
        let sessionName = state.authSession?.displayName.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if sessionName.isEmpty == false { return levelUpFirstName(sessionName, fallback: sessionName) }
        let userName = state.user.name.trimmingCharacters(in: .whitespacesAndNewlines)
        return userName.isEmpty ? "level up." : levelUpFirstName(userName, fallback: userName)
    }

    private var accountSubtitle: String {
        if state.authSession?.provider == .apple { return L("Apple sync is ready") }
        if state.authSession?.provider == .google { return L("Google sync is ready") }
        return L("Sign in to sync your progress")
    }

    private func settingsButtonLabel(_ text: String, systemImage: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 17, weight: .semibold))
            Text(text)
                .font(LevelUpFont.body1Emphasized())
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .opacity(0.42)
        }
        .foregroundStyle(LevelUpColor.ink)
        .padding(.horizontal, 18)
        .padding(.vertical, 15)
        .background(.ultraThinMaterial, in: Capsule(style: .continuous))
    }

    private func settingsToggle(_ title: String, isOn: Binding<Bool>) -> some View {
        Toggle(title, isOn: isOn)
            .font(LevelUpFont.body1Emphasized())
            .foregroundStyle(LevelUpColor.ink)
            .tint(LevelUpColor.ink)
    }
}

private struct LanguageSettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(LevelUpLanguage.storageKey) private var selectedLanguageRaw = LevelUpLanguage.defaultLanguage.rawValue

    private var selectedLanguage: LevelUpLanguage {
        LevelUpLanguage.storedLanguage ?? LevelUpLanguage.defaultLanguage
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(L("Language"))
                                .font(LevelUpFont.heading4())
                                .foregroundStyle(LevelUpColor.ink)
                            Text(L("Choose the language you want to use in level up."))
                                .font(LevelUpFont.body2())
                                .foregroundStyle(LevelUpColor.muted)
                        }

                        Spacer()

                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink)
                                .frame(width: 40, height: 40)
                                .background(.ultraThinMaterial, in: Circle())
                        }
                        .buttonStyle(.plain)
                    }

                    GlassPanel {
                        VStack(spacing: 8) {
                            ForEach(LevelUpLanguage.allCases) { language in
                                Button {
                                    selectedLanguageRaw = language.rawValue
                                    LevelUpHaptics.tapIfEnabled()
                                } label: {
                                    HStack(spacing: 12) {
                                        Text(language.nativeName)
                                            .font(LevelUpFont.body1Emphasized())
                                            .foregroundStyle(LevelUpColor.ink)
                                        Spacer()
                                        if language == selectedLanguage {
                                            Image(systemName: "checkmark.circle.fill")
                                                .font(.system(size: 19, weight: .semibold))
                                                .foregroundStyle(LevelUpColor.ink)
                                        }
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 12)
                                    .background(
                                        language == selectedLanguage ? Color.white.opacity(0.26) : Color.clear,
                                        in: Capsule(style: .continuous)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    GlassPanel {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(L("Language changed"))
                                .font(LevelUpFont.body1Emphasized())
                                .foregroundStyle(LevelUpColor.ink)
                            Text(L("level up. will use this language across supported screens."))
                                .font(LevelUpFont.body2())
                                .foregroundStyle(LevelUpColor.muted)
                        }
                    }
                }
                .padding(22)
                .padding(.top, 72)
            }
        }
    }
}

private struct AccountManagementSheet: View {
    @EnvironmentObject private var state: LevelUpAppState
    @Environment(\.dismiss) private var dismiss
    @State private var authError = ""
    @State private var isSigningIn = false
    @State private var isSigningInWithApple = false
    @State private var isEditingName = false
    @State private var editedName = ""
    @State private var isShowingResetConfirmation = false
    @State private var isShowingDeleteConfirmation = false
    @State private var isDeletingAccount = false

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 14) {
                        ProfileAvatar(size: 58, session: state.authSession)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(L("Account"))
                                .font(LevelUpFont.heading4())
                                .foregroundStyle(LevelUpColor.ink)
                            Text(accountSubtitle)
                                .font(LevelUpFont.body2())
                                .foregroundStyle(LevelUpColor.muted)
                        }

                        Spacer()

                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink)
                                .frame(width: 40, height: 40)
                                .background(.ultraThinMaterial, in: Circle())
                        }
                        .buttonStyle(.plain)
                    }

                    GlassPanel {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(L("SIGN IN METHOD"))
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.6)
                                .foregroundStyle(LevelUpColor.muted)

                            Label(accountProviderText, systemImage: accountProviderIcon)
                                .font(LevelUpFont.body1Emphasized())
                                .foregroundStyle(LevelUpColor.ink)

                            if let email = state.authSession?.email, email.isEmpty == false {
                                Text(email)
                                    .font(LevelUpFont.body2())
                                    .foregroundStyle(LevelUpColor.muted)
                            }
                        }
                    }

                    Button {
                        editedName = state.user.name
                        isEditingName = true
                    } label: {
                            settingsButtonLabel(L("Edit name"), systemImage: "person.crop.circle")
                    }
                    .buttonStyle(.plain)

                    if state.authSession?.provider != .google {
                        Button {
                            signInWithGoogle()
                        } label: {
                            settingsButtonLabel(isSigningIn ? L("Signing in...") : L("Sign in with Google"), systemImage: "g.circle")
                        }
                        .buttonStyle(.plain)
                        .disabled(isSigningIn)
                    }

                    if state.authSession?.provider != .apple {
                        Button {
                            signInWithApple()
                        } label: {
                            settingsButtonLabel(isSigningInWithApple ? L("Signing in...") : L("Sign in with Apple"), systemImage: "apple.logo")
                        }
                        .buttonStyle(.plain)
                        .disabled(isSigningInWithApple)
                    }

                    if state.authSession?.isSignedIn == true {
                        Button(role: .destructive) {
                            state.signOut()
                            dismiss()
                        } label: {
                            settingsButtonLabel(L("Sign out"), systemImage: "rectangle.portrait.and.arrow.right")
                        }
                        .buttonStyle(.plain)
                    }

                    Divider()
                        .overlay(LevelUpColor.ink.opacity(0.18))

                    Button(role: .destructive) {
                        isShowingResetConfirmation = true
                    } label: {
                        settingsButtonLabel(L("Reset account"), systemImage: "arrow.counterclockwise.circle")
                    }
                    .buttonStyle(.plain)

                    Button(role: .destructive) {
                        isShowingDeleteConfirmation = true
                    } label: {
                        settingsButtonLabel(isDeletingAccount ? L("Deleting account...") : L("Delete account"), systemImage: "trash")
                    }
                    .buttonStyle(.plain)
                    .disabled(isDeletingAccount)

                    if authError.isEmpty == false {
                        Text(authError)
                            .font(LevelUpFont.captionEmphasized())
                            .foregroundStyle(LevelUpColor.destructive)
                    }
                }
                .padding(22)
                .padding(.top, 72)
            }
        }
        .alert(L("Edit name"), isPresented: $isEditingName) {
            TextField(L("Your name"), text: $editedName)
                .textInputAutocapitalization(.words)
            Button(L("Cancel"), role: .cancel) {}
            Button(L("Save")) {
                let cleanName = editedName.trimmingCharacters(in: .whitespacesAndNewlines)
                guard cleanName.isEmpty == false else { return }
                var updated = state.user
                updated.name = cleanName
                state.saveUser(updated)
            }
        }
        .alert(L("Reset account?"), isPresented: $isShowingResetConfirmation) {
            Button(L("Cancel"), role: .cancel) {}
            Button(L("Reset"), role: .destructive) {
                Task {
                    await state.resetLocalAccount()
                    dismiss()
                }
            }
        } message: {
            Text(L("This clears your app data locally and in the cloud, but keeps you signed in."))
        }
        .alert(L("Delete account?"), isPresented: $isShowingDeleteConfirmation) {
            Button(L("Cancel"), role: .cancel) {}
            Button(L("Delete"), role: .destructive) {
                deleteAccount()
            }
        } message: {
            Text(L("This permanently deletes your signed-in account when possible and clears all level up. data on this device."))
        }
    }

    private var accountSubtitle: String {
        if state.authSession?.provider == .apple { return L("Apple sync is ready") }
        if state.authSession?.provider == .google { return L("Google sync is ready") }
        return L("Choose Google or Apple to continue")
    }

    private var accountProviderText: String {
        switch state.authSession?.provider {
        case .apple:
            return L("Signed in with Apple")
        case .google:
            return L("Signed in with Google")
        case .guest:
            return L("Not signed in")
        default:
            return L("Not signed in")
        }
    }

    private var accountProviderIcon: String {
        switch state.authSession?.provider {
        case .apple:
            return "apple.logo"
        case .google:
            return "checkmark.circle.fill"
        case .guest:
            return "person.crop.circle"
        default:
            return "person.crop.circle"
        }
    }

    private func settingsButtonLabel(_ text: String, systemImage: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
            Text(text)
                .font(LevelUpFont.body1Emphasized())
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .opacity(0.42)
        }
        .foregroundStyle(LevelUpColor.ink)
        .padding(.horizontal, 18)
        .padding(.vertical, 15)
        .background(.ultraThinMaterial, in: Capsule(style: .continuous))
    }

    private func signInWithGoogle() {
        authError = ""
        isSigningIn = true
        Swift.Task {
            do {
                try await state.signInWithGoogle()
                dismiss()
            } catch {
                authError = "Google sign in failed. Please try again."
            }
            isSigningIn = false
        }
    }

    private func signInWithApple() {
        authError = ""
        isSigningInWithApple = true
        Swift.Task {
            do {
                try await state.signInWithApple()
                dismiss()
            } catch {
                authError = "Apple sign in failed. Please try again."
            }
            isSigningInWithApple = false
        }
    }

    private func deleteAccount() {
        authError = ""
        isDeletingAccount = true
        Swift.Task {
            do {
                try await state.deleteAccount()
                dismiss()
            } catch {
                authError = L("Account deletion failed. Please sign in again, then try deleting the account.")
            }
            isDeletingAccount = false
        }
    }
}


private struct NotificationSettingsSheet: View {
    @EnvironmentObject private var state: LevelUpAppState
    @Environment(\.dismiss) private var dismiss
    @AppStorage(LevelUpHaptics.enabledKey) private var hapticsEnabled = true

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    sheetHeader(title: L("Notifications"), subtitle: L("Choose how Lucy can nudge you."))

                    GlassPanel {
                        VStack(spacing: 14) {
                            settingsToggle(
                                L("Messages from Lucy"),
                                isOn: Binding(
                                    get: { state.reminderSettings.lucyMessagesEnabled },
                                    set: { updateReminderSettings(lucyMessagesEnabled: $0) }
                                )
                            )
                            settingsToggle(
                                L("Morning Lucy message"),
                                isOn: Binding(
                                    get: { state.reminderSettings.morningEnabled },
                                    set: { updateReminderSettings(morningEnabled: $0) }
                                )
                            )
                            settingsToggle(
                                L("Daily reflection reminder"),
                                isOn: Binding(
                                    get: { state.reminderSettings.eveningEnabled },
                                    set: { updateReminderSettings(eveningEnabled: $0) }
                                )
                            )
                            settingsToggle(L("Vibrations"), isOn: $hapticsEnabled)
                        }
                    }
                }
                .padding(22)
                .padding(.top, 72)
            }
        }
    }

    private func sheetHeader(title: String, subtitle: String) -> some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(LevelUpFont.heading4())
                    .foregroundStyle(LevelUpColor.ink)
                Text(subtitle)
                    .font(LevelUpFont.body2())
                    .foregroundStyle(LevelUpColor.muted)
            }
            Spacer()
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(LevelUpColor.ink)
                    .frame(width: 40, height: 40)
                    .background(.ultraThinMaterial, in: Circle())
            }
            .buttonStyle(.plain)
        }
    }

    private func settingsToggle(_ title: String, isOn: Binding<Bool>) -> some View {
        Toggle(title, isOn: isOn)
            .font(LevelUpFont.body1Emphasized())
            .foregroundStyle(LevelUpColor.ink)
            .tint(LevelUpColor.ink)
    }

    private func updateReminderSettings(
        lucyMessagesEnabled: Bool? = nil,
        morningEnabled: Bool? = nil,
        eveningEnabled: Bool? = nil
    ) {
        var settings = state.reminderSettings
        if let lucyMessagesEnabled { settings.lucyMessagesEnabled = lucyMessagesEnabled }
        if let morningEnabled { settings.morningEnabled = morningEnabled }
        if let eveningEnabled { settings.eveningEnabled = eveningEnabled }
        Task { await state.saveReminderSettings(settings) }
    }
}

private struct AboutSettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var isShowingPrivacyPolicy = false

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(L("About"))
                                .font(LevelUpFont.heading4())
                                .foregroundStyle(LevelUpColor.ink)
                            Text(L("level up. turns visions into goals, daily tasks and calm momentum."))
                                .font(LevelUpFont.body2())
                                .foregroundStyle(LevelUpColor.muted)
                        }
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink)
                                .frame(width: 40, height: 40)
                                .background(.ultraThinMaterial, in: Circle())
                        }
                        .buttonStyle(.plain)
                    }

                    GlassPanel {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("LEVELUP")
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.6)
                                .foregroundStyle(LevelUpColor.muted)
                            Text(L("Lucy helps you keep your future self visible through small daily actions, routines, reflections and progress tracking."))
                                .font(LevelUpFont.body2())
                                .foregroundStyle(LevelUpColor.ink)
                            Button {
                                isShowingPrivacyPolicy = true
                            } label: {
                                HStack(spacing: 8) {
                                    Text(L("Privacy Policy"))
                                    Image(systemName: "arrow.up.right")
                                }
                                .font(LevelUpFont.body1Emphasized())
                                .foregroundStyle(LevelUpColor.ink)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(22)
                .padding(.top, 72)
            }
        }
        .fullScreenCover(isPresented: $isShowingPrivacyPolicy) {
            SafariWebView(url: URL(string: "https://levelupbylucy.com/privacy")!)
                .ignoresSafeArea()
        }
    }
}

private struct SafariWebView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let controller = SFSafariViewController(url: url)
        controller.dismissButtonStyle = .close
        return controller
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}

struct GlassPanel<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(.white.opacity(0.14), lineWidth: 0.6)
            )
            .shadow(color: .black.opacity(0.08), radius: 24, y: 12)
    }
}

struct FutureIdentitySnapshotPanel<Content: View>: View {
    @ViewBuilder var content: Content

    // Future identity snapshot color
    private let cardColor = Color(hex: 0xFFFFFF)

    var body: some View {
        content
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .background(cardColor.opacity(0.72), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(.white.opacity(0.18), lineWidth: 0.6)
            )
            .shadow(color: .black.opacity(0.08), radius: 24, y: 12)
    }
}

private struct FireworksCelebrationView: View {
    private let bursts: [(x: CGFloat, y: CGFloat, delay: Double)] = [
        (0.18, 0.22, 0.00),
        (0.78, 0.24, 0.10),
        (0.50, 0.16, 0.18),
        (0.30, 0.40, 0.24),
        (0.70, 0.42, 0.30)
    ]

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                ForEach(Array(bursts.enumerated()), id: \.offset) { _, burst in
                    FireworkBurst()
                        .frame(width: 150, height: 150)
                        .position(x: proxy.size.width * burst.x, y: proxy.size.height * burst.y)
                        .animation(.easeOut(duration: 0.75).delay(burst.delay), value: burst.delay)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

private struct FireworkBurst: View {
    @State private var expanded = false
    private let colors: [Color] = [.white, LevelUpColor.gold, .white.opacity(0.78)]

    var body: some View {
        ZStack {
            ForEach(0..<14, id: \.self) { index in
                Capsule(style: .continuous)
                    .fill(colors[index % colors.count])
                    .frame(width: 5, height: 18)
                    .offset(y: expanded ? -58 : -6)
                    .rotationEffect(.degrees(Double(index) * (360.0 / 14.0)))
                    .opacity(expanded ? 0 : 1)
            }
            Circle()
                .stroke(.white.opacity(expanded ? 0 : 0.85), lineWidth: 2)
                .frame(width: expanded ? 118 : 16, height: expanded ? 118 : 16)
        }
        .scaleEffect(expanded ? 1 : 0.35)
        .onAppear {
            withAnimation(.easeOut(duration: 0.75)) {
                expanded = true
            }
        }
    }
}

private struct LevelUpAppBackground: View {
    @EnvironmentObject private var state: LevelUpAppState
    var date: Date? = nil

    var body: some View {
        ZStack {
            Color(hex: 0x807974)

            BundledImage(name: resolvedBackgroundName, contentMode: .fill)

            LinearGradient(
                colors: [
                    .white.opacity(0.05),
                    LevelUpColor.background.opacity(0.10),
                    LevelUpColor.cream.opacity(0.14)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    private var resolvedBackgroundName: String {
        return "app_background"
    }
}

struct LevelUpFrostedGlassCard<Content: View>: View {
    var cornerRadius: CGFloat = 28
    var contentPadding: CGFloat = 20
    var glassOverlayColor: Color = .white
    var glassOverlayOpacity: CGFloat = 0.04
    var backgroundTint: Color = .black
    var backgroundTintOpacity: CGFloat = 0
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(contentPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        .fill(.ultraThinMaterial)
        .overlay(backgroundTint.opacity(backgroundTintOpacity))
        .overlay(glassOverlayColor.opacity(glassOverlayOpacity))
}
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(.white.opacity(0.12), lineWidth: 0.6)
            )
            .shadow(color: .black.opacity(0.12), radius: 28, x: 0, y: 16)
    }
}

private extension UserProfile {
    func withOnboardingCompleted(_ completed: Bool) -> UserProfile {
        var copy = self
        copy.onboardingCompleted = completed
        return copy
    }
}
