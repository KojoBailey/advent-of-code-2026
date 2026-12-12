import Foundation

func test<T: Equatable>(name: String, expectedResult: T, actualResult: T) -> Bool {
    let result = (expectedResult == actualResult)
    if result == true {
        print("✅ Test \(name) passed.")
    } else {
        print("❌ Test \(name) failed:\n\tExpected \(expectedResult) but got \(actualResult).")
    }
    return result
}

infix operator &&= : AssignmentPrecedence

extension Bool {
    static func &&= (lhs: inout Bool, rhs: @autoclosure () -> Bool) {
        lhs = lhs && rhs()
    }
}

extension StringProtocol {
    var lines: [SubSequence] {
        self.split(whereSeparator: \.isNewline)
    }
}

extension Sequence where Element: Numeric {
    var sum: Element {
        reduce(0, +)
    }
}

extension Sequence where Element: StringProtocol {
    var concatenated: String {
        reduce("", +)
    }
}

extension Sequence where Element: Hashable {
    var uniqueCount: Int {
        Set(self).count
    }
}

func isWildcard(_ char: Character) -> Bool { char == "?" }

func calcMinRequiredInstructions(_ barcode: some StringProtocol) -> Int {
    let barcode = Array(barcode) // For simpler indexing.

    let uniqueColorCount = barcode.filter({ !isWildcard($0) }).uniqueCount
    let isAllWildcards = (uniqueColorCount == 0)
    // Special case not worth calculating.
    if isAllWildcards {
        return 1
    }

    let barcodeLength = barcode.count

    // Minimum is assumed to be uniqueColorCount.
    // Don't bother checking for barcodeLength since it's guaranteed to be true.
    outer: for sequenceLength in uniqueColorCount..<barcodeLength {
        var areThereNoConflicts = true
        for idx in 0..<sequenceLength {
            var expectedColor = barcode[idx]
            for idx2 in stride(from: (idx + sequenceLength), to: barcodeLength, by: sequenceLength) {
                let color = barcode[idx2]
                if isWildcard(expectedColor) {
                    expectedColor = color
                }
                areThereNoConflicts &&= (isWildcard(color) || (color == expectedColor))
                if areThereNoConflicts == false {
                    continue outer
                }
            }
        }
        return sequenceLength
    }
    return barcodeLength
}

let testInputs: [(String, Int)] = [
    ("rgbrgbrgbr", 3),
    ("rgborgborgborg", 4),
    ("roygbvbgyo", 10),
    ("?rv", 2),
    ("o??v???y", 5),
    ("o?v??by", 7),
    ("??bg?v??", 4),
    ("??b?????", 1),
    ("???", 1),
    ("b??b?r", 3),
]

@main
struct Day4 {
    static func main() {
        var passedTestCount = 0
        for (barcode, expectedResult) in testInputs {
            let didTestPass: Bool = test(
                name: barcode,
                expectedResult: expectedResult,
                actualResult: calcMinRequiredInstructions(barcode),
            )
            if didTestPass {
                passedTestCount += 1
            }
        }
        print("Total tests passed: \(passedTestCount)/\(testInputs.count)")

        let fileContents: String
        do {
            fileContents = try String(contentsOfFile: "./input", encoding: .utf8)
        } catch {
            print("Failed to read input file: \(error)")
            return
        }

        print()

        print("-- Part 1")
        let barcodes = fileContents.lines
        let totalInstructionCount = barcodes.map(calcMinRequiredInstructions).sum
        print("Total number of instructions: \(totalInstructionCount)")

        print("-- Part 2")
        let bigBarcode = barcodes.concatenated
        let totalInstructionCount2 = calcMinRequiredInstructions(bigBarcode)
        print("Total number of instructions: \(totalInstructionCount2)")

        let clock = ContinuousClock()
        let repetitions = 1000
        var times = [Duration]()
        for _ in 0..<repetitions {
            let timeStart = clock.now
            _ = calcMinRequiredInstructions(bigBarcode)
            let timeElapsed = clock.now - timeStart
            times.append(timeElapsed)
        }
        let totalTime = times.reduce(.zero, +)
        let averageTimeElapsed = totalTime / repetitions
        print("Total time for \(repetitions) repetitions: \(totalTime)")
        print("Average time elapsed: \(averageTimeElapsed).")
    }
}
