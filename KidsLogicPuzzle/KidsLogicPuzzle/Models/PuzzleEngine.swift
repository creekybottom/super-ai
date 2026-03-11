import Foundation

/// Generates an endless supply of logic puzzles for children.
/// Puzzles are age-appropriate and increase in variety over time.
final class PuzzleEngine {

    private var recentTypes: [PuzzleType] = []

    // MARK: - Public

    func generatePuzzle(difficulty: Difficulty = .easy) -> Puzzle {
        let type = pickType()
        recentTypes.append(type)
        if recentTypes.count > 5 { recentTypes.removeFirst() }

        switch type {
        case .pattern:
            return .pattern(generatePatternPuzzle(difficulty: difficulty))
        case .sequence:
            return .sequence(generateSequencePuzzle(difficulty: difficulty))
        case .mathLogic:
            return .mathLogic(generateMathLogicPuzzle(difficulty: difficulty))
        case .spatial:
            return .spatial(generateSpatialPuzzle(difficulty: difficulty))
        case .oddOneOut:
            return .oddOneOut(generateOddOneOutPuzzle(difficulty: difficulty))
        }
    }

    // MARK: - Type Selection

    /// Avoids repeating the same puzzle type too often
    private func pickType() -> PuzzleType {
        let allTypes = PuzzleType.allCases
        let lastTwo = Array(recentTypes.suffix(2))

        // Filter out types that appeared in the last two puzzles
        let available = allTypes.filter { type in
            lastTwo.filter { $0 == type }.count < 2
        }

        let pool = available.isEmpty ? allTypes : available
        return pool.randomElement()!
    }

    // MARK: - Pattern Puzzles

    private func generatePatternPuzzle(difficulty: Difficulty) -> PatternPuzzle {
        let templates: [(shapes: [PuzzleShape], colors: [PuzzleColor])] = [
            ([.circle, .square, .circle, .square], [.red, .blue, .red, .blue]),
            ([.triangle, .triangle, .star, .triangle, .triangle], [.green, .green, .yellow, .green, .green]),
            ([.circle, .square, .triangle, .circle, .square], [.red, .red, .red, .red, .red]),
            ([.star, .diamond, .star, .diamond], [.purple, .orange, .purple, .orange]),
            ([.hexagon, .hexagon, .circle, .hexagon, .hexagon], [.blue, .blue, .red, .blue, .blue]),
            ([.square, .circle, .circle, .square, .circle], [.yellow, .green, .green, .yellow, .green]),
            ([.triangle, .square, .diamond, .triangle, .square], [.orange, .blue, .purple, .orange, .blue]),
            ([.star, .star, .circle, .star, .star], [.red, .red, .blue, .red, .red]),
        ]

        let template = templates.randomElement()!
        let sequence = zip(template.shapes, template.colors).map {
            PatternItem(shape: $0, color: $1)
        }

        // Determine the correct next item based on the repeating pattern
        let patternLength = detectPatternLength(shapes: template.shapes, colors: template.colors)
        let nextIndex = sequence.count % patternLength
        let correctItem = PatternItem(
            shape: template.shapes[nextIndex],
            color: template.colors[nextIndex]
        )

        // Generate wrong options
        var options = [correctItem]
        let allShapes = PuzzleShape.allCases
        let allColors = PuzzleColor.allCases
        while options.count < 4 {
            let candidate = PatternItem(
                shape: allShapes.randomElement()!,
                color: allColors.randomElement()!
            )
            if !options.contains(candidate) {
                options.append(candidate)
            }
        }

        let correctIndex = 0
        let shuffled = options.enumerated().sorted { _, _ in Bool.random() }
        let finalOptions = shuffled.map { $0.element }
        let finalCorrectIndex = finalOptions.firstIndex(of: correctItem) ?? 0

        return PatternPuzzle(
            sequence: sequence,
            options: finalOptions,
            correctIndex: finalCorrectIndex,
            explanation: "Look at the pattern and find what repeats!"
        )
    }

    private func detectPatternLength(shapes: [PuzzleShape], colors: [PuzzleColor]) -> Int {
        for length in 1...shapes.count / 2 {
            var isPattern = true
            for i in 0..<shapes.count {
                if shapes[i] != shapes[i % length] || colors[i] != colors[i % length] {
                    isPattern = false
                    break
                }
            }
            if isPattern { return length }
        }
        return shapes.count
    }

    // MARK: - Sequence Puzzles

