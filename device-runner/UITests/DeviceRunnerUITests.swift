import XCTest

/// Turns and folds the simulator it runs on, for `rz rotate` and `rz fold`. Reads "<seq> <command> [argument]" from
/// `cmd` in /tmp/rz-device-runner/<simulator udid> and answers each with "done <seq> …" or "error <seq> …" in `ack`.
/// Commands: `orient <portrait|portraitUpsideDown|landscapeLeft|landscapeRight>`, `hinge <radians>`, `status`, `quit`.
/// Exits after `idleLimit` without a command.
@MainActor
final class DeviceRunnerUITests: XCTestCase {
  let idleLimit: TimeInterval = 15 * 60

  lazy var directory: String = {
    let udid = ProcessInfo.processInfo.environment["SIMULATOR_UDID"] ?? "unknown"
    return "/tmp/rz-device-runner/\(udid)"
  }()

  func ack(_ text: String) {
    let path = "\(directory)/ack"
    let line = "\(text)\n"
    if let handle = FileHandle(forWritingAtPath: path) {
      handle.seekToEndOfFile()
      handle.write(Data(line.utf8))
      try? handle.close()
    } else {
      FileManager.default.createFile(atPath: path, contents: Data(line.utf8))
    }
  }

  /// XCUITest waits for the app in front to go idle before every device event, and an app with a repeating animation
  /// never does. The runner only turns and folds the device, so it doesn't need to wait.
  func disableQuiescenceWaits() {
    guard let cls = NSClassFromString("XCUIApplicationProcess") else { return }
    for name in ["waitForQuiescenceIncludingAnimationsIdle:", "waitForQuiescenceIncludingAnimationsIdle:isPreEvent:"] {
      let selector = NSSelectorFromString(name)
      guard let method = class_getInstanceMethod(cls, selector) else { continue }
      let noop: @convention(block) (AnyObject, Bool, Bool) -> Void = { _, _, _ in }
      method_setImplementation(method, imp_implementationWithBlock(noop))
    }
  }

  func orientationName(_ orientation: UIDeviceOrientation) -> String {
    switch orientation {
    case .portrait: return "portrait"
    case .portraitUpsideDown: return "portraitUpsideDown"
    case .landscapeLeft: return "landscapeLeft"
    case .landscapeRight: return "landscapeRight"
    default: return "other"
    }
  }

  func hingeDescription() -> String {
    guard let hinge = XCUIDevice.shared.hinge else { return "none" }
    return String(format: "%.0f°", hinge.angle * 180 / .pi)
  }

  func status() -> String {
    "orientation=\(orientationName(XCUIDevice.shared.orientation)) hinge=\(hingeDescription())"
  }

  func run(_ command: String, _ argument: String?) -> Result<String, Error> {
    switch command {
    case "orient":
      let orientations: [String: UIDeviceOrientation] = [
        "portrait": .portrait, "portraitUpsideDown": .portraitUpsideDown, "landscapeLeft": .landscapeLeft, "landscapeRight": .landscapeRight,
      ]
      guard let orientation = orientations[argument ?? ""] else {
        return .failure(RunnerError("orient takes portrait, portraitUpsideDown, landscapeLeft or landscapeRight"))
      }
      XCUIDevice.shared.orientation = orientation
      return .success(status())
    case "hinge":
      guard let hinge = XCUIDevice.shared.hinge else { return .failure(RunnerError("this simulator doesn't fold")) }
      guard let radians = Double(argument ?? "") else { return .failure(RunnerError("hinge takes an angle in radians")) }
      hinge.angle = CGFloat(radians)
      return .success(status())
    case "status":
      return .success(status())
    default:
      return .failure(RunnerError("unknown command \(command)"))
    }
  }

  func testServe() throws {
    continueAfterFailure = true
    disableQuiescenceWaits()
    try FileManager.default.createDirectory(atPath: directory, withIntermediateDirectories: true)
    let cmdPath = "\(directory)/cmd"
    var lastSeq = (try? String(contentsOfFile: cmdPath, encoding: .utf8))?.split(separator: " ").first.map(String.init)
    ack("ready \(status())")

    var lastCommandAt = Date()
    while Date().timeIntervalSince(lastCommandAt) < idleLimit {
      Thread.sleep(forTimeInterval: 0.1)
      guard let text = try? String(contentsOfFile: cmdPath, encoding: .utf8) else { continue }
      let parts = text.trimmingCharacters(in: .whitespacesAndNewlines).split(separator: " ").map(String.init)
      guard parts.count >= 2, parts[0] != lastSeq else { continue }
      let seq = parts[0]
      lastSeq = seq
      lastCommandAt = Date()

      if parts[1] == "quit" {
        ack("done \(seq) quit")
        return
      }
      switch run(parts[1], parts.count > 2 ? parts[2] : nil) {
      case .success(let result): ack("done \(seq) \(result)")
      case .failure(let error): ack("error \(seq) \(error)")
      }
    }
    ack("exit idle")
  }
}

struct RunnerError: Error, CustomStringConvertible {
  let description: String
  init(_ description: String) { self.description = description }
}
