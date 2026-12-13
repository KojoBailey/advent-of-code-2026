#include <algorithm>
#include <cstdint>
#include <functional>
#include <optional>
#include <print>
#include <ranges>
#include <unordered_map>
#include <unordered_set>
#include <utility>
#include <variant>
#include <vector>

using UInt = std::uint32_t;
using Size = std::size_t;

template<typename T>
using Set = std::unordered_set<T>;

template<typename T>
using Vector = std::vector<T>;

template<typename K, typename V>
using Map = std::unordered_map<K, V>;

template<typename T>
using Maybe = std::optional<T>;

template<typename T>
struct TestCase {
	std::string name;
	T expectedResult;
	T actualResult;
};

template<typename T>
auto test(const TestCase<T>& testCase) -> bool {
    bool result = (testCase.expectedResult == testCase.actualResult);
    if (result == true) {
		std::println("✅ Test {} passed.", testCase.name);
    } else {
		std::println("❌ Test {} failed:", testCase.name);
		std::println("\tExpected {} but got {}.", testCase.expectedResult, testCase.actualResult);
    }
    return result;
}

struct Append {
	UInt x;
};
struct Multiply {
	UInt x;
};
struct Divide {
	UInt x;
};
struct Replace {
	UInt from;
	UInt to;
};
struct Octal {};
struct Backspace {};

struct Button {
	std::variant<
		Append,
		Multiply,
		Divide,
		Replace,
		Octal,
		Backspace
	> variant;
};

auto digitToChar(UInt digit) -> char
{
	return digit + '0';
}

void strReplace(std::string& str, char from, char to)
{
		for (char& c : str) {
			if (c == from) {
				c = to;
			}
		}
}

auto executeInstruction(Button button, UInt input) -> UInt
{
	const auto& variant = button.variant;
	if (std::holds_alternative<Append>(variant)) {
		const UInt x = std::get<Append>(variant).x;
		return (input == 0)
			? x
			: std::stoi(std::format("{}{}", input, x));
	} else if (std::holds_alternative<Multiply>(variant)) {
		const UInt x = std::get<Multiply>(variant).x;
		return input * x;
	} else if (std::holds_alternative<Divide>(variant)) {
		const UInt x = std::get<Divide>(variant).x;
		return input / x;
	} else if (std::holds_alternative<Replace>(variant)) {
		const UInt from = std::get<Replace>(variant).from;
		const UInt to = std::get<Replace>(variant).to;
		std::string str = std::to_string(input);
		strReplace(str, digitToChar(from), digitToChar(to));
		return std::stoi(str);
	} else if (std::holds_alternative<Octal>(variant)) {
		return std::stoi(std::format("{:o}", input));
	} else if (std::holds_alternative<Backspace>(variant)) {
		if (input < 10) {
			return 0;
		} else {
			std::string str = std::to_string(input);
			return std::stoi(str.substr(0, str.length() - 1));
		}
	}
	std::unreachable();
}

constexpr UInt microwaveLimit = 9999;
constexpr UInt microwaveInitialValue = 0;

auto permutateBFS(Vector<Button> buttons, Maybe<UInt> maxDepth = {}) -> Set<UInt>
{
	Set<UInt> result;

	Set<UInt> inputs = {microwaveInitialValue};
	for (Size depth = 1; !maxDepth.has_value() || depth <= *maxDepth; depth++) {
		Set<UInt> newInputs;
		for (Button button : buttons) {
			for (UInt input : inputs) {
				const UInt newInput = executeInstruction(button, input);
				// Can assume the minimum number of button presses has already been found
				// since we are dealing with breadth-first search.
				if (result.contains(newInput)) {
					continue;
				}
				if (newInput <= microwaveLimit) {
					newInputs.insert(newInput);
				}
			}
		}
		// No need to search deeper as no new numbers present themselves
		// and breadth-first search has exhaustively checked the previous possibilities.
		if (newInputs.empty()) {
			break;
		}
		result.insert_range(newInputs);
		inputs = newInputs;
	}

	return result;
}

