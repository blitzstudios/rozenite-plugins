import SwiftUI

/// The app a UI test bundle has to name as its target. The runner never launches it.
@main
struct DeviceRunnerHostApp: App {
  var body: some Scene {
    WindowGroup { Text("Rozenite device runner") }
  }
}
