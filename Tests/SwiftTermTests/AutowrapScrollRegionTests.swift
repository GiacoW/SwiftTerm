#if os(macOS)
import Foundation
import Testing

@testable import SwiftTerm

/// Autowrap must follow xterm: the scroll region only scrolls when the cursor is
/// ON its bottom margin. A cursor below the region (a prompt kept in reserved
/// rows) just moves down; on the last screen row it stays put.
final class AutowrapScrollRegionTests {
    private func terminal() -> Terminal {
        let h = HeadlessTerminal (queue: SwiftTermTests.queue, options: TerminalOptions(cols: 10, rows: 8, scrollback: 10)) { _ in }
        return h.terminal!
    }
    private func row(_ t: Terminal, _ y: Int) -> String {
        t.getLine(row: y)?.translateToString(trimRight: true) ?? ""
    }

    @Test func wrapBelowRegionDoesNotScrollRegion() {
        for filler in ["a", "è"] {
            let t = terminal()
            for n in 1...5 { t.feed(text: "o\(n)\r\n") }
            t.feed(text: "\u{1B}[1;5r\u{1B}[7;1H")      // region rows 1-5, cursor on row 7
            t.feed(text: String(repeating: filler, count: 10) + "X")
            #expect(row(t, 4) == "o5")                    // output untouched
            #expect(row(t, 6) == String(repeating: filler, count: 10))
            #expect(row(t, 7) == "X")
        }
    }

    @Test func wrapOnBottomMarginStillScrolls() {
        let t = terminal()
        for n in 1...5 { t.feed(text: "o\(n)\r\n") }
        t.feed(text: "\u{1B}[1;5r\u{1B}[5;1H" + String(repeating: "a", count: 10) + "X")
        #expect(row(t, 3) == "aaaaaaaaaa")
        #expect(row(t, 4) == "X")
    }

    @Test func wrapOnLastRowBelowRegionStaysOnLastRow() {
        let t = terminal()
        for n in 1...5 { t.feed(text: "o\(n)\r\n") }
        t.feed(text: "\u{1B}[1;5r\u{1B}[8;1H" + String(repeating: "c", count: 10) + "Z")
        #expect(row(t, 4) == "o5")
        #expect(row(t, 7).hasPrefix("Z"))
    }
}
#endif
