#include <array>
#include <cassert>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <functional>
#include <optional>
#include <print>
#include <ranges>
#include <string_view>
#include <tuple>
#include <unordered_map>
#include <unordered_set>
#include <vector>

using Bool = bool;

using Size = std::size_t;
using Int64 = std::int64_t;

using IFstream = std::ifstream;

using Path = std::filesystem::path;

template<typename T>
using Maybe = std::optional<T>;

template<typename T>
using Vector = std::vector<T>;

template<typename T, std::size_t N>
using Array = std::array<T, N>;

template<typename ...T>
using Tuple = std::tuple<T...>;

template<typename A, typename B>
using Pair = Tuple<A, B>;

using String = std::string;
using StringView = std::string_view;

template<typename K, typename V>
using Map = std::unordered_map<K, V>;

template<typename T>
using Set = std::unordered_set<T>;

template<typename T>
struct Vec2 {
	T x;
	T y;
};

template<typename T>
struct std::formatter<Vec2<T>> : std::formatter<String> {
	auto format(const Vec2<T>& vec2, std::format_context& context) const
	{
		return std::formatter<String>::format(
			std::format("({}, {})", vec2.x, vec2.y), context);
	}
};

// Assumes that all values are unique.
template<typename Key, typename Value>
[[nodiscard]] auto flipMap(const Map<Key, Value>& map) -> Map<Value, Key>
{
	Map<Value, Key> result;
	for (const auto [key, value] : map) {
		result[value] = key;
	}
	return std::move(result);
}

using NodeId = int;

[[nodiscard]] auto loadFileContentLines(const Path& path) -> Vector<String>
{
	IFstream file{path};
	Vector<String> fileContent;
	while (true) {
		String line;
		std::getline(file, line);
		if (file.eof()) break;
		fileContent.push_back(std::move(line));
	}
	return std::move(fileContent);
}

struct Node {
	NodeId id;
	Maybe<Vec2<Size>> position;
	Set<NodeId> connections;

	auto operator==(const Node& other) const -> Bool
	{
		return (id == other.id);
	}
};

template<>
struct std::formatter<Node> : std::formatter<String> {
	auto format(const Node& node, std::format_context& context) const
	{
		String result = std::format("{}: ", node.id);
		for (auto connection : node.connections) {
			result += std::format("{}, ", connection);
		}
		result.pop_back();
		result.pop_back();
		return std::formatter<String>::format(result, context);
	}
};

[[nodiscard]] auto parseNodes(const Vector<String>& strings) -> Map<NodeId, Node>
{
	Map<NodeId, Node> result;
	for (auto string : strings) {
		int idx = 0;
		while (string[idx] != '-') {
			++idx;
		}
		const NodeId id = std::stoi(string.substr(0, idx));
		result[id].id = id;
		Node& node = result[id];
		++idx;
		while (idx < string.length()) {
			const int startIdx = idx;
			while (idx < string.length() and string[idx] != ',') {
				++idx;
			}
			const NodeId connection = std::stoi(string.substr(startIdx, idx - startIdx));
			node.connections.insert(connection);
			result[connection].id = connection;
			result[connection].connections.insert(id);
			++idx;
		}
	}
	return std::move(result);
}

enum class Direction {
	Right, // +x
	Left,  // -x
	Down,  // +y
	Up,    // -y
};

template<>
struct std::formatter<Direction> : std::formatter<String> {
	auto format(const Direction& direction, std::format_context& context) const
	{
		const auto string = std::invoke([direction] -> String {
			switch (direction) {
				using enum Direction;
			case Right: return "Right";
			case Left:  return "Left";
			case Down:  return "Down";
			case Up:    return "Up";
			}
		});
		return std::formatter<String>::format(string, context);
	}
};

[[nodiscard]] constexpr auto getOpposite(const Direction direction) -> Direction
{
	switch (direction) {
		using enum Direction;
	case Right: return Left;
	case Left:  return Right;
	case Down:  return Up;
	case Up:    return Down;
	}
}

class NodeGraph {
public:
	Map<NodeId, Node> nodes;

	NodeGraph(Map<NodeId, Node>&& nodes) : nodes{std::move(nodes)} {};

