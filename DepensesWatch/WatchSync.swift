import Foundation
import WatchConnectivity
import Combine
import SwiftData

/// Synchronisation côté montre : la montre affiche un instantané envoyé par l'iPhone
/// et lui transmet les dépenses ajoutées ou supprimées depuis le poignet.
final class WatchSync: NSObject, ObservableObject, WCSessionDelegate {
    static let shared = WatchSync()

    private var context: ModelContext?
    private let defaults = UserDefaults.standard
    /// Dépenses ajoutées sur la montre et pas encore confirmées par l'iPhone.
    private var pendingAdds: Set<UUID> = []

    private override init() {
        super.init()
    }

    func start(context: ModelContext) {
        self.context = context
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        session.delegate = self
        session.delegateQueue = .main
        session.activate()
    }

    // MARK: Envoi vers l'iPhone

    func sendAdd(_ expense: Expense) {
        pendingAdds.insert(expense.syncID)
        send(WatchPayload.addMessage(for: expense))
    }

    func sendDelete(syncID: UUID) {
        pendingAdds.remove(syncID)
        send(["type": "deleteExpense", "syncID": syncID.uuidString])
    }

    func requestSnapshot() {
        send(["type": "requestSnapshot"])
    }

    private func send(_ message: [String: Any]) {
        let session = WCSession.default
        guard session.activationState == .activated else { return }
        if session.isReachable {
            session.sendMessage(message, replyHandler: nil) { _ in
                session.transferUserInfo(message)
            }
        } else {
            session.transferUserInfo(message)
        }
    }

    // MARK: Réception de l'iPhone

    private func handle(_ message: [String: Any]) {
        guard let type = message["type"] as? String else { return }
        if type == "snapshot" {
            applySnapshot(message)
        }
    }

    private func applySnapshot(_ snapshot: [String: Any]) {
        guard let context else { return }
        if let code = snapshot["currencyCode"] as? String {
            defaults.set(code, forKey: "currencyCode")
        }
        if let budget = snapshot["monthlyBudget"] as? Double {
            defaults.set(budget, forKey: "monthlyBudget")
        }
        guard let payloads = snapshot["expenses"] as? [[String: Any]] else { return }

        do {
            let existing = try context.fetch(FetchDescriptor<Expense>())
            var byID: [UUID: Expense] = [:]
            for expense in existing {
                byID[expense.syncID] = expense
            }

            for payload in payloads {
                guard let record = WatchPayload.record(from: payload) else { continue }
                pendingAdds.remove(record.syncID)
                if let current = byID[record.syncID] {
                    current.amount = record.amount
                    current.date = record.date
                    current.note = record.note
                    current.categoryRaw = record.categoryRaw
                    byID.removeValue(forKey: record.syncID)
                } else {
                    context.insert(
                        Expense(
                            syncID: record.syncID,
                            amount: record.amount,
                            date: record.date,
                            note: record.note,
                            category: record.category,
                            createdAt: record.createdAt
                        )
                    )
                }
            }

            // Supprime les dépenses retirées sur l'iPhone, sans toucher aux ajouts encore en transit.
            for (id, leftover) in byID where !pendingAdds.contains(id) {
                context.delete(leftover)
            }

            try context.save()
        } catch {
            print("Dépenses : application de l'instantané impossible (\(error))")
        }
    }

    // MARK: WCSessionDelegate

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        guard activationState == .activated else { return }
        if !session.receivedApplicationContext.isEmpty {
            applySnapshot(session.receivedApplicationContext)
        }
        requestSnapshot()
    }

    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        handle(applicationContext)
    }

    func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        handle(userInfo)
    }

    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        handle(message)
    }
}
