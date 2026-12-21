import Foundation

extension StringProtocol {
    var lines: [SubSequence] {
        self.split(whereSeparator: \.isNewline)
    }
}

extension Dictionary {
    func containsKey(_ key: Key) -> Bool {
        self[key] != nil
    }
}

extension Set {
    func forceIndex(_ index: Int) -> Element {
        self[self.index(self.startIndex, offsetBy: index)]
    }
}

enum RecurseStatus {
    case Continue
    case Break
}

enum Direction {
    case Right // +x
    case Left  // -x
    case Down  // +y
    case Up    // -y

    var opposite: Self {
        switch self {
        case .Right: .Left
        case .Left:  .Right
        case .Down:  .Up
        case .Up:    .Down
        }
    }
}

struct Point2D: Hashable {
    var x: Int = 0
    var y: Int = 0

    func advanced(direction: Direction) -> Point2D {
        var result = self
        switch direction {
            case .Right: result.x += 1
            case .Left:  result.x -= 1
            case .Down:  result.y += 1
            case .Up:    result.y -= 1
        }
        return result
    }
}

class Node {
    var id: Int
    var connections = Set<Int>()
    var position: Point2D?
    var directions = [Direction: Int]()

    var isCorner: Bool {
        connections.count == 2
    }

    var isSide: Bool {
        connections.count == 3
    }

    var hasPosition: Bool {
        position != nil
    }

    var hasDirections: Bool {
        !directions.isEmpty
    }

    init(_ id: Int) {
        self.id = id
    }
}

// A square.
class Grid {
    var nodes = [Int: Node]()

    var length: Int {
        Int(Double(nodes.count).squareRoot())
    }
     
    init(_ input: String) {
        parse(input)
    }

    subscript(_ nodeId: Int) -> Node {
        self.get(nodeId)
    }

    func get(_ nodeId: Int) -> Node {
        nodes[nodeId]!
    }

    func getOrCreate(_ nodeId: Int) -> Node {
        if let node = nodes[nodeId] {
            return node
        }
        let node = Node(nodeId)
        nodes[nodeId] = node
        return node
    }

    func parse(_ input: String) {
        for line in input.lines {
            let components = line.split(separator: "-")
            let mainNode = Int(components[0])!
            let connections: [Int] = components[1].split(separator: ",").map({ Int($0)! })
            getOrCreate(mainNode).connections.formUnion(connections) 
            for connection in connections {
                getOrCreate(connection).connections.insert(mainNode) 
            }
        }
    }

    func findAnyCorner() -> Int {
        nodes.values.filter(\.isCorner).randomElement()!.id
    }

    func findCenter() -> Int {
        var currentNode = findAnyCorner()
        var visitedNodes = Set<Int>()
        for _ in 0..<(length/2) {
            let newConnections = get(currentNode).connections
                .filter({ !visitedNodes.contains($0) })
            assert(newConnections.count == 2, "Count = \(newConnections.count)")
            visitedNodes.formUnion(newConnections)
            let nextConnections1 = get(newConnections.forceIndex(0)).connections
            let nextConnections2 = get(newConnections.forceIndex(1)).connections
            currentNode = nextConnections1.intersection(nextConnections2)
                .filter({ $0 != currentNode })
                .first!
        }
        return currentNode
    }

    func hasNoMutualConnections(_ nodeA: Int, _ nodeB: Int, excluding exceptions: Set<Int> = []) -> Bool {
        get(nodeA).connections.intersection(get(nodeB).connections) == exceptions
    }

    func stepStraight(from currentId: Int, withRespectTo previousId: Int) -> Int? {
        get(currentId).connections
            .filter({ hasNoMutualConnections($0, previousId, excluding: [currentId]) })
            .first
    }

    func getOppositeNode(of target: Int, relativeTo pivot: Int) -> Int? {
        // Essentially, step backwards.
        stepStraight(from: target, withRespectTo: pivot)
    }

    func repeatUntilEdge(previous: Int, current: Int, _ action: (Int, Int, Int) -> RecurseStatus) {
        guard let next = stepStraight(from: current, withRespectTo: previous) else { return }
        let recurseStatus = action(previous, current, next)
        if recurseStatus == .Break {
            return
        }
        repeatUntilEdge(previous: current, current: next, action)
    }

    func raycast(from start: Int, towards connection: Int) -> [Int] {
        var path: [Int] = [connection]
        repeatUntilEdge(previous: start, current: connection) { _, _, next in
            path.append(next)
            return .Continue
        }
        return path
    }

    func raycastPositions(from origin: Int) {
        assert(get(origin).hasPosition && get(origin).hasDirections)

        for (direction, connection) in get(origin).directions {
            get(connection).position = get(origin).position!.advanced(direction: direction)
            repeatUntilEdge(previous: origin, current: connection) { _, current, next in
                get(next).position = get(current).position!.advanced(direction: direction)
                return .Continue
            }
        }
    }

    func orientate(_ target: Int, reference: Int) {
        let xDifference = get(target).position!.x - get(reference).position!.x
        let yDifference = get(target).position!.y - get(reference).position!.y
        var rays = get(target).connections.map({ raycast(from: target, towards: $0) })
        for connection in get(reference).connections {
            repeatUntilEdge(previous: reference, current: connection) { _, current, _ in
                guard let ray = rays.first(where: { $0.contains(current) }) else { return .Continue }
                let offset = ray.firstIndex(of: current)! + 1
                let direction: Direction = if offset == abs(xDifference) {
                    (xDifference > 0) ? .Left : .Right
                } else /* offset == abs(yDifference) */ {
                    (yDifference > 0) ? .Up : .Down
                }
                let leadingConnection = ray.first!
                let oppositeConnection = getOppositeNode(of: leadingConnection, relativeTo: target)
                get(target).directions[direction] = leadingConnection
                get(target).directions[direction.opposite] = oppositeConnection
                rays.remove(at: rays.firstIndex(of: ray)!)
                return .Break
            }
        }
    }

    func findPosition(_ target: Int, reference: Int) {
        raycastPositions(from: reference)

        var intersections = Set<Point2D>()
        for connection in get(target).connections {
            repeatUntilEdge(previous: target, current: connection) { _, _, next in
                guard get(next).hasPosition else { return .Continue }
                intersections.insert(get(next).position!)
                return .Break
            }
        }

        get(target).position = Point2D(
            x: intersections.filter({ $0.x != get(reference).position!.x }).first!.x,
            y: intersections.filter({ $0.y != get(reference).position!.y }).first!.y )
    }
}

@main
class Day6 {
    static func main() {
        let fileContents: String
        do {
            fileContents = try String(contentsOfFile: "./input", encoding: .utf8)
        } catch {
            print("Failed to read input file: \(error)")
            return
        }

        let grid = Grid(fileContents)

        print("-- Part 1")
        let center = grid.findCenter()
        print("Node at centre of grid: \(center)")

        print()

        print("-- Part 2")
        grid[1].position = Point2D(x: 47, y: 30)
        grid[2].position = Point2D(x: 29, y: 59)
        grid[3].position = Point2D(x: 56, y: 35)
        grid.orientate(1, reference: 2)
        grid.findPosition(2026, reference: 1)
        print("Position of 2026: \(grid[2026].position!)")
    }
}
