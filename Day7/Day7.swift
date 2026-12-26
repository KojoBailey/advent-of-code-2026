import Foundation

extension StringProtocol {
    var lines: [SubSequence] {
        self.split(whereSeparator: \.isNewline)
    }

    var words: [SubSequence] {
        self.split(whereSeparator: \.isWhitespace)
    }
}

struct Instruction {
    enum Position {
        case Direct(x: Int, y: Int)
        case Relative(refPoint: String, xDiff: Int, yDiff: Int)
        case Between(pointA: String, pointB: String)
    }

    let id: String
    let position: Position
}

func parseInstructions(_ fileInput: String) -> [String: Instruction] {
    var instructionById = [String: Instruction]()

    for line in fileInput.lines {
        let words = line.words

        let id = String(words[0])

        let position: Instruction.Position = {
            if words[2] == "at" {
                let coordinates = words[3].split(separator: ",").map({ Int($0)! })
                return .Direct(
                    x: coordinates[0],
                    y: coordinates[1],
                )
            } else if words[2] == "between" {
                return .Between(
                    pointA: String(words[3]),
                    pointB: String(words[5]),
                )
            } else if words[3] == "from" {
                let coordinates = words[2].split(separator: ",").map({ Int($0)! })
                return .Relative(
                    refPoint: String(words[4]),
                    xDiff: coordinates[0],
                    yDiff: coordinates[1],
                )
            }
            fatalError("unreachable")
        }()

        instructionById[id] = Instruction(id: id, position: position)
    }

    return instructionById
}

@main
class Day7 {
    static func main() {
        let fileContents: String
        do {
            fileContents = try String(contentsOfFile: "./input", encoding: .utf8)
        } catch {
            print("Failed to read input file: \(error)")
            return
        }

        let instructionById: [String: Instruction] = parseInstructions(fileContents)
    }
}
