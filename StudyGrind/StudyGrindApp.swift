import SwiftUI
import Charts
import UniformTypeIdentifiers

private let ink = Color(red: 0.045, green: 0.055, blue: 0.065)
private let panel = Color(red: 0.095, green: 0.11, blue: 0.125)
private let lime = Color(red: 0.79, green: 0.96, blue: 0.43)
private let muted = Color(red: 0.58, green: 0.63, blue: 0.66)
extension Subject { var tint: Color { switch self { case .math: return lime; case .polish: return Color(red: 0.98, green: 0.65, blue: 0.48); case .english: return Color(red: 0.51, green: 0.73, blue: 1) } } }
@main struct StudyGrindApp: App {
    @StateObject private var store = StudyStore()
    var body: some Scene { WindowGroup { RootView().environmentObject(store).preferredColorScheme(.dark).environment(\.locale, Locale(identifier: "pl_PL")) } }
}
struct RootView: View {
    @EnvironmentObject var store: StudyStore
    @State private var tab = 0
    var body: some View {
        TabView(selection: $tab) {
            HomeView().tabItem { Label("Dzisiaj", systemImage: "house") }.tag(0)
            CalendarScreen().tabItem { Label("Kalendarz", systemImage: "calendar") }.tag(1)
            StatsScreen().tabItem { Label("Statystyki", systemImage: "chart.bar.xaxis") }.tag(2)
            SettingsScreen().tabItem { Label("Ustawienia", systemImage: "gearshape") }.tag(3)
        }.tint(lime).alert("StudyGrind", isPresented: Binding(get: { store.error != nil }, set: { if !$0 { store.error = nil } })) { Button("OK", role: .cancel) { store.error = nil } } message: { Text(store.error ?? "") }
    }
}
struct Card<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View { VStack(alignment: .leading, spacing: 14) { content }.padding(18).frame(maxWidth: .infinity, alignment: .leading).background(panel, in: RoundedRectangle(cornerRadius: 24)).overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(.white.opacity(0.055))) }
}
struct Page<Content: View>: View {
    let title: String; let subtitle: String
    @ViewBuilder var content: Content
    var body: some View { ScrollView { VStack(alignment: .leading, spacing: 18) { VStack(alignment: .leading, spacing: 5) { Text(subtitle.uppercased()).font(.caption.weight(.semibold)).tracking(2).foregroundStyle(muted); Text(title).font(.system(size: 36, weight: .bold, design: .rounded)).foregroundStyle(.white) }; content }.padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 28).frame(maxWidth: 650) }.frame(maxWidth: .infinity).background(ink) }
}
struct PrimaryButton: View {
    var title: String; var icon: String; var action: () -> Void
    var body: some View { Button(action: action) { Label(title, systemImage: icon).font(.headline).frame(maxWidth: .infinity).padding(.vertical, 16).foregroundStyle(ink).background(lime, in: RoundedRectangle(cornerRadius: 16)) }.buttonStyle(.plain) }
}
struct SectionTitle: View { let text: String; var body: some View { Text(text).font(.headline).foregroundStyle(.white) } }
struct SubjectPicker: View {
    @Binding var selected: Subject
    var body: some View { HStack(spacing: 8) { ForEach(Subject.allCases) { s in Button { selected = s } label: { VStack(spacing: 8) { Image(systemName: s.icon).font(.title2); Text(s.name).font(.caption.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.7) }.frame(maxWidth: .infinity).padding(.vertical, 13).foregroundStyle(selected == s ? ink : s.tint).background(selected == s ? s.tint : s.tint.opacity(0.10), in: RoundedRectangle(cornerRadius: 14)) }.buttonStyle(.plain).accessibilityAddTraits(selected == s ? .isSelected : []) } } }
}
struct HomeView: View {
    @EnvironmentObject var store: StudyStore
    @State private var selected = Subject.math
    @State private var manual = false
    @State private var finish = false
    @State private var cancel = false
    @State private var editing: StudySession?
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let today = StudyMath.daySessions(store.data.sessions, context.date)
            let total = StudyMath.total(today)
            let active = store.data.running.map { StudyMath.calendar.isDate($0.date, inSameDayAs: context.date) ? Int($0.elapsed(at: context.date)) : 0 } ?? 0
            let progress = min(1.0, Double(total + active) / Double(store.data.goalMinutes * 60))
            Page(title: "StudyGrind", subtitle: StudyMath.label(context.date, "EEEE, d MMMM")) {
                Card {
                    HStack { VStack(alignment: .leading, spacing: 8) { Text("DZISIEJSZY FOCUS").font(.caption.weight(.semibold)).tracking(1.3).foregroundStyle(muted); Text(StudyMath.duration(total + active)).font(.system(size: 35, weight: .bold, design: .rounded)).monospacedDigit().minimumScaleFactor(0.65); Text("Cel: \(StudyMath.duration(store.data.goalMinutes * 60))").font(.subheadline).foregroundStyle(muted) }; Spacer(); ZStack { Circle().stroke(lime.opacity(0.12), lineWidth: 8); Circle().trim(from: 0, to: progress).stroke(lime, style: StrokeStyle(lineWidth: 8, lineCap: .round)).rotationEffect(.degrees(-90)); Text("\(Int(progress * 100))%").font(.headline.monospacedDigit()) }.frame(width: 76, height: 76).accessibilityLabel("Realizacja celu \(Int(progress * 100)) procent") }
                    Divider().overlay(.white.opacity(0.05))
                    HStack { Label("\(StudyMath.streak(store.data.sessions, now: context.date)) dni serii", systemImage: "flame.fill").foregroundStyle(lime); Spacer(); Label("\(today.reduce(0) { $0 + $1.tasks }) zadań", systemImage: "checkmark.circle").foregroundStyle(muted) }.font(.subheadline.weight(.medium))
                }
                Card {
                    if let running = store.data.running {
                        HStack { Circle().fill(running.resumed == nil ? muted : running.subject.tint).frame(width: 8, height: 8); Text(running.resumed == nil ? "SESJA WSTRZYMANA" : "NAUKA W TOKU").font(.caption.weight(.semibold)).tracking(1); Spacer(); Text(running.subject.name).foregroundStyle(running.subject.tint).font(.subheadline.weight(.medium)) }
                        Text(StudyMath.clock(Int(running.elapsed(at: context.date)))).font(.system(size: 49, weight: .medium, design: .rounded)).monospacedDigit().frame(maxWidth: .infinity).minimumScaleFactor(0.5).padding(.vertical, 12)
                        HStack { Button { store.togglePause() } label: { Label(running.resumed == nil ? "Wznów" : "Pauza", systemImage: running.resumed == nil ? "play.fill" : "pause.fill").frame(maxWidth: .infinity).padding(14).background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14)) }.buttonStyle(.plain); PrimaryButton(title: "Zakończ", icon: "stop.fill") { if running.resumed != nil { store.togglePause() }; finish = true } }
                        Button("Anuluj sesję", role: .destructive) { cancel = true }.font(.caption).frame(maxWidth: .infinity)
                    } else { SectionTitle(text: "Czas na naukę"); SubjectPicker(selected: $selected); PrimaryButton(title: "Rozpocznij naukę", icon: "play.fill") { store.start(selected) }; Button { manual = true } label: { Label("Dodaj sesję ręcznie", systemImage: "plus.circle").font(.subheadline.weight(.semibold)).frame(maxWidth: .infinity).padding(.vertical, 5) }.buttonStyle(.plain).foregroundStyle(muted) }
                }
                Card { SectionTitle(text: "Ostatnie 7 dni"); WeekBars(days: StudyMath.days(ending: context.date, count: 7), sessions: store.data.sessions) }
                if let exam = store.data.examDate { Card { HStack { Image(systemName: "flag.checkered").foregroundStyle(lime); VStack(alignment: .leading) { Text("Do egzaminu").font(.subheadline).foregroundStyle(muted); Text("\(max(0, StudyMath.calendar.dateComponents([.day], from: StudyMath.day(context.date), to: StudyMath.day(exam)).day ?? 0)) dni").font(.title2.bold()) }; Spacer() } } }
                SectionTitle(text: "Dzisiejsze sesje")
                if today.isEmpty { EmptyMessage(text: "Jeszcze nic nie zapisano. Każda minuta się liczy.") } else { ForEach(today) { session in Button { editing = session } label: { SessionRow(session: session) }.buttonStyle(.plain) } }
            }
        }.sheet(isPresented: $manual) { SessionEditor(subject: selected, date: .now) }.sheet(item: $editing) { SessionEditor(subject: $0.subject, date: $0.date, existing: $0) }.sheet(isPresented: $finish) { FinishSheet() }.confirmationDialog("Usunąć niezapisaną sesję?", isPresented: $cancel, titleVisibility: .visible) { Button("Usuń sesję", role: .destructive) { store.cancel() } }
    }
}
struct EmptyMessage: View { let text: String; var body: some View { Text(text).font(.subheadline).foregroundStyle(muted).padding(20).frame(maxWidth: .infinity, alignment: .leading).background(panel, in: RoundedRectangle(cornerRadius: 18)) } }
struct SessionRow: View {
    let session: StudySession
    var body: some View { HStack(spacing: 12) { Image(systemName: session.subject.icon).font(.title3).foregroundStyle(session.subject.tint).frame(width: 44, height: 44).background(session.subject.tint.opacity(0.11), in: RoundedRectangle(cornerRadius: 13)); VStack(alignment: .leading, spacing: 4) { Text(session.subject.name).font(.subheadline.weight(.semibold)); Text(StudyMath.label(session.date, "HH:mm") + (session.note.isEmpty ? "" : " · " + session.note)).font(.caption).foregroundStyle(muted).lineLimit(1); if session.tasks > 0 { Text("\(session.tasks) zadań").font(.caption2).foregroundStyle(muted) } }; Spacer(); Text(StudyMath.duration(session.seconds)).font(.subheadline.weight(.semibold)).monospacedDigit(); Image(systemName: "chevron.right").font(.caption2).foregroundStyle(muted) }.padding(13).background(panel, in: RoundedRectangle(cornerRadius: 18)) }
}
struct WeekBars: View {
    let days: [Date]; let sessions: [StudySession]
    var body: some View { Chart { ForEach(days, id: \.self) { date in ForEach(Subject.allCases) { s in BarMark(x: .value("Dzień", StudyMath.label(date, "EE")), y: .value("Minuty", Double(StudyMath.total(StudyMath.daySessions(sessions, date).filter { $0.subject == s })) / 60)).foregroundStyle(by: .value("Przedmiot", s.name)) } } }.chartForegroundStyleScale(domain: Subject.allCases.map(\.name), range: Subject.allCases.map(\.tint)).chartLegend(.hidden).chartYAxis { AxisMarks(position: .leading) }.frame(height: 145).accessibilityLabel("Wykres minut nauki według dni i przedmiotów") }
}
struct CalendarScreen: View {
    @EnvironmentObject var store: StudyStore
    @State private var month = Date()
    @State private var selected = Date()
    @State private var manual = false
    @State private var editing: StudySession?
    var body: some View {
        let days = StudyMath.month(month)
        let offset = days.first.map { (StudyMath.calendar.component(.weekday, from: $0) + 5) % 7 } ?? 0
        let sessions = StudyMath.daySessions(store.data.sessions, selected)
        let monthSessions = store.data.sessions.filter { StudyMath.calendar.isDate($0.date, equalTo: month, toGranularity: .month) }
        Page(title: "Kalendarz", subtitle: "Twoja historia") {
            Card {
                HStack { Button { shift(-1) } label: { Image(systemName: "chevron.left").padding(10) }; Spacer(); Text(StudyMath.label(month, "LLLL yyyy").capitalized).font(.headline); Spacer(); Button { shift(1) } label: { Image(systemName: "chevron.right").padding(10) } }.foregroundStyle(lime)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 5) {
                    ForEach(Array(["Pn","Wt","Śr","Cz","Pt","So","Nd"].enumerated()), id: \.offset) { _, name in Text(name).font(.caption2.weight(.semibold)).foregroundStyle(muted).padding(.bottom, 4) }
                    ForEach(0..<offset, id: \.self) { _ in Color.clear.frame(height: 52) }
                    ForEach(days, id: \.self) { day in
                        let items = StudyMath.daySessions(store.data.sessions, day)
                        let total = StudyMath.total(items)
                        let isSelected = StudyMath.calendar.isDate(day, inSameDayAs: selected)
                        Button { selected = day } label: { VStack(spacing: 4) { Text("\(StudyMath.calendar.component(.day, from: day))").font(.subheadline.weight(.semibold)); Text(total > 0 ? (total >= 3600 ? String(format: "%.1fh", Double(total)/3600) : "\(max(1,total/60))m") : " ").font(.system(size: 9, weight: .medium)).lineLimit(1).minimumScaleFactor(0.7); HStack(spacing: 2) { ForEach(Subject.allCases.filter { s in items.contains { $0.subject == s } }) { s in Circle().fill(s.tint).frame(width: 4, height: 4) } }.frame(height: 4) }.frame(maxWidth: .infinity).frame(height: 53).foregroundStyle(.white).background(total > 0 ? lime.opacity(min(0.25, 0.06 + Double(total)/43200)) : .white.opacity(0.025), in: RoundedRectangle(cornerRadius: 9)).overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(isSelected ? lime : (StudyMath.calendar.isDateInToday(day) ? muted : .clear), lineWidth: 1.4)) }.buttonStyle(.plain).accessibilityLabel("\(StudyMath.label(day, "d MMMM")), \(StudyMath.duration(total))")
                    }
                }
                HStack(spacing: 10) { ForEach(Subject.allCases) { s in Label(s.name, systemImage: "circle.fill").font(.system(size: 10)).foregroundStyle(s.tint) } }.frame(maxWidth: .infinity)
                Divider(); HStack { Text("W tym miesiącu").foregroundStyle(muted); Spacer(); Text(StudyMath.duration(StudyMath.total(monthSessions))).font(.headline) }.font(.subheadline)
            }
            HStack { VStack(alignment: .leading, spacing: 4) { SectionTitle(text: StudyMath.label(selected, "EEEE, d MMMM").capitalized); Text(StudyMath.duration(StudyMath.total(sessions))).foregroundStyle(lime).font(.title2.bold()) }; Spacer(); Button { manual = true } label: { Image(systemName: "plus.circle.fill").font(.system(size: 32)).foregroundStyle(lime) }.disabled(StudyMath.day(selected) > StudyMath.day(Date())).accessibilityLabel("Dodaj sesję w wybranym dniu") }
            if sessions.isEmpty { EmptyMessage(text: "Brak zapisanych sesji w tym dniu.") } else { ForEach(sessions) { s in Button { editing = s } label: { SessionRow(session: s) }.buttonStyle(.plain) } }
        }.sheet(isPresented: $manual) { SessionEditor(subject: .math, date: min(selected, Date())) }.sheet(item: $editing) { SessionEditor(subject: $0.subject, date: $0.date, existing: $0) }
    }
    private func shift(_ n: Int) { if let next = StudyMath.calendar.date(byAdding: .month, value: n, to: month) { month = next; selected = StudyMath.month(next).first ?? next } }
}
struct StatsScreen: View {
    @EnvironmentObject var store: StudyStore
    @State private var period = 0
    var body: some View {
        let now = Date()
        let days = period == 0 ? StudyMath.week(now) : StudyMath.month(now)
        let sessions = store.data.sessions.filter { days.contains(StudyMath.day($0.date)) }
        let total = StudyMath.total(sessions)
        let activeDays = Set(sessions.map { StudyMath.day($0.date) }).count
        let goal = period == 0 ? store.data.weeklyGoalMinutes * 60 : store.data.goalMinutes * 60 * days.count
        Page(title: "Statystyki", subtitle: "Twój progres") {
            Picker("Okres", selection: $period) { Text("Tydzień").tag(0); Text("Miesiąc").tag(1) }.pickerStyle(.segmented)
            Card { Text("ŁĄCZNY CZAS").font(.caption.weight(.semibold)).tracking(1).foregroundStyle(muted); Text(StudyMath.duration(total)).font(.system(size: 39, weight: .bold, design: .rounded)); ProgressView(value: min(Double(total)/Double(max(1,goal)),1)).tint(lime); Text("Cel: \(StudyMath.duration(goal))").font(.caption).foregroundStyle(muted) }
            HStack(spacing: 10) { Card { Text("Aktywne dni").font(.caption).foregroundStyle(muted); Text("\(activeDays)").font(.title.bold()) }; Card { Text("Śr. aktywny dzień").font(.caption).foregroundStyle(muted); Text(StudyMath.duration(total/max(1,activeDays))).font(.title3.bold()).minimumScaleFactor(0.6) } }
            Card { SectionTitle(text: "Nauka według dni"); if period == 0 { WeekBars(days: days, sessions: sessions) } else { Chart { ForEach(days, id: \.self) { day in BarMark(x: .value("Dzień", StudyMath.calendar.component(.day, from: day)), y: .value("Minuty", Double(StudyMath.total(StudyMath.daySessions(sessions, day)))/60)).foregroundStyle(lime) } }.chartYAxis { AxisMarks(position: .leading) }.frame(height: 150) } }
            Card { SectionTitle(text: "Przedmioty"); ForEach(Subject.allCases) { s in let seconds = StudyMath.total(sessions.filter { $0.subject == s }); VStack(alignment: .leading, spacing: 8) { HStack { Label(s.name, systemImage: s.icon).foregroundStyle(s.tint); Spacer(); Text(StudyMath.duration(seconds)).fontWeight(.semibold) }.font(.subheadline); ProgressView(value: total == 0 ? 0 : Double(seconds)/Double(total)).tint(s.tint) } } }
            Card { SectionTitle(text: "Podsumowanie"); stat("Sesje", "\(sessions.count)"); stat("Rozwiązane zadania", "\(sessions.reduce(0) { $0 + $1.tasks })"); stat("Aktualna seria", "\(StudyMath.streak(store.data.sessions)) dni"); stat("Czas od początku", StudyMath.duration(StudyMath.total(store.data.sessions))) }
        }
    }
    func stat(_ label: String, _ value: String) -> some View { HStack { Text(label).foregroundStyle(muted); Spacer(); Text(value).fontWeight(.semibold) }.font(.subheadline) }
}
struct SessionEditor: View {
    @EnvironmentObject var store: StudyStore
    @Environment(\.dismiss) var dismiss
    @State var subject: Subject
    @State var date: Date
    var existing: StudySession? = nil
    @State private var hours = 0
    @State private var minutes = 30
    @State private var note = ""
    @State private var tasks = 0
    @State private var confirmDelete = false
    var body: some View {
        NavigationStack { Form {
            Section("Przedmiot") { Picker("Przedmiot", selection: $subject) { ForEach(Subject.allCases) { Text($0.name).tag($0) } } }
            Section("Kiedy?") { DatePicker("Początek", selection: $date, in: ...Date(), displayedComponents: [.date,.hourAndMinute]) }
            Section("Czas nauki") { Stepper("\(hours) godz.", value: $hours, in: 0...23); Stepper("\(minutes) min", value: $minutes, in: 0...59) }
            Section("Szczegóły (opcjonalne)") { TextField("Temat lub notatka", text: $note, axis: .vertical).lineLimit(2...5); Stepper("Zadania: \(tasks)", value: $tasks, in: 0...999) }
            if existing != nil { Section { Button("Usuń sesję", role: .destructive) { confirmDelete = true } } }
        }.navigationTitle(existing == nil ? "Dodaj sesję" : "Edytuj sesję").navigationBarTitleDisplayMode(.inline).toolbar { ToolbarItem(placement: .cancellationAction) { Button("Anuluj") { dismiss() } }; ToolbarItem(placement: .confirmationAction) { Button("Zapisz") { let chosen = (hours*60+minutes)*60; let original = existing?.seconds ?? 0; let seconds = existing != nil && chosen == (original/60)*60 ? original : chosen; store.save(StudySession(id: existing?.id ?? UUID(), subject: subject, date: date, seconds: seconds, note: note, tasks: tasks)); if store.error == nil { dismiss() } }.disabled(hours == 0 && minutes == 0 && (existing?.seconds ?? 0) >= 60 || hours == 0 && minutes == 0 && existing == nil) } }.onAppear { if let existing { hours = min(23,existing.seconds/3600); minutes = existing.seconds/60%60; note = existing.note; tasks = min(999,existing.tasks) } }.confirmationDialog("Usunąć sesję?", isPresented: $confirmDelete, titleVisibility: .visible) { Button("Usuń", role: .destructive) { if let existing { store.delete(existing) }; dismiss() } } }.tint(lime)
    }
}
struct FinishSheet: View {
    @EnvironmentObject var store: StudyStore
    @Environment(\.dismiss) var dismiss
    @State private var note = ""
    @State private var tasks = 0
    var body: some View { NavigationStack { Form { Section("Ukończona nauka") { if let r = store.data.running { Text(r.subject.name); Text(StudyMath.clock(Int(r.elapsed()))).font(.title.monospacedDigit()) } }; Section("Szczegóły (opcjonalne)") { TextField("Czego się uczyłeś?", text: $note, axis: .vertical); Stepper("Zadania: \(tasks)", value: $tasks, in: 0...999) } }.navigationTitle("Zapisz sesję").navigationBarTitleDisplayMode(.inline).toolbar { ToolbarItem(placement: .cancellationAction) { Button("Wróć") { dismiss() } }; ToolbarItem(placement: .confirmationAction) { Button("Zapisz") { store.finish(note: note, tasks: tasks); if store.error == nil { dismiss() } } } } }.tint(lime) }
}
struct BackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json, .commaSeparatedText, .plainText] }
    var bytes: Data
    init(bytes: Data) { self.bytes = bytes }
    init(configuration: ReadConfiguration) throws { bytes = configuration.file.regularFileContents ?? Data() }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper { FileWrapper(regularFileWithContents: bytes) }
}
struct SettingsScreen: View {
    @EnvironmentObject var store: StudyStore
    @State private var daily = 120
    @State private var weekly = 600
    @State private var hasExam = false
    @State private var exam = Date()
    @State private var exporter = false
    @State private var importer = false
    @State private var pendingRestore: Data?
    @State private var confirmRestore = false
    @State private var document = BackupDocument(bytes: Data())
    @State private var exportType: UTType = .json
    @State private var filename = "StudyGrind-backup"
    var body: some View {
        Page(title: "Ustawienia", subtitle: "Po Twojemu") {
            Card { SectionTitle(text: "Twoje cele"); Stepper("Dzienny: \(StudyMath.duration(daily*60))", value: $daily, in: 15...720, step: 15); Stepper("Tygodniowy: \(StudyMath.duration(weekly*60))", value: $weekly, in: 30...5040, step: 30); Toggle("Odliczanie do egzaminu", isOn: $hasExam); if hasExam { DatePicker("Termin", selection: $exam, displayedComponents: .date) }; PrimaryButton(title: "Zapisz ustawienia", icon: "checkmark") { store.settings(daily: daily, weekly: weekly, exam: hasExam ? exam : nil) } }
            Card { SectionTitle(text: "Twoje dane"); Text("Historia jest zapisywana lokalnie. Eksportuj kopię przed odinstalowaniem aplikacji.").font(.subheadline).foregroundStyle(muted); Button { document = BackupDocument(bytes: store.backup()); exportType = .json; filename = "StudyGrind-backup"; exporter = true } label: { Label("Eksport kopii JSON", systemImage: "square.and.arrow.up") }; Button { document = BackupDocument(bytes: Data(store.csv.utf8)); exportType = .commaSeparatedText; filename = "StudyGrind-historia"; exporter = true } label: { Label("Eksport CSV", systemImage: "tablecells") }; Button { importer = true } label: { Label("Przywróć kopię JSON", systemImage: "square.and.arrow.down") } }
            Card { SectionTitle(text: "StudyGrind · 1.0"); Text("Bez konta, reklam i obowiązkowych przerw. Sesje są przypisane do dnia rozpoczęcia. Dane pozostają na urządzeniu, chyba że je samodzielnie wyeksportujesz.").font(.subheadline).foregroundStyle(muted) }
        }.onAppear { daily = store.data.goalMinutes; weekly = store.data.weeklyGoalMinutes; hasExam = store.data.examDate != nil; exam = store.data.examDate ?? Date() }.fileExporter(isPresented: $exporter, document: document, contentType: exportType, defaultFilename: filename) { result in if case .failure(let e) = result { store.error = e.localizedDescription } }.fileImporter(isPresented: $importer, allowedContentTypes: [.json]) { result in do { let url = try result.get(); let access = url.startAccessingSecurityScopedResource(); defer { if access { url.stopAccessingSecurityScopedResource() } }; pendingRestore = try Data(contentsOf: url); confirmRestore = true } catch { store.error = error.localizedDescription } }.confirmationDialog("Zastąpić bieżącą historię kopią?", isPresented: $confirmRestore, titleVisibility: .visible) { Button("Przywróć", role: .destructive) { if let pendingRestore { store.restore(pendingRestore); daily = store.data.goalMinutes; weekly = store.data.weeklyGoalMinutes; hasExam = store.data.examDate != nil; exam = store.data.examDate ?? Date() }; pendingRestore = nil } }
    }
}
