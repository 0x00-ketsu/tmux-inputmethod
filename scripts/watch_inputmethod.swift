import Carbon
import Foundation

let length = max(1, Int(CommandLine.arguments.dropFirst().first ?? "16") ?? 16)
var previous = ""

func publish() {
    guard let source = TISCopyCurrentKeyboardInputSource()?.takeRetainedValue(),
          let raw = TISGetInputSourceProperty(source, kTISPropertyInputSourceID) else { return }
    let identifier = Unmanaged<CFString>.fromOpaque(raw).takeUnretainedValue() as String
    let name = String((identifier.split(separator: ".").last ?? Substring(identifier)).prefix(length))
    guard !name.isEmpty, name != previous else { return }
    previous = name
    print(name.padding(toLength: length, withPad: " ", startingAt: 0))
    fflush(stdout)
}

DistributedNotificationCenter.default().addObserver(
    forName: NSNotification.Name(kTISNotifySelectedKeyboardInputSourceChanged as String),
    object: nil, queue: .main
) { _ in publish() }
publish()
RunLoop.main.run()
