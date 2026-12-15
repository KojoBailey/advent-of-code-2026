#include <array>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <print>
#include <ranges>
#include <string_view>
#include <tuple>
#include <unordered_map>
#include <unordered_set>
#include <vector>

using Size = std::size_t;

using IFstream = std::ifstream;

using Path = std::filesystem::path;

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

using NodeId = int;

auto loadFileContentLines(const Path& path) -> Vector<String>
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

auto parseNodes(const Vector<String>& strings) -> Map<NodeId, Node>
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

auto findAnyCorner(const Map<NodeId, Node>& nodes) -> NodeId
{
	for (const auto& [_, node] : nodes) {
		if (node.connections.size() == 2) {
			return node.id;
		}
	}
	std::println(std::cerr, "No corners found.");
	return 0;
}

auto calcSquareWidth(const Map<NodeId, Node>& nodes) -> Size
{
	return std::sqrt(nodes.size());
}

auto traverseDiagonally(const Map<NodeId, Node>& nodes, NodeId startingCorner, Size steps) -> NodeId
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

auto findCenterNode(const Map<NodeId, Node>& nodes) -> NodeId
{
	const NodeId corner = findAnyCorner(nodes);
	const Size squareWidth = calcSquareWidth(nodes);
	return traverseDiagonally(nodes, /*startingCorner=*/corner, /*steps=*/squareWidth / 2);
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
	Map<NodeId, Node> nodes = parseNodes(testInput);
	const NodeId center = findCenterNode(nodes);
	std::println("Centre of square found at node ID: {}", center);
};
