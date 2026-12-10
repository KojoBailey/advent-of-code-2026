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

comptime hashAscii: Byte = 0x23 # ASCII for '#' char

def mapToPoints(map: String) -> Set[Point]:
	var rows = map.split("\n")
	var points: Set[Point] = {}
	for y, row in enumerate(rows):
		for x, char in enumerate(row.bytes()):
			if char == hashAscii:
				points.add(Point(x, y))
	return points^

def countSquares(map: String) -> Int:
	var points: Set[Point] = mapToPoints(map)
	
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

def countRotatedSquares(map: String) -> Int:
	var points: Set[Point] = mapToPoints(map)
	
	var rotatedSquareCount = 0
	for var point in points:
		var isAheadOnAnyRow = lambda (other: Point) -> Bool:
			other.y >= point.y and other.x > point.x
		var pointsToCompare = filter(points, isAheadOnAnyRow)
		for other in pointsToCompare:
			var missingPoints = findMissingPoints(topLeft = point, topRight = other)
			var doPointsFormCompleteSquare = points.issuperset({ missingPoints[0], missingPoints[1] })
			if doPointsFormCompleteSquare:
				rotatedSquareCount += 1
	
	return rotatedSquareCount

def findMissingPoints(topLeft: Point, topRight: Point) -> Tuple[Point, Point]:
	var distanceX = topRight.x - topLeft.x
	var distanceY = topRight.y - topLeft.y
	return ( Point(topLeft.x - distanceY, topLeft.y + distanceX),
		Point(topRight.x - distanceY, topRight.y + distanceX) )

def test[T: Equatable & Writable](name: String, expectedResult: T, actualResult: T) -> Bool:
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
	_ = test(name = "6",
		expectedResult = (Point(1, 4), Point(5, 4)),
		actualResult = findMissingPoints(topLeft = Point(1, 0), topRight = Point(5, 0)))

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
	_ = test(name = "1", expectedResult = 1, actualResult = countRotatedSquares(testInput1))
	_ = test(name = "2", expectedResult = 1, actualResult = countRotatedSquares(testInput2))
	_ = test(name = "3", expectedResult = 1, actualResult = countRotatedSquares(testInput3))
	_ = test(name = "4", expectedResult = 1, actualResult = countRotatedSquares(testInput4))
	_ = test(name = "5", expectedResult = 6, actualResult = countRotatedSquares(testInput5))
	_ = test(name = "6", expectedResult = 6, actualResult = countRotatedSquares(testInput6))
	_ = test(name = "7", expectedResult = 5, actualResult = countRotatedSquares(testInput7))
	_ = test(name = "8", expectedResult = 196, actualResult = countRotatedSquares(testInput8))
	_ = test(name = "9",
		expectedResult = (Point(0, 3), Point(3, 4)),
		actualResult = findMissingPoints(topLeft = Point(1, 0), topRight = Point(4, 1)))

	var map = loadFileContent("./input")
	var rotatedSquareCount = countRotatedSquares(map)
	print("Rotated Square Count: {}".format(rotatedSquareCount))

def main() raises:
	print("# Part 1")
	doPart1()
	print()
	print("# Part 2")
	doPart2()
