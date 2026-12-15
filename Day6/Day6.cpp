#include <array>
#include <filesystem>
#include <fstream>
#include <print>
#include <ranges>
#include <unordered_map>
#include <vector>

using IFstream = std::ifstream;

using Path = std::filesystem::path;

template<typename T>
using Vector = std::vector<T>;

template<typename T, std::size_t N>
using Array = std::array<T, N>;

using String = std::string;

template<typename K, typename V>
using Map = std::unordered_map<K, V>;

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
	Vector<NodeId> connections;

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
			node.connections.push_back(connection);
			result[connection].id = connection;
			result[connection].connections.push_back(id);
			++idx;
		}
	}
	return std::move(result);
}

auto main() -> int
{
	const Vector<String> fileContent = loadFileContentLines(/*path=*/"./input");
	Map<NodeId, Node> nodes = parseNodes(fileContent);

	Array<NodeId, 4> corners; // A square has only 4 corners.
	std::size_t idx = 0;
	for (const auto& [_, node] : nodes) {
		if (node.connections.size() == 2) {
			corners[idx++] = node.id;
			if (idx >= corners.size()) {
				break;
			}
		}
	}

	for (NodeId id : corners) {
		std::println("{}", id);
	}
};