    private func generateSequencePuzzle(difficulty: Difficulty) -> SequencePuzzle {
        let generators: [() -> (numbers: [Int], next: Int, explanation: String)] = [
            // Count by 2s
            {
                let start = Int.random(in: 1...5)
                let nums = (0..<4).map { start + $0 * 2 }
                return (nums, start + 4 * 2, "Each number goes up by 2!")
            },
            // Count by 3s
            {
                let start = Int.random(in: 1...4)
                let nums = (0..<4).map { start + $0 * 3 }
                return (nums, start + 4 * 3, "Each number goes up by 3!")
            },
            // Count by 5s
            {
                let start = Int.random(in: 1...3) * 5
                let nums = (0..<4).map { start + $0 * 5 }
                return (nums, start + 4 * 5, "Each number goes up by 5!")
            },
            // Count by 10s
            {
                let start = Int.random(in: 1...5) * 10
                let nums = (0..<4).map { start + $0 * 10 }
                return (nums, start + 4 * 10, "Each number goes up by 10!")
            },
            // Doubling
            {
                let start = Int.random(in: 1...3)
                let nums = (0..<4).map { start * Int(pow(2.0, Double($0))) }
                return (nums, start * Int(pow(2.0, 4.0)), "Each number doubles!")
            },
            // Counting down by 2
            {
                let start = Int.random(in: 20...30)
                let nums = (0..<4).map { start - $0 * 2 }
                return (nums, start - 4 * 2, "Each number goes down by 2!")
            },
            // Add increasing amounts: +1, +2, +3, +4...
            {
                let start = Int.random(in: 1...5)
                var nums = [start]
                for i in 1..<4 {
                    nums.append(nums[i-1] + i)
                }
                return (nums, nums[3] + 4, "You add 1 more each time: +1, +2, +3, +4!")
            },
        ]

        let gen = generators.randomElement()!()

        // Generate wrong options near the correct answer
        var options = [gen.next]
        while options.count < 4 {
            let offset = Int.random(in: -5...5)
            let candidate = gen.next + offset
            if candidate != gen.next && !options.contains(candidate) && candidate > 0 {
                options.append(candidate)
            }
        }

        let shuffled = options.shuffled()
        let correctIndex = shuffled.firstIndex(of: gen.next) ?? 0

        return SequencePuzzle(
            numbers: gen.numbers,
            options: shuffled,
            correctIndex: correctIndex,
            explanation: gen.explanation
        )
    }

    // MARK: - Math Logic Puzzles

    private func generateMathLogicPuzzle(difficulty: Difficulty) -> MathLogicPuzzle {
        let templates: [(question: String, options: [String], correct: Int, explanation: String, emoji: String)] = [
            (
                "Sam has 3 apples. Mom gives him 4 more. How many apples does Sam have now?",
                ["5", "6", "7", "8"],
                2,
                "3 + 4 = 7 apples!",
                "🍎"
            ),
            (
                "There are 8 birds on a fence. 3 fly away. How many birds are left?",
                ["3", "4", "5", "6"],
                2,
                "8 - 3 = 5 birds!",
                "🐦"
            ),
            (
                "Emma has 2 bags with 3 cookies in each bag. How many cookies does she have?",
                ["4", "5", "6", "7"],
                2,
                "2 bags x 3 cookies = 6 cookies!",
                "🍪"
            ),
            (
                "A spider has 8 legs. How many legs do 2 spiders have together?",
                ["12", "14", "16", "18"],
                2,
                "8 + 8 = 16 legs!",
                "🕷️"
            ),
            (
                "Tom has 10 stickers. He gives 4 to his friend. How many does he have left?",
                ["4", "5", "6", "7"],
                2,
                "10 - 4 = 6 stickers!",
                "⭐"
            ),
            (
                "There are 5 flowers in a garden. Each flower has 2 leaves. How many leaves are there?",
                ["7", "8", "10", "12"],
                2,
                "5 flowers x 2 leaves = 10 leaves!",
                "🌸"
            ),
            (
                "Lisa has 12 crayons. She loses 5. How many crayons does she have now?",
                ["5", "6", "7", "8"],
                2,
                "12 - 5 = 7 crayons!",
                "🖍️"
            ),
            (
                "A box has 4 toys. Another box has 6 toys. How many toys are there in all?",
                ["8", "9", "10", "11"],
                2,
                "4 + 6 = 10 toys!",
                "🧸"
            ),
            (
                "Jake has 15 marbles. He gives 3 to each of his 2 friends. How many does he have left?",
                ["7", "8", "9", "10"],
                2,
                "15 - (3 x 2) = 15 - 6 = 9 marbles!",
                "🔮"
            ),
            (
                "There are 3 rows of chairs with 4 chairs in each row. How many chairs are there?",
                ["7", "10", "12", "14"],
                2,
                "3 rows x 4 chairs = 12 chairs!",
                "🪑"
            ),
            (
                "A dog has 4 legs. How many legs do 3 dogs have?",
                ["8", "10", "12", "14"],
                2,
                "3 dogs x 4 legs = 12 legs!",
                "🐕"
            ),
            (
                "You have 20 grapes. You eat 8. How many grapes are left?",
                ["10", "11", "12", "13"],
                2,
                "20 - 8 = 12 grapes!",
                "🍇"
            ),
        ]

        let template = templates.randomElement()!
        return MathLogicPuzzle(
            question: template.question,
            options: template.options,
            correctIndex: template.correct,
            explanation: template.explanation,
            emoji: template.emoji
        )
    }

    // MARK: - Spatial Puzzles

