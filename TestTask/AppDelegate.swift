//
//  AppDelegate.swift
//  TestTask
//
//  Created by Zaliva Alexandr on 07.08.2025.
//

import UIKit
import BackgroundTasks

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        //Will work when the application goes into the background
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: "com.testtask.batteryRefresh",
            using: nil
        ) { task in
            self.handleBatteryRefresh(task: task as! BGAppRefreshTask)
        }
        scheduleBatteryRefresh()
        return true
    }
    
    func handleBatteryRefresh(task: BGAppRefreshTask) {
        scheduleBatteryRefresh()

        let queue = OperationQueue()
        queue.maxConcurrentOperationCount = 1

        let operation = BatteryRefreshOperation()
        task.expirationHandler = {
            operation.cancel()
        }

        operation.completionBlock = {
            task.setTaskCompleted(success: !operation.isCancelled)
        }

        queue.addOperation(operation)
    }
    
    func scheduleBatteryRefresh() {
        let request = BGAppRefreshTaskRequest(identifier: "com.testtask.batteryRefresh")
        request.earliestBeginDate = Date(timeIntervalSinceNow: 120) // 2 min

        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            print("BGTask: \(error)")
        }
    }

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {}
}

