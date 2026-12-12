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

enum Button: Hashable {
    case Append(Int)
    case Multiply(Int)
    case Divide(Int)
    case Replace(from: Int, to: Int)
    case Octal
    case Backspace
}

func parseButton(_ text: some StringProtocol) -> Button {
    let arr = Array(text)
    return switch text {
    case let s where s.hasPrefix("*"):
        .Multiply(Int(s.dropFirst())!)
    case let s where s.hasPrefix("/"):
        .Divide(Int(s.dropFirst())!)
    case let s where Int(s) != nil:
        .Append(Int(s)!)
    case let s where s.dropFirst().hasPrefix("->"):
        .Replace(from: Int(String(arr[0]))!, to: Int(String(arr[3]))!)
    case "oct":
        .Octal
    case "bksp":
        .Backspace
    default: fatalError("unreachable")
    }
}

func parseButtons(_ text: String) -> Set<Button> {
    Set(text.split(separator: " ").map { parseButton($0.dropFirst().dropLast()) })
}

func executeInstruction(_ button: Button, input: Int) -> Int {
    switch button {
    case .Append(let x):
        if input == 0 { x } else { Int("\(input)\(x)")! }
    case .Multiply(let x):
        input * x
    case .Divide(let x):
        input / x
    case .Replace(from: let from, to: let to):
        Int(String(input).replacingOccurrences(of: String(from), with: String(to)))!
    case .Octal:
        Int(String(input, radix: 8))!
    case .Backspace:
        if input < 10 { 0 } else { Int(String(input).dropLast())! }
    }
}

func executeInstructions(_ buttons: [Button]) -> Int {
    buttons.reduce(0) { result, button in
        executeInstruction(button, input: result)
    }
}

func permutate(_ buttons: Set<Button>, maxDepth: Int) -> Set<Int> {
    var inputs: Set<Int> = [0]
    return (1...maxDepth).reduce(into: Set<Int>()) { result, _ in
        var newInputs = Set<Int>()
        for button in buttons {
            for input in inputs {
                let newInput = executeInstruction(button, input: input)
                if newInput <= 9999 {
                    newInputs.insert(newInput)
                }
            }
        }
        result.formUnion(newInputs)
        inputs = newInputs
    }
}

let testInputs: [(String, Button, Button)] = [
    ("6",    .Append(6), parseButton("6")),
    ("9",    .Append(9), parseButton("9")),
    ("*9",   .Multiply(9), parseButton("*9")),
    ("/2",   .Divide(2), parseButton("/2")),
    ("0->5", .Replace(from: 0, to: 5), parseButton("0->5")),
    ("oct",  .Octal, parseButton("oct")),
    ("bksp", .Backspace, parseButton("bksp")),
]

let testInputs2: [(String, Int, Int)] = [
    ("0 [9]", 9, executeInstruction(.Append(9), input: 0)),
    ("5 [9]", 59, executeInstruction(.Append(9), input: 5)),
    ("0 [*9]", 0, executeInstruction(.Multiply(9), input: 0)),
    ("5 [*9]", 45, executeInstruction(.Multiply(9), input: 5)),
    ("0 [/9]", 0, executeInstruction(.Divide(9), input: 0)),
    ("45 [/9]", 5, executeInstruction(.Divide(9), input: 45)),
    ("101 [1->8]", 808, executeInstruction(.Replace(from: 1, to: 8), input: 101)),
    ("123 [oct]", 173, executeInstruction(.Octal, input: 123)),
    ("123 [bksp]", 12, executeInstruction(.Backspace, input: 123)),
    ("1 [bksp]", 0, executeInstruction(.Backspace, input: 1)),
]

let testInputs3: [(String, Int, Int)] = [
    ("[9] [*9] [/2]", 40, executeInstructions([.Append(9), .Multiply(9), .Divide(2)])),
    ("[9] [*9] [oct]", 121, executeInstructions([.Append(9), .Multiply(9), .Octal])),
    ("[9] [*9] [bksp]", 8, executeInstructions([.Append(9), .Multiply(9), .Backspace])),
]

@main
struct Day5 {
    static func main() {
        var passedTestCount = 0
        for (testName, expectedResult, actualResult) in testInputs {
            let didTestPass: Bool = test(
                name: testName,
                expectedResult: expectedResult,
                actualResult: actualResult,
            )
            if didTestPass {
                passedTestCount += 1
            }
        }
        for (testName, expectedResult, actualResult) in testInputs2 {
            let didTestPass: Bool = test(
                name: testName,
                expectedResult: expectedResult,
                actualResult: actualResult,
            )
            if didTestPass {
                passedTestCount += 1
            }
        }
        for (testName, expectedResult, actualResult) in testInputs3 {
            let didTestPass: Bool = test(
                name: testName,
                expectedResult: expectedResult,
                actualResult: actualResult,
            )
            if didTestPass {
                passedTestCount += 1
            }
        }
        let testCount = testInputs.count + testInputs2.count + testInputs3.count
        print("Total tests passed: \(passedTestCount)/\(testCount)")

        let fileContents: String
        do {
            fileContents = try String(contentsOfFile: "./input", encoding: .utf8)
        } catch {
            print("Failed to read input file: \(error)")
            return
        }

        let buttonsText = fileContents.trimmingCharacters(in: .whitespacesAndNewlines)
        let buttons = parseButtons(buttonsText)

        print("-- Part 1")
        print(permutate(buttons, maxDepth: 3).reduce(0, +))

        print()

        print("-- Part 2")
        var previousSum = 0
        for maxDepth in 1... {
            let sum = permutate(buttons, maxDepth: maxDepth).reduce(0, +)
            if sum == previousSum {
                print("Stopped finding new branches after depth \(maxDepth - 1).")
                print("Sum of possible numbers = \(sum)")
                break
            }
            previousSum = sum
        }
    }
}
