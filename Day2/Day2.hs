data Waypoint = Red | Orange | Yellow | Green | Blue | Violet
  deriving (Eq, Show)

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

isJust :: Maybe a -> Bool
isJust (Just _) = True
isJust Nothing  = False

fromJust :: Maybe a -> a
fromJust (Just x) = x
fromJust Nothing  = error "Cannot call fromJust on Nothing"

testInputs :: [String]
testInputs = [
  "r", "o", "y", "g", "b", "v",
  "roygbv",
  "vbgyor",
  "vvvvvv" ]

expectedResult :: String -> Int
expectedResult "r" = 6
expectedResult "o" = 1
expectedResult "y" = 2
expectedResult "g" = 3
expectedResult "b" = 4
expectedResult "v" = 5
expectedResult "roygbv" = 11
expectedResult "vbgyor" = 30
expectedResult "vvvvvv" = 35

main :: IO ()
main = do
  -- check test conditions
  let forceWaypoints = map (fromJust . charToWaypoint)
  let testResults = map (\input -> expectedResult input == totalDistance (forceWaypoints input)) testInputs
  print $ zip testInputs testResults
  -- solve main problem
  fileContents <- readFile "input"
  let instructionsString = takeWhile (isJust . charToWaypoint) fileContents
  let instructions = forceWaypoints instructionsString
  print $ totalDistance instructions
