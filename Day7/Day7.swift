import Foundation

extension String: @retroactive Error {}

extension StringProtocol {
    var lines: [SubSequence] {
        self.split(whereSeparator: \.isNewline)
    }

    var words: [SubSequence] {
        self.split(whereSeparator: \.isWhitespace)
    }
}

struct Vec2: Equatable, AdditiveArithmetic {
    var x, y: Int

    static var zero: Vec2 { Vec2(x: 0, y: 0) }

    static func + (lhs: Self, rhs: Self) -> Self {
        Self(x: lhs.x + rhs.x, y: lhs.y + rhs.y)
    }

    static func - (lhs: Self, rhs: Self) -> Self {
        Self(x: lhs.x - rhs.x, y: lhs.y - rhs.y)
    }

    static func / (lhs: Self, rhs: Int) -> Self {
        Self(x: lhs.x / rhs, y: lhs.y / rhs)
    }
}

struct Instruction {
    enum Position {
        case Direct(point: Vec2)
        case Relative(refId: String, pointDiff: Vec2)
        case Between(pointAId: String, pointBId: String)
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
                return .Direct(point: Vec2(
                    x: coordinates[0],
                    y: coordinates[1],
                ))
            } else if words[2] == "between" {
                return .Between(
                    pointAId: String(words[3]),
                    pointBId: String(words[5]),
                )
            } else if words[3] == "from" {
                let coordinates = words[2].split(separator: ",").map({ Int($0)! })
                return .Relative(
                    refId: String(words[4]),
                    pointDiff: Vec2(
                        x: coordinates[0],
                        y: coordinates[1],
                    )
                )
            }
            fatalError("unreachable")
        }()

        instructionById[id] = Instruction(id: id, position: position)
    }

    return instructionById
}

func evaluateInstruction(
    _ instruction: Instruction,
    instructionById: [String: Instruction]
) throws -> Vec2 {
    return switch instruction.position {
    case .Direct(let point):
        point
    case .Relative(let refId, let pointDiff):
        try {
            let refInstruction: Optional<Instruction> = instructionById[refId]
            guard refInstruction != nil else {
                throw "Referenced instruction \(refId) does not exist."
            }
            let refPoint = try evaluateInstruction(refInstruction!, instructionById: instructionById)
            return refPoint + pointDiff
        }()
    case .Between(let pointAId, let pointBId):
        try {
            let instructionA: Optional<Instruction> = instructionById[pointAId]
            let instructionB: Optional<Instruction> = instructionById[pointBId]
            guard instructionA != nil else {
                throw "Referenced instruction \(pointAId) does not exist."
            }
            guard instructionB != nil else {
                throw "Referenced instruction \(pointBId) does not exist."
            }
            let pointA = try evaluateInstruction(instructionA!, instructionById: instructionById)
            let pointB = try evaluateInstruction(instructionB!, instructionById: instructionById)
            return pointA + ((pointB - pointA) / 2)
        }()
    }
}

func locateShovel(instructionById: [String: Instruction]) throws -> Vec2 {
    try evaluateInstruction(instructionById["SHOVEL"]!, instructionById: instructionById)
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

        print("-- Part 1")
        let shovelLocation: Vec2
        do {
            shovelLocation = try locateShovel(instructionById: instructionById)
        } catch {
            print("Error: \(error)")
            return
        }
        print("Shovel is located at: \(shovelLocation.x),\(shovelLocation.y)")
        print("\t(x: \(shovelLocation.x), y: \(shovelLocation.y))")
    }
}
