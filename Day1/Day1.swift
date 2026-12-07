import Foundation

extension [Int] {
    var product: Int {
        self.reduce(1, *)
    }
}

extension String {
    var lines: [Substring] {
        self.split(whereSeparator: \.isNewline)
    }
}

extension Sequence where Element: Hashable {
    func countRepetitions() -> [Element: Int] {
        var counts = [Element: Int]()
        for item in self {
            counts[item, default: 0] += 1
        }
        return counts
    }
}

extension [Int: Int] {
    var maxKeyByValue: Int {
        self.max(by: { $1.value > $0.value })!.key
    }

    var minKeyByValue: Int {
        self.min(by: { $1.value > $0.value })!.key
    }
}

func printListItem(index: Int, _ content: String) {
    print("\t\(index + 1). \(content)")
}

@main
struct Day1 {
    static func main() {
        let fileContents: String
        do {
            fileContents = try String(contentsOfFile: "input", encoding: .utf8)
        } catch {
            print("Failed to read input file: \(error)")
            return
        }

        let containerIds: [Int] = fileContents.lines.map({ Int($0)! })
        var idCounts: [Int: Int] = containerIds.countRepetitions()

        // Part 1
        var mostCommon3Ids = [Int]()
        print("3 most common IDs:")
        for idx in 0..<3 {
            let mostCommonId = idCounts.maxKeyByValue
            mostCommon3Ids.append(mostCommonId)
            printListItem(index: idx, "\(mostCommonId) (\(idCounts[mostCommonId]!))")
            idCounts.removeValue(forKey: mostCommonId)
        }
        print("Product of 3 most common: \(mostCommon3Ids.product)")

        print()
        
        // Part 2
        var leastCommon3Ids = [Int]()
        print("3 least common IDs:")
        for idx in 0..<3 {
            let leastCommonId = idCounts.minKeyByValue
            leastCommon3Ids.append(leastCommonId)
            printListItem(index: idx, "\(leastCommonId) (\(idCounts[leastCommonId]!))")
            idCounts.removeValue(forKey: leastCommonId)
        }
        print("Product of 3 least common: \(leastCommon3Ids.product)")
    }
}
