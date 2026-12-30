#if os(iOS)
import Foundation
import WatchConnectivity
import Combine
import SwiftData

/// Synchronisation côté iPhone : l'iPhone est la référence, l'Apple Watch reçoit un instantané.
final class PhoneWatchSync: NSObject, ObservableObject, WCSessionDelegate {
    static let shared = PhoneWatchSync()

    private var context: ModelContext?
    private let defaults = UserDefaults.standard

    private override init() {
        super.init()
    }

    /// À appeler dès que le contexte SwiftData est disponible.
    func start(context: ModelContext) {
        self.context = context
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        session.delegate = self
        session.delegateQueue = .main
        session.activate()
    }

    /// Envoie l'état complet (dépenses, devise, budget) à la montre.
    func pushSnapshot() {
        guard let context else { return }
        let session = WCSession.default
        guard session.activationState == .activated else { return }
        do {
            let expenses = try context.fetch(FetchDescriptor<Expense>(sortBy: [SortDescriptor(\Expense.date, order: .reverse)]))
            let snapshot = WatchPayload.snapshot(
                expenses: expenses,
                currencyCode: defaults.string(forKey: "currencyCode") ?? "EUR",
                monthlyBudget: defaults.double(forKey: "monthlyBudget")
            )
            do {
                try session.updateApplicationContext(snapshot)
            } catch {
                session.transferUserInfo(snapshot)
            }
        } catch {
            print("Dépenses : lecture impossible pour la synchronisation (\(error))")
        }
    }

    // MARK: Messages venant de la montre

    private func handle(_ message: [String: Any]) {
        guard let type = message["type"] as? String else { return }
        switch type {
        case "requestSnapshot":
            pushSnapshot()
        case "addExpense":
            guard let payload = message["expense"] as? [String: Any], let record = WatchPayload.record(from: payload) else { return }
            upsert(record)
        case "deleteExpense":
            guard let raw = message["syncID"] as? String, let id = UUID(uuidString: raw) else { return }
            delete(syncID: id)
        default:
            break
        }
    }

    private func upsert(_ record: WatchExpenseRecord) {
        guard let context else { return }
        do {
            let id = record.syncID
            var descriptor = FetchDescriptor<Expense>(predicate: #Predicate { $0.syncID == id })
            descriptor.fetchLimit = 1
            if let existing = try context.fetch(descriptor).first {
                existing.amount = record.amount
                existing.date = record.date
                existing.note = record.note
                existing.categoryRaw = record.categoryRaw
            } else {
                context.insert(Expense(syncID: record.syncID, amount: record.amount, date: record.date, note: record.note, category: record.category, createdAt: record.createdAt))
            }
            try context.save()
        } catch {
            print("Dépenses : ajout depuis la montre impossible (\(error))")
        }
    }

    private func delete(syncID: UUID) {
        guard let context else { return }
        do {
            let descriptor = FetchDescriptor<Expense>(predicate: #Predicate { $0.syncID == syncID })
            for expense in try context.fetch(descriptor) {
                context.delete(expense)
            }
            try context.save()
        } catch {
            print("Dépenses : suppression depuis la montre impossible (\(error))")
        }
    }

    // MARK: WCSessionDelegate

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        if activationState == .activated {
            pushSnapshot()
        }
    }

    func sessionReachabilityDidChange(_ session: WCSession) {
        if session.isReachable {
            pushSnapshot()
        }
    }

    func sessionDidBecomeInactive(_ session: WCSession) { }

    func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }

    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        handle(message)
    }

    func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        handle(userInfo)
    }
}
#endif