	[[nodiscard]] auto get(this auto&& self, const NodeId nodeId) -> auto&&
	{
		return self.nodes.at(nodeId);
	}

	// Does not print with correct directions.
	void printLocalGraph(const NodeId node) const
	{
		const Vector<NodeId> connections = get(node).connections | std::ranges::to<Vector>();
		const Size count = connections.size();
		assert(count < 2);

		if (count == 2) {
			std::println("{:05}--{:05}", connections[0], node);
			std::println("         |  ");
			std::println("       {:05}", connections[1]);
		} else {
			if (count == 4) {
				std::println("       {:05}       ", connections[3]);
				std::println("         |         ");
			}
			if (count >= 3) {
				std::println("{:05}--{:05}--{:05}", connections[0], node, connections[1]);
				std::println("         |         ");
				std::println("       {:05}       ", connections[2]);
			}
		}
	}

	[[nodiscard]] auto findAnyCorner() const -> NodeId
	{
		for (const auto& [_, node] : nodes) {
			if (node.connections.size() == 2) {
				return node.id;
			}
		}
		std::unreachable();
	}

	[[nodiscard]] auto calcSquareWidth() const -> Size
	{
		return std::sqrt(nodes.size());
	}

	[[nodiscard]] auto traverseDiagonally(
		const NodeId startingCorner,
		const Size steps
	) const -> NodeId
	{
		NodeId currentNode = startingCorner;
		Set<NodeId> visitedNodes;
		for (Size step = 0; step < steps; ++step) {
			const Vector<NodeId> connections = get(currentNode).connections | std::ranges::to<Vector>();
			const auto findNewConnection = [&] -> NodeId {
				for (NodeId connection : connections) {
					if (not visitedNodes.contains(connection)) {
						visitedNodes.insert(connection);
						return connection;
					}
				}
				std::unreachable();
			};
			const NodeId connection1 = findNewConnection();
			const NodeId connection2 = findNewConnection();
			for (NodeId connection : get(connection1).connections) {
				const Bool isNextDiagonal = not visitedNodes.contains(connection)
					and get(connection2).connections.contains(connection)
					and connection != currentNode;
				if (isNextDiagonal) {
					currentNode = connection;
					break;
				}
			}
		}
		return currentNode;
	}

	[[nodiscard]] auto findCenterNode() const -> NodeId
	{
		const NodeId corner = findAnyCorner();
		const Size squareWidth = calcSquareWidth();
		return traverseDiagonally(/*startingCorner=*/corner, /*steps=*/squareWidth / 2);
	}

	[[nodiscard]] auto hasMutualConnections(
		const NodeId nodeA,
		const NodeId nodeB,
		Set<NodeId> exceptions = {}
	) const -> Bool
	{
		exceptions.insert({nodeA, nodeB});
		for (const NodeId connection : get(nodeA).connections) {
			if (not exceptions.contains(connection) and nodes.at(nodeB).connections.contains(connection)) {
				return true;
			}
		}
		return false;
	}

	[[nodiscard]] auto getPerpendicularNodes(
		const NodeId previous,
		const NodeId current
	) const -> Set<NodeId>
	{
		Set<NodeId> perpendicularNodes;
		for (const NodeId connection : get(current).connections) {
			if (connection != previous and hasMutualConnections(previous, connection, {current})) {
				perpendicularNodes.insert(connection);
			}
		}
		return perpendicularNodes;
	}

	struct TraverseResult {
		Bool didHitWall;
		Vector<NodeId> visitedNodes;
	};

	[[nodiscard]] auto traverseStraight(
		const NodeId start,
		const NodeId next,
		const Size steps
	) const -> TraverseResult
	{
		Vector<NodeId> visitedNodes = {start, next};

		const Node* previousNode = &nodes.at(start);
		const Node* currentNode = &nodes.at(next);
		Bool didHitWall = false;
		for (Size step = 0; step < steps - 1; ++step) {
			const auto nextNodeId = std::invoke([&] -> Maybe<NodeId> {
				for (const NodeId connection : currentNode->connections) {
					if (not hasMutualConnections(connection, previousNode->id, {currentNode->id})) {
						return connection;
					}
				}
				return {};
			});
			if (not nextNodeId.has_value()) {
				didHitWall = true;
				break;
			}
			previousNode = currentNode;
			currentNode = &get(*nextNodeId);
			visitedNodes.push_back(currentNode->id);
		}

		return TraverseResult{
			.didHitWall = didHitWall,
			.visitedNodes = visitedNodes,
		};
	}