auto permutateDFS(Vector<Button> buttons, UInt maxDepth) -> Set<UInt>
{
	Map<UInt, UInt> result; // number -> depth found

	std::invoke([&](this const auto& self, UInt depth, UInt input) -> void
	{
		for (Button button : buttons) {
			const UInt newInput = executeInstruction(button, input);
			// Prune this path if a shorter one has already been found.
			if (result.contains(newInput) && result[newInput] < depth) {
				continue;
			}
			if (newInput <= microwaveLimit) {
				result[newInput] = depth;
				if (depth < maxDepth) {
					self(depth + 1, newInput);
				}
			}
		}
	}, /*depth=*/1, /*input=*/0);

	return result | std::views::keys | std::ranges::to<Set>();
}

const std::vector<TestCase<UInt>> testCases = {
	TestCase<UInt>{"0 [9]",      9,   executeInstruction(Button{Append{9}}, 0)},
	TestCase<UInt>{"5 [9]",      59,  executeInstruction(Button{Append{9}}, 5)},
    TestCase<UInt>{"0 [*9]",     0,   executeInstruction(Button{Multiply{9}}, 0)},
    TestCase<UInt>{"5 [*9]",     45,  executeInstruction(Button{Multiply{9}}, 5)},
    TestCase<UInt>{"0 [/9]",     0,   executeInstruction(Button{Divide{9}}, 0)},
    TestCase<UInt>{"45 [/9]",    5,   executeInstruction(Button{Divide{9}}, 45)},
    TestCase<UInt>{"101 [1->8]", 808, executeInstruction(Button{Replace{1, 8}}, 101)},
    TestCase<UInt>{"123 [oct]",  173, executeInstruction(Button{Octal{}}, 123)},
    TestCase<UInt>{"123 [bksp]", 12,  executeInstruction(Button{Backspace{}}, 123)},
    TestCase<UInt>{"1 [bksp]",   0,   executeInstruction(Button{Backspace{}}, 1)},
};

auto sumAll(Set<UInt> set) -> UInt
{
	return std::ranges::fold_left(set, 0, std::plus<UInt>());
}

auto main() -> int
{
	UInt passedTestCount = 0;
	for (const auto& testCase : testCases) {
		const bool didTestPass = test(testCase);
		if (didTestPass) {
			passedTestCount++;
		}
	}
	const auto totalTestCount = testCases.size();
	std::println("Total tests passed: {}/{}", passedTestCount, totalTestCount);

	std::println();

	// TODO: Read from file rather than hardcoding.
	const Vector<Button> buttons = {
		Button{Multiply{9}},
		Button{Replace{0, 5}},
		Button{Replace{1, 9}},
		Button{Multiply{6}},
		Button{Append{9}},
		Button{Divide{2}},
		Button{Append{6}},
		Button{Octal{}},
		Button{Backspace{}},
	};

	std::println("-- Part 1 (BFS)");
	std::println("Sum: {}", sumAll(permutateBFS(buttons, /*maxDepth=*/3)));

	std::println();

	std::println("-- Part 1 (DFS)");
	std::println("Sum: {}", sumAll(permutateDFS(buttons, /*maxDepth=*/3)));

	std::println();

	std::println("-- Part 2 (BFS)");
	std::println("Sum: {}", sumAll(permutateBFS(buttons)));

	std::println();

	std::println("-- Part 2 (IDS)");
	UInt previousSum = 0;
	UInt minimumDepth;
	for (UInt maxDepth = 1; true; maxDepth++) {
		const UInt sum = sumAll(permutateDFS(buttons, maxDepth));
		if (sum == previousSum) {
			minimumDepth = maxDepth - 1;
			std::println("Stopped finding new branches after depth {}.", minimumDepth);
			std::println("Sum of possible numbers = {}", sum);
			break;
		}
		previousSum = sum;
	}

	std::println();

	std::println("-- Part 2 (DFS with depth {})", minimumDepth);
	std::println("Sum: {}", sumAll(permutateBFS(buttons, /*maxDepth=*/minimumDepth)));
}
