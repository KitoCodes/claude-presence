// Run with: ./build.sh test
import Foundation

var failures = 0
@MainActor func check(_ name: String, _ passed: Bool) {
    print(passed ? "ok    \(name)" : "FAIL  \(name)")
    if !passed { failures += 1 }
}

let scratch = URL(fileURLWithPath: "/tmp/cp-\(ProcessInfo.processInfo.processIdentifier)")
@MainActor func newFolder(_ name: String) -> URL {
    let folder = scratch.appendingPathComponent(name)
    try! FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    return folder
}
let myID = "123456789012345678"

if CommandLine.arguments.count > 1 {
    await tryTheApp(CommandLine.arguments[1])
} else {
    whatClaudeIsDoing()
    messages()
    cardsAndSettings()
    await conversations()
    await keepingInStep()
    words()
}
try? FileManager.default.removeItem(at: scratch)
print(failures == 0 ? "All good" : "\(failures) failed")
exit(failures == 0 ? 0 : 1)