	[[nodiscard]] auto traverseStraight(
		const NodeId start,
		const NodeId next
	) const -> Vector<NodeId>
	{
		Vector<NodeId> visitedNodes = {start, next};

		const Node* previousNode = &nodes.at(start);
		const Node* currentNode = &nodes.at(next);
		while (true) {
			const auto nextNodeId = std::invoke([&] -> Maybe<NodeId> {
				for (const NodeId connection : currentNode->connections) {
					if (not hasMutualConnections(connection, previousNode->id, {currentNode->id})) {
						return connection;
					}
				}
				return {};
			});
			if (not nextNodeId.has_value()) {
				return visitedNodes;
			}
			previousNode = currentNode;
			currentNode = &get(*nextNodeId);
			visitedNodes.push_back(currentNode->id);
		}
	}

	// Returns the respective direction that each connection to the origin is in.
	[[nodiscard]] auto orientate(
		const NodeId origin,
		const NodeId reference
	) const -> Map<NodeId, Direction>
	{
		Map<NodeId, Direction> directions;

		const Int64 deltaX = nodes.at(reference).position->x - nodes.at(origin).position->x;
		const Int64 deltaY = nodes.at(reference).position->y - nodes.at(origin).position->y;
		const Size diffX = std::abs(deltaX);
		const Size diffY = std::abs(deltaY);
		const auto referenceXDirection = (deltaX > 0) ? Direction::Right : Direction::Left;
		const auto referenceYDirection = (deltaY > 0) ? Direction::Down : Direction::Up;

		Bool hasFoundDirections = false;
		for (const NodeId connection : nodes.at(origin).connections) {
			const TraverseResult traverseResult = traverseStraight(
				/*start=*/origin,
				/*next=*/connection,
				/*steps=*/diffX
			);
			if (traverseResult.didHitWall) {
				continue;
			}
			const Set<NodeId> perpendicularNodes = getPerpendicularNodes(
				/*previous=*/traverseResult.visitedNodes[diffX - 1],
				/*current=*/traverseResult.visitedNodes[diffX]
			);
			for (const NodeId perpendicularNode : perpendicularNodes) {
				const TraverseResult traverseResult2 = traverseStraight(
					/*start=*/traverseResult.visitedNodes[diffX],
					/*next=*/perpendicularNode,
					/*steps=*/diffY
				);
				if (traverseResult2.didHitWall) {
					continue;
				}
				if (traverseResult2.visitedNodes[diffY] == reference) {
					directions[connection] = referenceXDirection;
					for (const NodeId connection2 : get(origin).connections) {
						if (connection2 != connection
							and not hasMutualConnections(connection, connection2, /*exceptions=*/{origin}))
						{
							directions[connection2] = getOpposite(referenceXDirection);
							break;
						}
					}
					hasFoundDirections = true;
					break;
				}
			}
			if (hasFoundDirections) {
				break;
			}
		}

		hasFoundDirections = false;
		for (const NodeId connection : get(origin).connections) {
			if (directions.contains(connection)) {
				continue;
			}

			const TraverseResult traverseResult = traverseStraight(
				/*start=*/origin,
				/*next=*/connection,
				/*steps=*/diffY
			);
			if (traverseResult.didHitWall) {
				continue;
			}
			const Set<NodeId> perpendicularNodes = getPerpendicularNodes(
				/*previous=*/traverseResult.visitedNodes[diffY - 1],
				/*current=*/traverseResult.visitedNodes[diffY]
			);
			for (const NodeId perpendicularNode : perpendicularNodes) {
				const TraverseResult traverseResult2 = traverseStraight(
					/*start=*/traverseResult.visitedNodes[diffY],
					/*next=*/perpendicularNode,
					/*steps=*/diffX
				);
				if (traverseResult2.didHitWall) {
					continue;
				}
				if (traverseResult2.visitedNodes[diffX] == reference) {
					directions[connection] = referenceYDirection;
					for (const NodeId connection2 : get(origin).connections) {
						if (connection2 != connection
							and not hasMutualConnections(connection, connection2, /*exceptions=*/{origin}))
						{
							directions[connection2] = getOpposite(referenceYDirection);
							break;
						}
					}
					hasFoundDirections = true;
					break;
				}
			}
			if (hasFoundDirections) {
				break;
			}
		}

		return directions;
	}
	
