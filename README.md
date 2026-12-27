# Advent of Code 2026
My solutions to **[Advent of Code 2026](https://adventofcode.com/)**!

My goal with completing these puzzles isn't necessarily to engineer really smart, efficient, optimised algorithms. Rather, my focus is more so on **software architecture** and finding **elegant** solutions to these problems.

I have no guarantee that I will actually complete all 12 days, but time will tell...

I've included so-called "usage" instructions for each solution which are really just the commands that I ran to compile my scripts on Arch Linux. Therefore, they won't actually necessarily work for everyone, but hopefully they give some idea of how to go about compiling/running these.

**Table of Contents**
- [Day 1 - Swift](#day-1---swift)
- [Day 2 - Haskell](#day-2---haskell)
- [Day 3 - Mojo🔥️ & Python](#day-3---mojo%EF%B8%8F--python)
- [Day 4 - Swift](#day-4---swift)
- [Day 5 - Swift & C++](#day-5---swift--c)
- [Day 6 - C++ & Swift](#day-6---c--swift)
- [Day 7 - Swift](#day-7---swift)

## Day 1 - Swift
**Solution:** [Day1.swift](/Day1/Day1.swift)

**Usage:**
```bash
cd Day1
swiftc -parse-as-library Day1.swift -o Day1
./Day1
```

I was initially going to use Haskell, but upon realising I wanted to use a map, I decided I couldn't be arsed to deal with Haskell's immutability. So I instead opted to use **Swift**, a language which I've only started learning recently and want more excuses to use as it is one of the 3 languages I actually enjoy using alongside C++ and Mojo at the moment.

[Part 1 VOD](https://youtu.be/43KTdfyIO3o)

[Part 2 VOD](https://youtu.be/qGRzUbutr74)

## Day 2 - Haskell
**Solution:** [Day2.hs](/Day2/Day2.hs)

**Usage:** (`ghc` wasn't working for me, so I lazily used `ghci` instead)
```bash
cd Day2
ghci
ghci> :l Day2
ghci> main
```

I could think of a solution to this puzzle where recursion fit quite nicely, so I've used this as an opportunity to use Haskell. The code is definitely not as "nice" as I would like it to be, but given the limits of Haskell, I would say it's fine enough.

[VOD](https://youtu.be/bS7x_pKDnlQ)

## Day 3 - Mojo🔥️ & Python
**Mojo Solution:** [Day3.mojo](/Day3/Day3.mojo)

**Usage:** (ensure you are on at least v1.3.0 of the Mojo compiler)
```bash
cd Day3
mojo build Day3.mojo -o Day3
./Day3
```

**Python Solution:** [Day3.py](/Day3/Day3.py)

**Usage:**
```bash
cd Day3
python3 Day3
./Day3
```

For no particular reason, I fancied using Mojo over other languages for this problem, although I do appreciate the excuse to use Mojo again (now nightly 1.3.0) since I had last used it when it was still on nightly 1.1.0. I was quite disappointed by how the final code ended up looking, and I think that, regarding Mojo's current state, I see no use-cases at the moment where I would use it when I have C++ or Swift available.

Interestingly, as this was Mojo nightly 1.3.0, I did manage to encounter a bug with the new `filter` function. More detail can be found on [this issue I created](https://github.com/modular/modular/issues/7990), but essentially, it meant I had to find workaround to using filter (i.e., using a `for` loop manually).

After completing the Mojo implementation, I then translated that script to Python to see how both languages compare (since Mojo calls itself Pythonic). This helped me learn more about Python features I had previously only vaguely heard about, like list and set comprehensions.

[Mojo VOD](https://youtu.be/LxkR2wSz_nE)

[Python + fixes to Mojo VOD](https://youtu.be/Zb3PiXDthgY)

## Day 4 - Swift
**Solution:** [Day4.swift](/Day4/Day4.swift)

**Usage:**
```bash
cd Day4
swiftc -parse-as-library Day4.swift -o Day4
./Day4
```

I don't feel motivated to keep using Mojo, and this doesn't seem like the kind of problem that benefits from low-level memory control, so I'm back on Swift for Day 4's solution.

In doing so, I learned that Swift actually supports custom operator definitions, like so:
```swift
infix operator &&= : AssignmentPrecedence

extension Bool {
    static func &&= (lhs: inout Bool, rhs: @autoclosure () -> Bool) {
        lhs = lhs && rhs()
    }
}
```

Similar to class extensions, I can see why this may be controversial, but it is undeniably useful for covering cases where the base language for whatever reason just neglected to include operators you'd expect like `&&=`.

All-in-all, this was quite an interesting puzzle to solve. In particular, it has interesting implications on how one might implement pattern matching. Can't say I know too much about that at the moment though.

[VOD](https://youtu.be/hO_8-nrqjss)

## Day 5 - Swift & C++
**Swift Solution:** [Day5.swift](/Day5/Day5.swift)

**Usage:** (compile with `-O` flag for optimisations to be enabled)
```bash
cd Day5
swiftc -O -parse-as-library Day5.swift -o Day5
./Day5
```

**C++26 Solution:** [Day5.cpp](/Day5/Day5.cpp)

**Usage:** (compile with `-O3` flag for the strongest optimisations to be enabled)
```bash
cd Day5
clang++ Day5.cpp -o Day5 -std=c++26 -O3
./Day5
```

This one was quite difficult as my first instinct was to use depth-first search. Issue was, I wasn't really conscious of it and thus didn't stop to consider that breadth-first search could be a better option. As such, I hit an issue with using DFS and I confess that I ended up asking Claude for some help, in which it recommended using BFS instead. Otherwise, this was a very interesting puzzle and a good test of combinatorics!

Since I had learned about search algorithms in my AI module in my first year of university studying Computer Science BSc, I wanted to also try implementing both breadth-first and depth-first search properly in C++ to get a feel for how they work on a more concrete level, since I have in the past only really learned about them abstractly and implemented them in recursively in Haskell. I would say this has indeed helped me understand them better.

[Swift VOD](https://youtu.be/5Qag8N9Wm00)

[C++ VOD 1](https://youtu.be/JkA1zRLLMG0)

[C++ VOD 2](https://youtu.be/nnTnuNRu9QU)

## Day 6 - C++ & Swift
**C++26 Solution:** [Day6.cpp](/Day6/Day6.cpp)

**Usage:**
```bash
cd Day6
clang++ Day6.cpp -o Day6 -std=c++26
./Day6
```

**Swift Solution:** [Day6.swift](/Day6/Day6.swift)

**Usage:**
```bash
cd Day6
swiftc -parse-as-library Day6.swift -o Day6
./Day6
```

This one was very interesting as I was able to think of a solution fairly quickly, whereas implementing said solution was a whole other matter and took (and is continuing to take) quite a while. I chose C++ as I wanted more explicit control of reference (class) vs data (struct) types, although I ended up using indices instead of references anyway, so it can be argued that wasn't that important. Either way, I do like writing C++, so I can't complain.

Implementing the solution to part 2 was particularly interesting. Although it is difficult to create tests for this puzzle as that would entail doing a bunch of complex calculations to reveal large parts of the entire grid, it was enough for me to have a clear enough understanding of my solution and to have the ability to clearly express my solution in code for me to stay on top of everything and be confident that what I was writing was correct. And I think that is a testament to C++ and how it lets me write code that I actually like and can fairly easily understand. Of course, that is not to say that C++ is perfect, but I do find it more powerful than other currently existing languages in that respect.

Also, the solutions are found surprisingly quickly. Compiling with optimisations isn't at all necessary.

After completing the C++ solution, I learned of a better solution for part 2 that utilises intersecting points via raycasting. Rather than implement this in C++ however, I re-implemented all of part 1 and then did part 2 with the new method in Swift.

[C++ VOD 1](https://youtu.be/ZYDJNNB39As)

[C++ VOD 2](https://youtu.be/KsHpeJMFtXc)

[Swift VOD](https://youtu.be/6G1pQtGR7gI)

## Day 7 - Swift
**Solution:** [Day7.swift](/Day7/Day7.swift)

**Usage:**
```bash
cd Day7
swiftc -parse-as-library Day7.swift -o Day7
./Day7
```

I managed to solve part 1 without much difficulty, although solving part 2 is proving to be a lot more complicated - at least, I haven't found a nice solution yet. Until I do find a solution, only part 1 is solved so far.

[VOD](https://youtu.be/TBD)
