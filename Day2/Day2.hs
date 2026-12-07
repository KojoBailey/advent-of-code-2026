data Waypoint = Red | Orange | Yellow | Green | Blue | Violet
  deriving (Eq, Show)

isJust :: Maybe a -> Bool
isJust (Just _) = True
isJust Nothing  = False

fromJust :: Maybe a -> a
fromJust (Just x) = x
fromJust Nothing  = error "Cannot call fromJust on Nothing"

waypoints :: [Waypoint]
waypoints = [[Red, Orange, Yellow, Green, Blue, Violet] !! (n `mod` 6) | n <- [1..]]

waypointsFrom :: Waypoint -> [Waypoint]
waypointsFrom start = dropWhile (/= start) waypoints

distance :: Waypoint -> Waypoint -> Int
distance start target = (length $ takeWhile (/= target) (tail $ waypointsFrom start)) + 1

totalDistance :: [Waypoint] -> Int
totalDistance instructions = totalDistanceHelper instructions Red

totalDistanceHelper :: [Waypoint] -> Waypoint -> Int
totalDistanceHelper (x:xs) start = distance start x + totalDistanceHelper xs x
totalDistanceHelper [] _ = 0

charToWaypoint :: Char -> Maybe Waypoint
charToWaypoint 'r' = Just Red
charToWaypoint 'o' = Just Orange
charToWaypoint 'y' = Just Yellow
charToWaypoint 'g' = Just Green
charToWaypoint 'b' = Just Blue
charToWaypoint 'v' = Just Violet
charToWaypoint _   = Nothing

rearrange :: [Waypoint] -> [Waypoint]
rearrange instructions = foldr (++) [] $ foldr
  (\x (r : v : b : g : y : o : []) -> case x of
    Red    -> [x : r, v, b, g, y, o]
    Violet -> [r, x : v, b, g, y, o]
    Blue   -> [r, v, x : b, g, y, o]
    Green  -> [r, v, b, x : g, y, o]
    Yellow -> [r, v, b, g, x : y, o]
    Orange -> [r, v, b, g, y, x : o]
  ) [[], [], [], [], [], []] instructions

part1 :: [Waypoint] -> IO ()
part1 instructions = do
  -- check test conditions
  putStrLn "\t-- TESTS --"
  let forceWaypoints = map (fromJust . charToWaypoint)
  let testResults = map (\input -> expectedResult input == totalDistance (forceWaypoints input)) testInputs
  print $ zip testInputs testResults
  -- solve main problem
  putStrLn "\t-- SOLUTION --"
  print $ totalDistance instructions
    where
      testInputs :: [[Char]]
      testInputs = [
        "r", "o", "y", "g", "b", "v",
        "roygbv",
        "vbgyor",
        "vvvvvv" ]

      expectedResult :: [Char] -> Int
      expectedResult "r" = 6
      expectedResult "o" = 1
      expectedResult "y" = 2
      expectedResult "g" = 3
      expectedResult "b" = 4
      expectedResult "v" = 5
      expectedResult "roygbv" = 11
      expectedResult "vbgyor" = 30
      expectedResult "vvvvvv" = 35

part2 :: [Waypoint] -> IO ()
part2 instructions = do
  -- check test conditions
  putStrLn "\t-- TESTS --"
  let forceWaypoints = map (fromJust . charToWaypoint)
  let testResults = map (\input -> expectedResult input == (totalDistance . rearrange . forceWaypoints $ input)) testInputs
  print $ zip testInputs testResults
  -- solve main problem
  putStrLn "\t-- SOLUTION --"
  print $ totalDistance . rearrange $ instructions 
    where
      testInputs :: [[Char]]
      testInputs = [ "rybryb", "vrvbvg", "groovyyoyo", "roygbvroygbvroygbv" ]

      expectedResult :: [Char] -> Int
      expectedResult "rybryb" = 32
      expectedResult "vrvbvg" = 33
      expectedResult "groovyyoyo" = 55
      expectedResult "roygbvroygbvroygbv" = 103

main :: IO ()
main = do
  fileContents <- readFile "input"
  let instructionsString = takeWhile (isJust . charToWaypoint) fileContents
  let instructions = map (fromJust . charToWaypoint) instructionsString
  putStrLn "-- Part 1 --"
  part1 instructions
  putStrLn []
  putStrLn "-- Part 2 --"
  part2 instructions