	[[nodiscard]] auto searchRow(
		const NodeId target,
		const NodeId reference,
		const Map<Direction, NodeId> connections
	) const -> Maybe<Vec2<Size>>
	{
		const Vec2<Size> referencePosition = *(get(reference).position);
		Vec2<Size> position = referencePosition;
		if (connections.contains(Direction::Right)) {
			const Vector<NodeId> visitedNodes = traverseStraight(
				/*start=*/reference,
				/*next=*/connections.at(Direction::Right)
			);
			for (const NodeId node : visitedNodes) {
				if (node == target) {
					return position;
				}
				++position.x;
			}
		}
		position = referencePosition;
		if (connections.contains(Direction::Left)) {
			const Vector<NodeId> visitedNodes = traverseStraight(
				/*start=*/reference,
				/*next=*/connections.at(Direction::Left)
			);
			for (const NodeId node : visitedNodes) {
				if (node == target) {
					return position;
				}
				--position.x;
			}
		}

		return {};
	}

	[[nodiscard]] auto findPosition(
		const NodeId target,
		const NodeId reference,
		const Map<NodeId, Direction> directions
	) -> Vec2<Size>
	{
		const Map<Direction, NodeId> connectionByDirection = flipMap(directions);

		const Maybe<Vec2<Size>> searchResult = searchRow(target, reference, connectionByDirection);
		if (searchResult.has_value()) {
			return *searchResult;
		}

		NodeId newReference = reference;
		Map<Direction, NodeId> newConnectionByDirection = connectionByDirection;
		for (Size step = 1; true; ++step) {
			if (not newConnectionByDirection.contains(Direction::Down)) {
				break;
			}
			newReference = newConnectionByDirection.at(Direction::Down);
			nodes[newReference].position = nodes.at(reference).position;
			nodes[newReference].position->y += step;
			newConnectionByDirection = flipMap(orientate(newReference, 2));

			const Maybe<Vec2<Size>> searchResult2 = searchRow(target, newReference, newConnectionByDirection);
			if (searchResult2.has_value()) {
				return *searchResult2;
			}
		}
		newReference = reference;
		newConnectionByDirection = connectionByDirection;
		for (Size step = 1; true; ++step) {
			if (not newConnectionByDirection.contains(Direction::Up)) {
				break;
			}
			newReference = newConnectionByDirection.at(Direction::Up);
			nodes[newReference].position = nodes.at(reference).position;
			nodes[newReference].position->y -= step;
			newConnectionByDirection = flipMap(orientate(newReference, 2));

			const Maybe<Vec2<Size>> searchResult2 = searchRow(target, newReference, newConnectionByDirection);
			if (searchResult2.has_value()) {
				return *searchResult2;
			}
		}

		std::unreachable();
	}

};

const Vector<String> testInput = {
	"7-8",
	"6-9,8",
	"1-4,6",
	"5-7,6,2",
	"9-2,4",
	"3-1",
	"8-3",
};

auto main() -> int
{
	const Vector<String> fileContent = loadFileContentLines(/*path=*/"./input");
	auto graph = NodeGraph(parseNodes(fileContent));

	std::println("-- Part 1");
	const NodeId center = graph.findCenterNode();
	std::println("Centre of square found at node ID: {}", center);

	std::println();

	std::println("-- Part 2");
	graph.nodes[1].position = {47, 30};
	graph.nodes[2].position = {29, 59};
	graph.nodes[3].position = {56, 35}; // Not actually needed.
	const Map<NodeId, Direction> directions = graph.orientate(/*origin=*/1, /*reference=*/2);
	const Vec2<Size> positionOf2026 = graph.findPosition(/*target=*/2026, /*reference=*/1, directions);
	std::println("Calculated 2026 to be at: {}", positionOf2026);
};
