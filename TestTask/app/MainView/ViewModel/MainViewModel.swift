import Foundation
import UIKit

final class MainViewModel {
    
    private weak var view: ViewControllerProtocol?
    private var backgroundTaskID: UIBackgroundTaskIdentifier = .invalid
    
    init(view: ViewControllerProtocol) {
        self.view = view
    }

    private var timer: Timer?
    private let interval: TimeInterval = 120 // 2 min
    private var counter: Int = 1

    func startCollecting() {
        stop()
        timer = Timer.scheduledTimer(
            timeInterval: interval,
            target: self,
            selector: #selector(timerFired),
            userInfo: nil,
            repeats: true
        )
        RunLoop.main.add(timer!, forMode: .common)
        timerFired()
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    @objc private func timerFired() {
        UIDevice.current.isBatteryMonitoringEnabled = true
        let batteryLevel = UIDevice.current.batteryLevel

        guard batteryLevel >= 0 else {
            view?.showAlert(msg: "Не удалось получить уровень батареи.")
            return
        }

        let batteryPercent = Int(batteryLevel * 100)
        let post = PostModel(
            userId: 1,
            id: counter,
            title: "Battery Level Update",
            body: "Current battery level is \(batteryPercent)%"
        )

        counter += 1

        do {
            let jsonData = try JSONEncoder().encode(post)
            sendInfoForBattery(base64: jsonData.base64EncodedString())
        } catch {
            view?.showAlert(msg: "Не удалось закодировать данные")
        }
    }
    
    private func sendInfoForBattery(base64: String) {
        NetworkService.shared.send(base64EncodedData: base64) { [weak self] success, errorMessage in
            print(base64)
            DispatchQueue.main.async {
                if success {
                    self?.view?.showAlert(msg: "Данные успешно отправлены")
                } else {
                    self?.view?.showAlert(msg: errorMessage ?? "Ошибка при отправке данных")
                }
            }
        }
    }
}
