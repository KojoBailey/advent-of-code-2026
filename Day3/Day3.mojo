from std.pathlib import Path
from std.collections import Set

@fieldwise_init
struct Point(Hashable & Equatable & ImplicitlyCopyable & Writable):
	var x: Int
	var y: Int

	def write_to(self, mut writer: Some[Writer]):
		writer.write("({}, {})".format(self.x, self.y))

def loadFileContent(path: Path) raises -> String:
	return open("./input", "r").read()

def toChar(char: String) raises -> Byte:
	return Byte(ord(char))

def countSquares(map: String) raises -> Int:
	var rows = map.split("\n")
	var points: Set[Point] = {}
	for y, row in enumerate(rows):
		for x, char in enumerate(row.bytes()):
			if char == toChar('#'):
				points.add(Point(x, y))
	
	var squareCount = 0
	for var point in points:
		var isAheadOnSameRow = lambda (other: Point) -> Bool:
			other.y == point.y and other.x > point.x
		var pointsToCompare = filter(points, isAheadOnSameRow)
		for other in pointsToCompare:
			var distance = other.x - point.x
			var doPointsFormCompleteSquare = points.issuperset({
				Point(point.x, point.y + distance), Point(other.x, other.y + distance) })
			if doPointsFormCompleteSquare:
				squareCount += 1
	
	return squareCount

def countRotatedSquares(map: String) raises -> Int:
	var rows = map.split("\n")
	var points: Set[Point] = {}
	for y, row in enumerate(rows):
		for x, char in enumerate(row.bytes()):
			if char == toChar('#'):
				points.add(Point(x, y))
	
	var squareCount = 0
	for var point in points:
		var isAheadOnSameRow = lambda (other: Point) -> Bool:
			other.y == point.y and other.x > point.x
		var pointsToCompare = filter(points, isAheadOnSameRow)
		for other in pointsToCompare:
			var distance = other.x - point.x
			var doPointsFormCompleteSquare = points.issuperset({
				Point(point.x, point.y + distance), Point(other.x, other.y + distance) })
			if doPointsFormCompleteSquare:
				squareCount += 1
	
	return squareCount

def test(name: String, expectedResult: Int, actualResult: Int) -> Bool:
	var doesMatch = (actualResult == expectedResult)
	if doesMatch:
		print("✅ Test {} passed.".format(name))
	else:
		print("❌ Test {} failed: expected {} but got {}.".format(name, expectedResult, actualResult))
	return doesMatch

def doPart1() raises:
	comptime testInput1 =
		"""
		#...#
		.....
		.....
		.....
		#...#
		"""
	comptime testInput2 =
		"""
		#.###
		.##.#
		##.##
		.#.#.
		.##.#
		"""
	comptime testInput3 =
		"""
		.##..
		.##.#
		.....
		#.##.
		..##.
		"""
	comptime testInput4 =
		"""
		#.#.#
		.....
		#.#.#
		.....
		#.#.#
		"""
	comptime testInput5 =
		"""
		#####
		#####
		#####
		#####
		#####
		"""
	_ = test(name = "1", expectedResult = 1, actualResult = countSquares(testInput1))
	_ = test(name = "2", expectedResult = 1, actualResult = countSquares(testInput2))
	_ = test(name = "3", expectedResult = 2, actualResult = countSquares(testInput3))
	_ = test(name = "4", expectedResult = 5, actualResult = countSquares(testInput4))
	_ = test(name = "5", expectedResult = 30, actualResult = countSquares(testInput5))

	var map = loadFileContent("./input")
	var squareCount = countSquares(map)
	print("Square Count: {}".format(squareCount))

def doPart2() raises:
	comptime testInput1 =
		"""
		#...#
		.....
		.....
		.....
		#...#
		"""
	comptime testInput2 =
		"""
		.#...
		....#
		.....
		#....
		...#.
		"""
	comptime testInput3 =
		"""
		..#..
		.....
		#...#
		.....
		..#..
		"""
	comptime testInput4 =
		"""
		....#..
		.......
		#......
		.......
		......#
		.......
		..#....
		"""
	comptime testInput5 =
		"""
		#..#..#
		.......
		.......
		#..#..#
		.......
		.......
		#..#..#
		"""
	comptime testInput6 =
		"""
		..#....
		....#..
		.#....#
		...#...
		#....#.
		..#....
		....#..
		"""
	comptime testInput7 =
		"""
		#.###
		.##.#
		##.##
		.#.#.
		.##.#
		"""
	comptime testInput8 =
		"""
		#######
		#######
		#######
		#######
		#######
		#######
		#######
		"""
	_ = test(name = "1", expectedResult = 1, actualResult = countSquares(testInput1))
	_ = test(name = "2", expectedResult = 1, actualResult = countSquares(testInput2))
	_ = test(name = "3", expectedResult = 1, actualResult = countSquares(testInput3))
	_ = test(name = "4", expectedResult = 1, actualResult = countSquares(testInput4))
	_ = test(name = "5", expectedResult = 6, actualResult = countSquares(testInput5))
	_ = test(name = "6", expectedResult = 6, actualResult = countSquares(testInput6))
	_ = test(name = "7", expectedResult = 5, actualResult = countSquares(testInput7))
	_ = test(name = "8", expectedResult = 196, actualResult = countSquares(testInput8))

	var map = loadFileContent("./input")
	var rotatedSquareCount = countRotatedSquares(map)
	print("Rotated Square Count: {}".format(rotatedSquareCount))

def main() raises:
	print("# Part 1")
	doPart1()
	print()
	print("# Part 2")
	doPart2()
