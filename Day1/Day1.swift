import Foundation

@main
struct Day1 {
    static func main() {
        do {
            let contents = try String(contentsOfFile: "input", encoding: .utf8)
            let lines = contents.split(whereSeparator: \.isNewline)
            let numbers = lines.map({ Int($0)! })
            
            var tracker = [Int: Int]()

            for number in numbers {
                tracker[number, default: 0] += 1
            }

            var mostCommonIds: (Int, Int, Int) = (0, 0, 0)
            var buffer: Int = 0
            for (key, value) in tracker {
                if value > buffer {
                    mostCommonIds.0 = key
                    buffer = value
                }
            }
            buffer = 0
            for (key, value) in tracker {
                if key == mostCommonIds.0 { continue }
                if value > buffer {
                    mostCommonIds.1 = key
                    buffer = value
                }
            }
            buffer = 0
            for (key, value) in tracker {
                if [mostCommonIds.0, mostCommonIds.1].contains(key) { continue }
                if value > buffer {
                    mostCommonIds.2 = key
                    buffer = value
                }
            }

            print("#1 most common: \(mostCommonIds.0)")
            print("#2 most common: \(mostCommonIds.1)")
            print("#3 most common: \(mostCommonIds.2)")

            print("Product = \(mostCommonIds.0 * mostCommonIds.1 * mostCommonIds.2)")
        } catch {
            print("Failed to read input file: \(error)")
        }
    }
}
