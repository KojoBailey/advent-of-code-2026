from std.pathlib import Path
from std.collections import Set

def test[T: Equatable & Writable](name: String, expectedResult: T, actualResult: T) -> Bool:
	var doesMatch = (actualResult == expectedResult)
	if doesMatch:
		print("✅ Test {} passed.".format(name))
	else:
		print("❌ Test {} failed: expected {} but got {}.".format(name, expectedResult, actualResult))
	return doesMatch

comptime hashAscii: Byte = 0x23 # ASCII for '#' char

@fieldwise_init
struct Point(Hashable & Equatable & ImplicitlyCopyable & Writable):
	var x: Int
	var y: Int

	def write_to(self, mut writer: Some[Writer]):
		writer.write("({}, {})".format(self.x, self.y))

def loadFileContent(path: Path) raises -> String:
	return open("./input", "r").read()

def mapToPoints(map: String) -> Set[Point]:
	var rows = map.split("\n")
	var points: Set[Point] = {}
	for y, row in enumerate(rows):
		for x, char in enumerate(row.bytes()):
			if char == hashAscii:
				points.add(Point(x, y))
	return points^

def findMissingPoints(topLeft: Point, topRight: Point) -> Tuple[Point, Point]:
	var distanceX = topRight.x - topLeft.x
	var distanceY = topRight.y - topLeft.y
	return ( Point(topLeft.x - distanceY, topLeft.y + distanceX),
		Point(topRight.x - distanceY, topRight.y + distanceX) )

def countSquares(map: String, includeRotations: Bool = True) -> Int:
	var points: Set[Point] = mapToPoints(map)
	
	var squareCount = 0
	for var point in points:
		var isAheadOnSameRow = lambda (other: Point) -> Bool:
			other.y == point.y and other.x > point.x
		var isAheadOnAnyRow = lambda (other: Point) -> Bool:
			other.y >= point.y and other.x > point.x
		# Compiler bug prevents use of `filter` here, which would be cleaner:
		# https://github.com/modular/modular/issues/7990
		var pointsToCompare: Set[Point] = {}
		if includeRotations:
			for point in points:
				if isAheadOnAnyRow(point):
					pointsToCompare.add(point)
		else:
			for point in points:
				if isAheadOnSameRow(point):
					pointsToCompare.add(point)
		for other in pointsToCompare:
			var missingPoints = findMissingPoints(topLeft = point, topRight = other)
			var doPointsFormCompleteSquare = points.issuperset({ missingPoints[0], missingPoints[1] })
			if doPointsFormCompleteSquare:
				squareCount += 1
	
	return squareCount

def countStraightSquares(map: String) -> Int:
	return countSquares(map, includeRotations = False)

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
	_ = test(name = "1", expectedResult = 1, actualResult = countStraightSquares(testInput1))
	_ = test(name = "2", expectedResult = 1, actualResult = countStraightSquares(testInput2))
	_ = test(name = "3", expectedResult = 2, actualResult = countStraightSquares(testInput3))
	_ = test(name = "4", expectedResult = 5, actualResult = countStraightSquares(testInput4))
	_ = test(name = "5", expectedResult = 30, actualResult = countStraightSquares(testInput5))
	_ = test(name = "6",
		expectedResult = (Point(1, 4), Point(5, 4)),
		actualResult = findMissingPoints(topLeft = Point(1, 0), topRight = Point(5, 0)))

	var map = loadFileContent("./input")
	var squareCount = countStraightSquares(map)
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
	_ = test(name = "9",
		expectedResult = (Point(0, 3), Point(3, 4)),
		actualResult = findMissingPoints(topLeft = Point(1, 0), topRight = Point(4, 1)))

	var map = loadFileContent("./input")
	var rotatedSquareCount = countSquares(map)
	print("Rotated Square Count: {}".format(rotatedSquareCount))

def main() raises:
	print("# Part 1")
	doPart1()

	print()

	print("# Part 2")
	doPart2()
