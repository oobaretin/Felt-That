import BackgroundTasks
import UIKit

enum BackgroundRefresh {
    static let taskIdentifier = "com.feltthat.app.earthquake-refresh"

    static func register(handler: @escaping () async -> Void) {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: taskIdentifier, using: nil) { task in
            guard let refresh = task as? BGAppRefreshTask else {
                task.setTaskCompleted(success: false)
                return
            }
            let operation = Task {
                await handler()
                refresh.setTaskCompleted(success: true)
            }
            refresh.expirationHandler = {
                operation.cancel()
            }
        }
    }

    static func schedule() {
        let request = BGAppRefreshTaskRequest(identifier: taskIdentifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60)
        try? BGTaskScheduler.shared.submit(request)
    }
}