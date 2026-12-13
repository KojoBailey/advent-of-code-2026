#include <algorithm>
#include <cstdint>
#include <filesystem>
#include <fstream>
#include <functional>
#include <optional>
#include <print>
#include <ranges>
#include <unordered_map>
#include <unordered_set>
#include <variant>
#include <vector>

template<class... Ts>
struct Overloaded : Ts... { using Ts::operator()...; };

using UInt = std::uint32_t;
using Size = std::size_t;

using String = std::string;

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
	String name;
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

auto digitToChar(UInt digit)
	-> char { return digit + '0'; }

auto charToDigit(char c)
	-> UInt { return c - '0'; }

struct Append {
	UInt with;
};
struct Multiply {
	UInt by;
};
struct Divide {
	UInt by;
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

	static auto parse(String buttonText) -> Button
	{
		if (buttonText[0] == '*') {
			return Button{Multiply{/*by=*/charToDigit(buttonText[1])}};
		}
		if (buttonText[0] == '/') {
			return Button{Divide{/*by=*/charToDigit(buttonText[1])}};
		}
		if (buttonText[1] == '-') {
			return Button{Replace{
				/*from=*/charToDigit(buttonText[0]),
				/*to=*/charToDigit(buttonText[3])
			}};
		}
		if (buttonText == "oct") {
			return Button{Octal{}};
		}
		if (buttonText == "bksp") {
			return Button{Backspace{}};
		}
		return Button{Append{/*with=*/charToDigit(buttonText[0])}};
	}
};

void strReplace(String& str, char from, char to)
{
	for (char& c : str) {
		if (c == from) {
			c = to;
		}
	}
}

auto executeInstruction(Button button, UInt input) -> UInt
{
	return button.variant.visit(Overloaded{
		[&](Append append) -> UInt { 
			return (input == 0)
				? append.with
				: std::stoi(std::format("{}{}", input, append.with));
		},
		[&](Multiply multiply) -> UInt {
			return input * multiply.by;
		},
		[&](Divide divide) -> UInt {
			return input / divide.by;
		},
		[&](Replace replace) -> UInt {
			String str = std::to_string(input);
			strReplace(str, digitToChar(replace.from), digitToChar(replace.to));
			return std::stoi(str);
		},
		[&](Octal) -> UInt {
			return std::stoi(std::format("{:o}", input));
		},
		[&](Backspace) -> UInt {
			if (input < 10) {
				return 0;
			} else {
				String str = std::to_string(input);
				return std::stoi(str.substr(0, str.length() - 1));
			}
		},
	});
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

const Vector<TestCase<UInt>> testCases = {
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

auto fetchFileContent(std::filesystem::path path) -> String
{
	std::ifstream inputFile{path};
	String fileContent;
	std::getline(inputFile, fileContent);
	return fileContent;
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

	String fileContent = fetchFileContent("./input");
	Vector<Button> buttons;
	for (Size idx = 0; idx < fileContent.length(); idx++) {
		auto getCurrentChar = [&] -> char { return fileContent[idx]; };
		if (getCurrentChar() == '[') {
			String buffer = "";
			idx++;
			while (getCurrentChar() != ']') {
				buffer += getCurrentChar();
				idx++;
			}
			buttons.push_back(Button::parse(buffer));
		}
	}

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
