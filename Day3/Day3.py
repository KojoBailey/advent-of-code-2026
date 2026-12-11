from dataclasses import dataclass
from pathlib import Path

def test(name: str, expectedResult, actualResult) -> bool:
	doesMatch = (actualResult == expectedResult)
	if doesMatch:
		print(f"✅ Test {name} passed.")
	else:
		print(f"❌ Test {name} failed: expected {expectedResult} but got {actualResult}.")
	return doesMatch


@dataclass(frozen = True)
class Point:
	x: int = 0
	y: int = 0

def loadFileContent(path: str | Path) -> str:
	return Path(path).read_text()

def gridToPoints(grid: str) -> set[Point]:
	rows = [row.strip() for row in grid.strip().split("\n")]
	points = set[Point]()
	for y, row in enumerate(rows):
		for x, char in enumerate(row):
			if char == '#':
				points.add(Point(x, y))
	return points

def findMissingPoints(topLeft: Point, topRight: Point) -> tuple[Point, Point]:
	distanceX = topRight.x - topLeft.x
	distanceY = topRight.y - topLeft.y
	return ( Point(topLeft.x - distanceY, topLeft.y + distanceX),
		Point(topRight.x - distanceY, topRight.y + distanceX) )

def countSquares(grid: str, includeRotations: bool = True) -> int:
	points: set[Point] = gridToPoints(grid)
	
	squareCount = 0
	for point in points:
		isAheadOnSameRow = lambda other : other.y == point.y and other.x > point.x
		isAheadOnAnyRow = lambda other : other.y >= point.y and other.x > point.x
		for other in filter(isAheadOnAnyRow if includeRotations else isAheadOnSameRow, points):
			bottomLeft, bottomRight = findMissingPoints(topLeft = point, topRight = other)
			doPointsFormCompleteSquare = points.issuperset({ bottomLeft, bottomRight })
			if doPointsFormCompleteSquare:
				squareCount += 1
	
	return squareCount

def countStraightSquares(grid: str) -> int:
	return countSquares(grid, includeRotations = False)

def doPart1():
	testInput1 = \
		"""
		#...#
		.....
		.....
		.....
		#...#
		"""
	testInput2 = \
		"""
		#.###
		.##.#
		##.##
		.#.#.
		.##.#
		"""
	testInput3 = \
		"""
		.##..
		.##.#
		.....
		#.##.
		..##.
		"""
	testInput4 = \
		"""
		#.#.#
		.....
		#.#.#
		.....
		#.#.#
		"""
	testInput5 = \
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

	grid = loadFileContent("./input")
	squareCount = countStraightSquares(grid)
	print(f"Square Count: {squareCount}")

def doPart2():
	testInput1 = \
		"""
		#...#
		.....
		.....
		.....
		#...#
		"""
	testInput2 = \
		"""
		.#...
		....#
		.....
		#....
		...#.
		"""
	testInput3 = \
		"""
		..#..
		.....
		#...#
		.....
		..#..
		"""
	testInput4 = \
		"""
		....#..
		.......
		#......
		.......
		......#
		.......
		..#....
		"""
	testInput5 = \
		"""
		#..#..#
		.......
		.......
		#..#..#
		.......
		.......
		#..#..#
		"""
	testInput6 = \
		"""
		..#....
		....#..
		.#....#
		...#...
		#....#.
		..#....
		....#..
		"""
	testInput7 = \
		"""
		#.###
		.##.#
		##.##
		.#.#.
		.##.#
		"""
	testInput8 = \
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

	grid = loadFileContent("./input")
	rotatedSquareCount = countSquares(grid)
	print(f"Rotated Square Count: {rotatedSquareCount}")

def main():
	print("# Part 1")
	doPart1()

	print()

	print("# Part 2")
	doPart2()

if __name__ == "__main__":
    raise SystemExit(main())
