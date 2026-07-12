import Foundation
import Combine
import UserNotifications

final class CountdownModel: ObservableObject {
    @Published var remaining: TimeInterval = 0
    @Published var isRunning: Bool = false
    @Published var isFinished: Bool = false

    @Published var inputDays: Int = 0
    @Published var inputHours: Int = 0
    @Published var inputMinutes: Int = 5
    @Published var inputSeconds: Int = 0

    private var endDate: Date?
    private var originalDuration: TimeInterval = 0
    private var ticker: Timer?

    private enum Key {
        static let endDate = "endDate"
        static let remaining = "remainingSeconds"
        static let isRunning = "isRunning"
        static let originalDuration = "originalDuration"
        static let inputDays = "inputDays"
        static let inputHours = "inputHours"
        static let inputMinutes = "inputMinutes"
        static let inputSeconds = "inputSeconds"
    }

    init() {
        load()
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    var menuBarText: String {
        if isRunning || isFinished || remaining > 0 {
            return Self.format(remaining)
        }
        return "Timer"
    }

    static func format(_ interval: TimeInterval) -> String {
        let total = max(0, Int(interval.rounded()))
        let days = total / 86400
        let hours = (total % 86400) / 3600
        let minutes = (total % 3600) / 60
        let seconds = total % 60
        return String(format: "%d Days : %02d : %02d : %02d", days, hours, minutes, seconds)
    }

    var totalInputSeconds: TimeInterval {
        Double(inputDays * 86400 + inputHours * 3600 + inputMinutes * 60 + inputSeconds)
    }

    func start() {
        guard !isRunning else { return }
        let base = remaining > 0 ? remaining : totalInputSeconds
        guard base > 0 else { return }
        originalDuration = base
        endDate = Date().addingTimeInterval(base)
        isRunning = true
        isFinished = false
        persist()
        startTicking()
    }

    func pause() {
        guard isRunning else { return }
        remaining = max(0, endDate?.timeIntervalSinceNow ?? remaining)
        endDate = nil
        isRunning = false
        persist()
        stopTicking()
    }

    func reset() {
        isRunning = false
        isFinished = false
        endDate = nil
        remaining = 0
        originalDuration = 0
        persist()
        stopTicking()
    }

    private func tick() {
        guard isRunning, let end = endDate else { return }
        let rem = end.timeIntervalSinceNow
        if rem <= 0 {
            remaining = 0
            isRunning = false
            isFinished = true
            endDate = nil
            persist()
            stopTicking()
            notifyFinished()
        } else {
            remaining = rem
        }
    }

    private func startTicking() {
        stopTicking()
        tick()
        let timer = Timer(timeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.main.add(timer, forMode: .common)
        ticker = timer
    }

    private func stopTicking() {
        ticker?.invalidate()
        ticker = nil
    }

    private func notifyFinished() {
        let content = UNMutableNotificationContent()
        content.title = "Timer Finished"
        content.body = "Your countdown has reached zero."
        content.sound = .default
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }

    private func persist() {
        let d = UserDefaults.standard
        d.set(endDate, forKey: Key.endDate)
        d.set(remaining, forKey: Key.remaining)
        d.set(isRunning, forKey: Key.isRunning)
        d.set(originalDuration, forKey: Key.originalDuration)
        d.set(inputDays, forKey: Key.inputDays)
        d.set(inputHours, forKey: Key.inputHours)
        d.set(inputMinutes, forKey: Key.inputMinutes)
        d.set(inputSeconds, forKey: Key.inputSeconds)
    }

    private func load() {
        let d = UserDefaults.standard
        inputDays = d.integer(forKey: Key.inputDays)
        inputHours = d.integer(forKey: Key.inputHours)
        let hasMinutes = d.object(forKey: Key.inputMinutes) != nil
        inputMinutes = hasMinutes ? d.integer(forKey: Key.inputMinutes) : 5
        inputSeconds = d.integer(forKey: Key.inputSeconds)
        originalDuration = d.double(forKey: Key.originalDuration)

        let wasRunning = d.bool(forKey: Key.isRunning)
        let savedEndDate = d.object(forKey: Key.endDate) as? Date
        let savedRemaining = d.double(forKey: Key.remaining)

        if wasRunning, let end = savedEndDate {
            let rem = end.timeIntervalSinceNow
            if rem <= 0 {
                remaining = 0
                isRunning = false
                isFinished = true
                endDate = nil
                persist()
            } else {
                remaining = rem
                endDate = end
                isRunning = true
                startTicking()
            }
        } else {
            remaining = savedRemaining
            isRunning = false
        }
    }
}
