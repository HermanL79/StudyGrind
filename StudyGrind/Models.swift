import Foundation

enum Subject: String, Codable, CaseIterable, Identifiable {
    case math, polish, english
    var id: String { rawValue }
    var name: String { switch self { case .math: return "Matematyka"; case .polish: return "Polski"; case .english: return "Angielski" } }
    var icon: String { switch self { case .math: return "function"; case .polish: return "book.closed"; case .english: return "globe.europe.africa" } }
}
struct StudySession: Codable, Identifiable, Equatable {
    var id = UUID()
    var subject: Subject
    var date: Date
    var seconds: Int
    var note: String = ""
    var tasks: Int = 0
}
struct RunningSession: Codable, Equatable {
    var subject: Subject
    var date: Date
    var accumulated: Double = 0
    var resumed: Date?
    func elapsed(at now: Date = Date()) -> Double { max(0, accumulated + (resumed.map { max(0, now.timeIntervalSince($0)) } ?? 0)) }
    mutating func pause(at now: Date = Date()) { accumulated = elapsed(at: now); resumed = nil }
    mutating func resume(at now: Date = Date()) { if resumed == nil { resumed = now } }
}
struct StudyData: Codable {
    var sessions: [StudySession] = []
    var running: RunningSession?
    var goalMinutes: Int = 120
    var weeklyGoalMinutes: Int = 600
    var examDate: Date?
}
enum StudyMath {
    static var calendar: Calendar { var c = Calendar(identifier: .gregorian); c.firstWeekday = 2; c.minimumDaysInFirstWeek = 4; c.timeZone = .current; return c }
    static func day(_ date: Date) -> Date { calendar.startOfDay(for: date) }
    static func daySessions(_ sessions: [StudySession], _ date: Date) -> [StudySession] { sessions.filter { calendar.isDate($0.date, inSameDayAs: date) }.sorted { $0.date > $1.date } }
    static func total(_ sessions: [StudySession]) -> Int { sessions.reduce(0) { $0 + $1.seconds } }
    static func days(ending date: Date, count: Int) -> [Date] { (0..<count).reversed().compactMap { calendar.date(byAdding: .day, value: -$0, to: day(date)) } }
    static func week(_ date: Date) -> [Date] { guard let start = calendar.dateInterval(of: .weekOfYear, for: date)?.start else { return [] }; return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) } }
    static func month(_ date: Date) -> [Date] { guard let start = calendar.dateInterval(of: .month, for: date)?.start, let range = calendar.range(of: .day, in: .month, for: date) else { return [] }; return range.compactMap { calendar.date(byAdding: .day, value: $0 - 1, to: start) } }
    static func streak(_ sessions: [StudySession], now: Date = Date()) -> Int { let active = Set(sessions.filter { $0.seconds > 0 }.map { day($0.date) }); var date = day(now); if !active.contains(date) { date = calendar.date(byAdding: .day, value: -1, to: date) ?? date }; var count = 0; while active.contains(date) { count += 1; guard let prev = calendar.date(byAdding: .day, value: -1, to: date), prev != date else { break }; date = prev }; return count }
    static func duration(_ seconds: Int) -> String { let m = max(0, seconds) / 60; if m == 0 { return seconds > 0 ? "< 1 min" : "0 min" }; return m >= 60 ? "\(m / 60) h \(String(format: "%02d", m % 60)) min" : "\(m) min" }
    static func clock(_ seconds: Int) -> String { let n = max(0, seconds); return String(format: "%02d:%02d:%02d", n / 3600, (n / 60) % 60, n % 60) }
    static func label(_ date: Date, _ format: String) -> String { let f = DateFormatter(); f.locale = Locale(identifier: "pl_PL"); f.calendar = calendar; f.dateFormat = format; return f.string(from: date) }
}
