// Prints where the window server has the test windows, front first. With "all": every ordinary window.
import CoreGraphics
let all = CommandLine.arguments.contains("all")
for w in CGWindowListCopyWindowInfo([.optionAll, .excludeDesktopElements], 0) as! [[String: Any]] {
    let name = w["kCGWindowOwnerName"] as? String ?? "", b = w["kCGWindowBounds"] as! [String: Double]
    if (all ? (w["kCGWindowLayer"] as! Int == 0 && b["Width"]! > 60) : name == "test-window" || name == "Wiblood"), w["kCGWindowIsOnscreen"] != nil {
        print("  \(w["kCGWindowNumber"]!) \(name) \(b["X"]!),\(b["Y"]!) \(b["Width"]!)x\(b["Height"]!)")
    }
}
