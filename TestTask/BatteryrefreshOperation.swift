import Foundation
import UIKit

class BatteryRefreshOperation: Operation {

    override func main() {
        if isCancelled { return }

        UIDevice.current.isBatteryMonitoringEnabled = true
        let batteryLevel = UIDevice.current.batteryLevel
        guard batteryLevel >= 0 else { return }

        let percent = Int(batteryLevel * 100)
        let post = PostModel(
            userId: 1,
            id: Int(Date().timeIntervalSince1970),
            title: "Battery Level Update",
            body: "Battery level is \(percent)%"
        )

        do {
            let data = try JSONEncoder().encode(post)
            let base64 = data.base64EncodedString()

            let semaphore = DispatchSemaphore(value: 0)

            NetworkService.shared.send(base64EncodedData: base64) { success, _ in
                semaphore.signal()
            }

            semaphore.wait()
        } catch {
            print("Error encoding")
        }
    }
}
