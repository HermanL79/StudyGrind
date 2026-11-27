import Foundation
import SwiftUI
import Combine

@MainActor final class StudyStore: ObservableObject {
    @Published private(set) var data = StudyData()
    @Published var error: String?
    private let url: URL
    init() {
        let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("StudyGrind", isDirectory: true)
        url = folder.appendingPathComponent("history.json")
        do { try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true); if FileManager.default.fileExists(atPath: url.path) { data = try JSONDecoder().decode(StudyData.self, from: Data(contentsOf: url)) } } catch { self.error = "Nie udało się odczytać danych: \(error.localizedDescription)" }
    }
    private func commit(_ value: StudyData) -> Bool {
        do { let bytes = try JSONEncoder().encode(value); try bytes.write(to: url, options: .atomic); data = value; return true } catch { self.error = "Nie udało się zapisać danych: \(error.localizedDescription)"; return false }
    }
    func start(_ subject: Subject) { guard data.running == nil else { return }; var d = data; let now = Date(); d.running = RunningSession(subject: subject, date: now, resumed: now); _ = commit(d) }
    func togglePause() { guard var running = data.running else { return }; if running.resumed == nil { running.resume() } else { running.pause() }; var d = data; d.running = running; _ = commit(d) }
    func finish(note: String, tasks: Int) { guard let r = data.running else { return }; var d = data; let seconds = Int(r.elapsed()); if seconds > 0 { d.sessions.append(StudySession(subject: r.subject, date: r.date, seconds: seconds, note: note, tasks: tasks)) }; d.running = nil; _ = commit(d) }
    func cancel() { var d = data; d.running = nil; _ = commit(d) }
    func save(_ session: StudySession) { guard session.seconds > 0 else { return }; var d = data; if let index = d.sessions.firstIndex(where: { $0.id == session.id }) { d.sessions[index] = session } else { d.sessions.append(session) }; _ = commit(d) }
    func delete(_ session: StudySession) { var d = data; d.sessions.removeAll { $0.id == session.id }; _ = commit(d) }
    func settings(daily: Int, weekly: Int, exam: Date?) { var d = data; d.goalMinutes = max(1, daily); d.weeklyGoalMinutes = max(1, weekly); d.examDate = exam; _ = commit(d) }
    func backup() -> Data { (try? JSONEncoder().encode(data)) ?? Data() }
    func restore(_ bytes: Data) { do { let new = try JSONDecoder().decode(StudyData.self, from: bytes); guard new.goalMinutes > 0, new.goalMinutes <= 1440, new.weeklyGoalMinutes > 0, new.weeklyGoalMinutes <= 10080, new.sessions.allSatisfy({ $0.seconds > 0 && $0.seconds <= 31_536_000 && $0.tasks >= 0 }), Set(new.sessions.map(\.id)).count == new.sessions.count, new.running.map({ $0.accumulated.isFinite && $0.accumulated >= 0 }) ?? true else { throw CocoaError(.fileReadCorruptFile) }; _ = commit(new) } catch { self.error = "Nieprawidłowa kopia: \(error.localizedDescription)" } }
    var csv: String { func quote(_ s: String) -> String { "\"" + s.replacingOccurrences(of: "\"", with: "\"\"") + "\"" }; return "Data;Przedmiot;Sekundy;Zadania;Notatka\n" + data.sessions.sorted { $0.date < $1.date }.map { "\(StudyMath.label($0.date, "yyyy-MM-dd HH:mm"));\(quote($0.subject.name));\($0.seconds);\($0.tasks);\(quote($0.note))" }.joined(separator: "\n") }
}
