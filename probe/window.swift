// A window for the move tests. Usage: window <seconds> [panel]
// "panel" makes a floating panel, which tiling window managers leave alone.
// "fixed" makes an ordinary window that cannot be resized. "slow" adds 12 ms of work to each move.
// "min" makes it refuse to get narrower than 1000 points.
// "tabs" opens, changes and closes a tab.
// It prints each position that the app itself is told about.
import AppKit
final class Delegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    let panel = CommandLine.arguments.contains("panel")
    var window: NSWindow!
    var moves = 0
    func applicationDidFinishLaunching(_ n: Notification) {
        let frame = NSRect(x: 500, y: 400, width: 320, height: 200)
        if panel {
            let p = NSPanel(contentRect: frame, styleMask: [.titled, .nonactivatingPanel, .utilityWindow, .resizable], backing: .buffered, defer: false)
            p.hidesOnDeactivate = false
            p.level = .floating
            window = p
        } else {
            window = NSWindow(contentRect: frame, styleMask: CommandLine.arguments.contains("fixed") ? [.titled, .closable] : [.titled, .closable, .resizable], backing: .buffered, defer: false)
        }
        if CommandLine.arguments.contains("min") { window.minSize = NSSize(width: 1000, height: 300) }
        window.title = "Wiblood test window"
        window.delegate = self
        if CommandLine.arguments.contains("tabs") {
            // At 5 s a second tab, at 8 s back to the first, at 11 s the second closes.
            let two = NSWindow(contentRect: frame, styleMask: window.styleMask, backing: .buffered, defer: false)
            two.isReleasedWhenClosed = false
            two.title = "Second tab"
            DispatchQueue.main.asyncAfter(deadline: .now() + 5) { self.window.addTabbedWindow(two, ordered: .above); two.makeKeyAndOrderFront(nil) }
            DispatchQueue.main.asyncAfter(deadline: .now() + 8) { self.window.makeKeyAndOrderFront(nil) }
            DispatchQueue.main.asyncAfter(deadline: .now() + 11) { two.close() }
        }
        window.orderFrontRegardless()
        DispatchQueue.main.asyncAfter(deadline: .now() + (Double(CommandLine.arguments.dropFirst().first ?? "") ?? 25)) {
            print("the app was told of \(self.moves) moves; its own frame at the end: \(self.window.frame)")
            exit(0)
        }
    }
    func windowDidMove(_ n: Notification) {
        moves += 1
        if CommandLine.arguments.contains("slow") { usleep(12000) }
    }
}
let app = NSApplication.shared
let delegate = Delegate()
app.delegate = delegate
app.setActivationPolicy(CommandLine.arguments.contains("panel") ? .accessory : .regular)
app.run()
