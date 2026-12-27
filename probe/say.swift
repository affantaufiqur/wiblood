// Sends commands to a Wiblood that runs with `-debug 1`: a shortcut number, or "dump".
// "0.5" waits half a second. See `debug.blood` for the rest.
import Foundation
for c in CommandLine.arguments.dropFirst() {
    if let s = Double(c), c.contains(".") { Thread.sleep(forTimeInterval: s); continue }
    DistributedNotificationCenter.default().postNotificationName(.init("dev.wiblood.command"), object: c, userInfo: nil, deliverImmediately: true)
}
Thread.sleep(forTimeInterval: 0.1)