    private func generateSpatialPuzzle(difficulty: Difficulty) -> SpatialPuzzle {
        let patterns: [(grid: [[Bool]], rotated: [[Bool]], question: String, explanation: String)] = [
            // L-shape
            (
                [[true, false, false],
                 [true, false, false],
                 [true, true, false]],
                [[true, true, true],
                 [true, false, false],
                 [false, false, false]],
                "Which shape is this L-shape rotated 90 degrees?",
                "When you turn the L-shape, the long side goes along the top!"
            ),
            // T-shape
            (
                [[true, true, true],
                 [false, true, false],
                 [false, true, false]],
                [[false, false, true],
                 [true, true, true],
                 [false, false, true]],
                "Which shape is this T-shape rotated 90 degrees?",
                "The T rotates so the stem points right!"
            ),
            // Arrow pointing right
            (
                [[false, true, false],
                 [false, true, true],
                 [false, true, false]],
                [[false, false, false],
                 [true, true, true],
                 [false, true, false]],
                "Which shape shows this arrow pointing down?",
                "When the arrow turns, it points downward!"
            ),
            // Diagonal line
            (
                [[true, false, false],
                 [false, true, false],
                 [false, false, true]],
                [[false, false, true],
                 [false, true, false],
                 [true, false, false]],
                "Which shape is the mirror image of this diagonal?",
                "The mirror flips the diagonal the other way!"
            ),
        ]

        let puzzle = patterns.randomElement()!

        // Generate wrong options
        var allOptions = [puzzle.rotated]
        let rows = puzzle.grid.count
        let cols = puzzle.grid[0].count

        while allOptions.count < 4 {
            var randomGrid = [[Bool]]()
            for _ in 0..<rows {
                var row = [Bool]()
                for _ in 0..<cols {
                    row.append(Bool.random())
                }
                randomGrid.append(row)
            }
            // Make sure the random grid isn't identical to any existing option
            if !allOptions.contains(where: { $0 == randomGrid }) {
                allOptions.append(randomGrid)
            }
        }

        let shuffled = allOptions.shuffled()
        let correctIndex = shuffled.firstIndex(where: { $0 == puzzle.rotated }) ?? 0

        return SpatialPuzzle(
            question: puzzle.question,
            gridPattern: puzzle.grid,
            options: shuffled,
            correctIndex: correctIndex,
            explanation: puzzle.explanation
        )
    }

    // MARK: - Odd One Out Puzzles

    private func generateOddOneOutPuzzle(difficulty: Difficulty) -> OddOneOutPuzzle {
        let puzzles: [(question: String, items: [(emoji: String, label: String)], correct: Int, explanation: String)] = [
            (
                "Which one does NOT belong with the others?",
                [("🍎", "Apple"), ("🍌", "Banana"), ("🥕", "Carrot"), ("🍊", "Orange")],
                2,
                "A carrot is a vegetable, but the others are all fruits!"
            ),
            (
                "Which one is different from the rest?",
                [("🐕", "Dog"), ("🐈", "Cat"), ("🐠", "Fish"), ("🐇", "Rabbit")],
                2,
                "A fish lives in water, but the others live on land!"
            ),
            (
                "One of these doesn't fit. Which one?",
                [("✈️", "Airplane"), ("🚗", "Car"), ("🚂", "Train"), ("🎸", "Guitar")],
                3,
                "A guitar is a musical instrument, not a way to travel!"
            ),
            (
                "Which one doesn't belong?",
                [("🌞", "Sun"), ("🌙", "Moon"), ("⭐", "Star"), ("🌺", "Flower")],
                3,
                "A flower is on Earth, but the others are all in the sky!"
            ),
            (
                "Find the one that's different!",
                [("2", "Two"), ("7", "Seven"), ("A", "Letter A"), ("4", "Four")],
                2,
                "A is a letter, but the others are all numbers!"
            ),
            (
                "Which one doesn't go with the group?",
                [("🎹", "Piano"), ("🎺", "Trumpet"), ("🎻", "Violin"), ("📱", "Phone")],
                3,
                "A phone isn't a musical instrument like the others!"
            ),
            (
                "One of these is not like the others. Which one?",
                [("🟥", "Red"), ("🟦", "Blue"), ("🟩", "Green"), ("🔺", "Triangle")],
                3,
                "Triangle is a shape, but the others are colors!"
            ),
            (
                "Which one doesn't fit in?",
                [("👟", "Sneaker"), ("👢", "Boot"), ("🎩", "Hat"), ("🩴", "Sandal")],
                2,
                "A hat goes on your head, but the others go on your feet!"
            ),
            (
                "Find the odd one out!",
                [("🌧️", "Rain"), ("❄️", "Snow"), ("☀️", "Sunny"), ("🪨", "Rock")],
                3,
                "A rock isn't weather like the others!"
            ),
            (
                "Which doesn't belong with the group?",
                [("1+1=2", "Math"), ("3+4=7", "Math"), ("2x5=10", "Math"), ("Hello", "Word")],
                3,
                "'Hello' is a word, not a math equation like the others!"
            ),
        ]

        let puzzle = puzzles.randomElement()!
        let items = puzzle.items.map { OddOneOutItem(emoji: $0.emoji, label: $0.label) }

        return OddOneOutPuzzle(
            question: puzzle.question,
            items: items,
            correctIndex: puzzle.correct,
            explanation: puzzle.explanation
        )
    }
}
