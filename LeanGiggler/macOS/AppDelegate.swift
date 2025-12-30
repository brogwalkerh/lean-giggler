import Cocoa

@main
class AppDelegate: NSObject, NSApplicationDelegate {

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Application has finished launching
    }

    func applicationWillTerminate(_ notification: Notification) {
        // Save game progress before termination
        GameManager.shared.saveProgress()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        // Application became active
    }

    func applicationWillResignActive(_ notification: Notification) {
        // Pause the game when app loses focus
        GameManager.shared.pauseGame()
        GameManager.shared.saveProgress()
    }
}
