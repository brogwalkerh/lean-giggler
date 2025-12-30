import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        // Create window programmatically
        window = UIWindow(frame: UIScreen.main.bounds)

        let gameViewController = GameViewController()
        window?.rootViewController = gameViewController
        window?.makeKeyAndVisible()

        return true
    }

    func applicationWillResignActive(_ application: UIApplication) {
        // Pause the game when app goes to background
        GameManager.shared.pauseGame()
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        // Save game progress
        GameManager.shared.saveProgress()
    }

    func applicationWillEnterForeground(_ application: UIApplication) {
        // Resume will be handled by user
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        // Called when app becomes active
    }

    func applicationWillTerminate(_ application: UIApplication) {
        // Save game progress before termination
        GameManager.shared.saveProgress()
    }
}
