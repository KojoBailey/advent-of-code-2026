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

struct Point2D: Hashable {
    var x: Int = 0
    var y: Int = 0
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

class Node {
    var id: Int
    var connections = Set<Int>()
    var position: Point2D?
    var directions: [Direction: Int]?

    var isCorner: Bool {
        connections.count == 2
    }

    var isSide: Bool {
        connections.count == 3
    }

    var hasPosition: Bool {
        position != nil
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

    func getOrCreate(_ nodeId: Int) -> Node {
        if let node = nodes[nodeId] {
            return node
        }
        let node = Node(nodeId)
        nodes[nodeId] = node
        return node
    }

    func parse(_ input: String) {
        let lines = input.lines
        for line in lines {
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
            let newConnections = Array<Int>(nodes[currentNode]!.connections
                .filter({ !visitedNodes.contains($0) }))
            assert(newConnections.count == 2, "Count = \(newConnections.count)")
            visitedNodes.formUnion(newConnections)
            let nextConnections1 = nodes[newConnections[0]]!.connections
            let nextConnections2 = nodes[newConnections[1]]!.connections
            currentNode = nextConnections1.intersection(nextConnections2)
                .filter({ $0 != currentNode })
                .first! // There should only be one element.
        }

        return currentNode
    }

    func hasNoMutualConnections(_ idA: Int, _ idB: Int, excluding exceptions: Set<Int> = []) -> Bool {
        let nodeA: Node = nodes[idA]!
        let nodeB: Node = nodes[idB]!
        return nodeA.connections.intersection(nodeB.connections) == exceptions
    }

    func getOppositeNode(of target: Int, relativeTo pivot: Int) -> Int? {
        nodes[pivot]!.connections
            .filter({ hasNoMutualConnections($0, target, excluding: [pivot]) })
            .first
    }

    func travelStraightOnce(from currentId: Int, withRespectTo previousId: Int) -> Int? {
        nodes[currentId]!.connections
            .filter({ hasNoMutualConnections($0, previousId, excluding: [currentId]) })
            .first
    }

    func raycast(from start: Int, towards next: Int) -> [Int] {
        var path: [Int] = [next]

        var previous = start
        var current = next
        while true {
            let next: Int? = travelStraightOnce(from: current, withRespectTo: previous)
            if next == nil {
                return path
            }
            previous = current
            current = next!
            path.append(current)
        }

        return path
    }

    func raycastPositions(from origin: Int) {
        let originNode = nodes[origin]!
        assert(originNode.hasPosition)
        assert(originNode.directions != nil)

        for (direction, connection) in originNode.directions! {
            var previous = origin
            var current = connection
            var currentPosition = originNode.position!
            switch direction {
            case .Right: currentPosition.x += 1
            case .Left:  currentPosition.x -= 1
            case .Down:  currentPosition.y += 1
            case .Up:    currentPosition.y -= 1
            }
            while true {
                switch direction {
                case .Right: currentPosition.x += 1
                case .Left:  currentPosition.x -= 1
                case .Down:  currentPosition.y += 1
                case .Up:    currentPosition.y -= 1
                }
                let next: Int? = travelStraightOnce(from: current, withRespectTo: previous)
                if next == nil {
                    break
                }
                nodes[next!]!.position = currentPosition
                previous = current
                current = next!
            }
        }
    }

    func orientate(_ target: Int, reference: Int) {
        let origin = nodes[target]!
        let referenceNode = nodes[reference]!
        origin.directions = [:]
        let xDifference = origin.position!.x - referenceNode.position!.x
        let yDifference = origin.position!.y - referenceNode.position!.y

        var rays = Set<[Int: Int]>()
        for connection in origin.connections {
            let ray = raycast(from: target, towards: connection)
            var map = [Int: Int]()
            var distance = 1
            for node in ray {
                map[node] = distance
                distance += 1
            }
            rays.insert(map)
        }

        for connection in referenceNode.connections {
            var previous = referenceNode.id
            var current = connection
            scanForIntersection: while true {
                let next: Int? = travelStraightOnce(from: current, withRespectTo: previous)
                let didHitEdge = (next == nil)
                if didHitEdge {
                    break
                }
                previous = current
                current = next!
                
                for ray in rays {
                    if !ray.containsKey(current) {
                        continue
                    }
                    let offset = ray[current]!
                    let direction: Direction = if offset == abs(xDifference) {
                        (xDifference > 0) ? .Left : .Right
                    } else /* offset == abs(yDifference) */ {
                        (yDifference > 0) ? .Up : .Down
                    }
                    let leadingConnection = ray.first(where: { $0.value == 1 })!.key
                    origin.directions![direction] = leadingConnection
                    origin.directions![direction.opposite] = getOppositeNode(of: leadingConnection, relativeTo: origin.id)
                    rays.remove(ray)
                    break scanForIntersection
                }
            }
        }
    }

    func findPosition(_ target: Int, reference: Int) {
        let targetNode: Node = nodes[target]!
        let referenceNode: Node = nodes[reference]!

        raycastPositions(from: reference)

        var intersections = Set<Point2D>()
        for connection in targetNode.connections {
            var previous = target
            var current = connection
            scanForIntersection: while true {
                let next: Int? = travelStraightOnce(from: current, withRespectTo: previous)
                let didHitEdge = (next == nil)
                if didHitEdge {
                    break
                }
                previous = current
                current = next!

                let currentNode = nodes[current]!
                if currentNode.hasPosition {
                    intersections.insert(currentNode.position!)
                    break scanForIntersection
                }
            }
        }

        targetNode.position = Point2D()
        targetNode.position!.x = intersections.filter({ $0.x != referenceNode.position!.x }).first!.x
        targetNode.position!.y = intersections.filter({ $0.y != referenceNode.position!.y }).first!.y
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
        grid.nodes[1]!.position = Point2D(x: 47, y: 30)
        grid.nodes[2]!.position = Point2D(x: 29, y: 59)
        grid.nodes[3]!.position = Point2D(x: 56, y: 35)
        grid.orientate(1, reference: 2)
        grid.findPosition(2026, reference: 1)
        print("Position of 2026: \(grid.nodes[2026]!.position!)")
    }
}
