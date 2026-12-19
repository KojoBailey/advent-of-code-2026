#include <array>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <functional>
#include <iostream>
#include <optional>
#include <print>
#include <ranges>
#include <string_view>
#include <tuple>
#include <unordered_map>
#include <unordered_set>
#include <vector>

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

	auto operator==(const Node& other) const -> bool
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
			case Direction::Right: return "Right";
			case Direction::Left:  return "Left";
			case Direction::Down:  return "Down";
			case Direction::Up:    return "Up";
			}
		});
		return std::formatter<String>::format(string, context);
	}
};

class NodeGraph {
public:
	Map<NodeId, Node> nodes;

	NodeGraph(Map<NodeId, Node>&& nodes) : nodes{std::move(nodes)} {};

	[[nodiscard]] auto findAnyCorner() const -> NodeId
	{
		for (const auto& [_, node] : nodes) {
			if (node.connections.size() == 2) {
				return node.id;
			}
		}
		std::println(std::cerr, "No corners found.");
		return 0;
	}

	[[nodiscard]] auto calcSquareWidth() const -> Size
	{
		return std::sqrt(nodes.size());
	}

	[[nodiscard]] auto traverseDiagonally(NodeId startingCorner, Size steps) const -> NodeId
	{
		NodeId currentNode = startingCorner;
		Set<NodeId> visitedNodes;
		for (Size step = 0; step < steps; ++step) {
			const Vector<NodeId> connections = nodes.at(currentNode).connections | std::ranges::to<Vector>();
			NodeId connection1;
			NodeId connection2;
			for (NodeId connection : connections) {
				if (not visitedNodes.contains(connection)) {
					connection1 = connection;
					visitedNodes.insert(connection);
					break;
				}
			}
			for (NodeId connection : connections) {
				if (not visitedNodes.contains(connection)) {
					connection2 = connection;
					visitedNodes.insert(connection);
					break;
				}
			}
			for (NodeId connection : nodes.at(connection1).connections) {
				if (visitedNodes.contains(connection)) {
					continue;
				}
				if (nodes.at(connection2).connections.contains(connection) and connection != currentNode) {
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

	[[nodiscard]] auto hasMutualConnections(const NodeId nodeA, const NodeId nodeB, Set<NodeId> exceptions = {}) const -> bool
	{
		exceptions.insert({nodeA, nodeB});
		for (const NodeId connection : nodes.at(nodeA).connections) {
			if (not exceptions.contains(connection) and nodes.at(nodeB).connections.contains(connection)) {
				return true;
			}
		}
		return false;
	}

	[[nodiscard]] auto getPerpendicularNodes(const NodeId previous, const NodeId current) const -> Set<NodeId>
	{
		Set<NodeId> result;
		for (const NodeId connection : nodes.at(current).connections) {
			if (connection == previous or not hasMutualConnections(previous, connection, {current})) {
				continue;
			}
			result.insert(connection);
		}
		return result;
	}

	[[nodiscard]] auto traverseStraight(const NodeId start, const NodeId next, const Size steps) const -> Vector<NodeId>
	{
		Vector<NodeId> visitedNodes = {start, next};

		const Node* previousNode = &nodes.at(start);
		const Node* currentNode = &nodes.at(next);
		for (Size step = 0; step < steps - 1; ++step) {
			const auto nextNodeId = std::invoke([&] -> Maybe<NodeId> {
				for (const NodeId connection2 : currentNode->connections) {
					if (not hasMutualConnections(connection2, previousNode->id, {currentNode->id})) {
						return connection2;
					}
				}
				return {};
			});
			if (not nextNodeId.has_value()) {
				break;
			}
			previousNode = currentNode;
			currentNode = &nodes.at(*nextNodeId);
			visitedNodes.push_back(currentNode->id);
		}

		return visitedNodes;
	}

	// Returns the respective direction that each connection to the origin is in.
	[[nodiscard]] auto orientate(NodeId origin, NodeId reference) const -> Map<NodeId, Direction>
	{
		Map<NodeId, Direction> result;

		const Int64 deltaX = nodes.at(reference).position->x - nodes.at(origin).position->x;
		const Int64 deltaY = nodes.at(reference).position->y - nodes.at(origin).position->y;
		const Size diffX = std::abs(deltaX);
		const Size diffY = std::abs(deltaY);

		bool hasFoundDirections = false;
		for (const NodeId connection : nodes.at(origin).connections) {
			const Vector<NodeId> visitedNodes = traverseStraight(
				/*start=*/origin,
				/*next=*/connection,
				/*steps=*/diffX
			);
			bool didHitWall = (visitedNodes.size() <= diffX);
			if (didHitWall) {
				continue;
			}
			const Set<NodeId> perpendicularNodes = getPerpendicularNodes(
				/*previous=*/visitedNodes[diffX - 1],
				/*current=*/visitedNodes[diffX]
			);
			for (const NodeId perpendicularNode : perpendicularNodes) {
				const Vector<NodeId> visitedNodes2 = traverseStraight(
					/*start=*/visitedNodes[diffX],
					/*next=*/perpendicularNode,
					/*steps=*/diffY
				);
				bool didHitWall2 = (visitedNodes2.size() <= diffY);
				if (didHitWall2) {
					continue;
				}
				if (visitedNodes2[diffY] == reference) {
					result[connection] = (deltaX > 0) ? Direction::Right : Direction::Left;
					for (const NodeId connection2 : nodes.at(origin).connections) {
						if (connection2 == connection) {
							continue;
						}
						if (not hasMutualConnections(connection, connection2, /*exceptions=*/{origin})) {
							result[connection2] = (deltaX > 0) ? Direction::Left : Direction::Right;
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
		for (const NodeId connection : nodes.at(origin).connections) {
			if (result.contains(connection)) {
				continue;
			}

			const Vector<NodeId> visitedNodes = traverseStraight(
				/*start=*/origin,
				/*next=*/connection,
				/*steps=*/diffY
			);
			bool didHitWall = (visitedNodes.size() <= diffY);
			if (didHitWall) {
				continue;
			}
			const Set<NodeId> perpendicularNodes = getPerpendicularNodes(
				/*previous=*/visitedNodes[diffY - 1],
				/*current=*/visitedNodes[diffY]
			);
			for (const NodeId perpendicularNode : perpendicularNodes) {
				const Vector<NodeId> visitedNodes2 = traverseStraight(
					/*start=*/visitedNodes[diffY],
					/*next=*/perpendicularNode,
					/*steps=*/diffX
				);
				bool didHitWall2 = (visitedNodes2.size() <= diffX);
				if (didHitWall2) {
					continue;
				}
				if (visitedNodes2[diffX] == reference) {
					result[connection] = (deltaY > 0) ? Direction::Down : Direction::Up;
					for (const NodeId connection2 : nodes.at(origin).connections) {
						if (connection2 == connection) {
							continue;
						}
						if (not hasMutualConnections(connection, connection2, /*exceptions=*/{origin})) {
							result[connection2] = (deltaY > 0) ? Direction::Up : Direction::Down;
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

		return result;
	}
	
	[[nodiscard]] auto searchRow(NodeId target, NodeId reference, Map<NodeId, Direction> directions) const -> Maybe<Vec2<Size>>
	{
		const Vec2<Size> referencePosition = *(nodes.at(reference).position);

		const auto rightNode = std::invoke([&] -> Maybe<NodeId> {
			for (const auto [nodeId, direction] : directions) {
				if (direction == Direction::Right) {
					return nodeId;
				}
			}
			return {};
		});
		const auto leftNode = std::invoke([&] -> Maybe<NodeId> {
			for (const auto [nodeId, direction] : directions) {
				if (direction == Direction::Left) {
					return nodeId;
				}
			}
			return {};
		});

		Vec2<Size> position = referencePosition;
		if (rightNode.has_value()) {
			const Vector<NodeId> visitedNodes = traverseStraight(reference, *rightNode, 999);
			for (const NodeId node : visitedNodes) {
				if (node == target) {
					return position;
				}
				++position.x;
			}
		}
		position = referencePosition;
		if (leftNode.has_value()) {
			const Vector<NodeId> visitedNodes = traverseStraight(reference, *leftNode, 999);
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
		Maybe<Vec2<Size>> searchResult = searchRow(target, reference, directions);
		if (searchResult.has_value()) {
			return *searchResult;
		}

		NodeId newReference = reference;
		Map<NodeId, Direction> newDirections = directions;
		for (Size step = 1; true; ++step) {
			const auto downNode = std::invoke([&] -> Maybe<NodeId> {
				for (const auto [nodeId, direction] : newDirections) {
					if (direction == Direction::Down) {
						return nodeId;
					}
				}
				return {};
			});
			if (not downNode.has_value()) {
				break;
			}
			newReference = *downNode;
			nodes[newReference].position = nodes.at(reference).position;
			nodes[newReference].position->y += step;
			newDirections = orientate(newReference, 2);

			Maybe<Vec2<Size>> searchResult2 = searchRow(target, newReference, newDirections);
			if (searchResult2.has_value()) {
				return *searchResult2;
			}
		}
		newReference = reference;
		newDirections = directions;
		for (Size step = 1; true; ++step) {
			const auto upNode = std::invoke([&] -> Maybe<NodeId> {
				for (const auto [nodeId, direction] : newDirections) {
					if (direction == Direction::Up) {
						return nodeId;
					}
				}
				return {};
			});
			if (not upNode.has_value()) {
				break;
			}
			newReference = *upNode;
			nodes[newReference].position = nodes.at(reference).position;
			nodes[newReference].position->y -= step;
			newDirections = orientate(newReference, 2);

			Maybe<Vec2<Size>> searchResult2 = searchRow(target, newReference, newDirections);
			if (searchResult2.has_value()) {
				return *searchResult2;
			}
		}

		return {0, 0};
	}

};

void printLocalGraph(const Node& node)
{
	const auto connections = node.connections | std::ranges::to<Vector>();
	const Size count = connections.size();
	if (count < 2) {
		std::println(std::cerr, "Shouldn't have count less than 2.");
		return;
	}
	if (count == 2) {
		std::println("{:05}--{:05}", connections[0], node.id);
		std::println("         |  ");
		std::println("       {:05}", connections[1]);
	} else {
		if (count == 4) {
			std::println("       {:05}       ", connections[3]);
			std::println("         |         ");
		}
		if (count >= 3) {
			std::println("{:05}--{:05}--{:05}", connections[0], node.id, connections[1]);
			std::println("         |         ");
			std::println("       {:05}       ", connections[2]);
		}
	}
}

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
	Vec2<Size> positionOf2026 = graph.findPosition(/*target=*/2026, /*reference=*/1, directions);
	std::println("Calculated 2026 to be at: {}", positionOf2026);
};
