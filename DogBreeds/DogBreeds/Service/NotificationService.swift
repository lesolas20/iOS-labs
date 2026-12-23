import Foundation
import UserNotifications

enum NotificationPermission {
    case notDetermined
    case granted
    case denied
}

protocol NotificationServicing {
    func permission() async -> NotificationPermission
    /// Shows the system prompt (only possible once). Returns whether access was granted.
    func requestPermission() async -> Bool
    func send(title: String, body: String) async throws
}

final class NotificationService: NSObject, NotificationServicing, UNUserNotificationCenterDelegate {
    private let center = UNUserNotificationCenter.current()

    override init() {
        super.init()
        center.delegate = self
    }

    func permission() async -> NotificationPermission {
        switch await center.notificationSettings().authorizationStatus {
        case .notDetermined: return .notDetermined
        case .denied: return .denied
        default: return .granted  // authorized, provisional, ephemeral
        }
    }

    func requestPermission() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
    }

    func send(title: String, body: String) async throws {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        // A nil trigger delivers the notification immediately. The fixed identifier
        // makes a new notification replace the previous one instead of piling up.
        let request = UNNotificationRequest(identifier: "breed-loaded", content: content, trigger: nil)
        try await center.add(request)
    }

    // By default iOS suppresses notifications while the app is in the foreground,
    // which is where this one is always posted from.
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}
