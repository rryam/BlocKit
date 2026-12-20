import Testing
@testable import BlocKit

@Suite("BlocKit Slider Math")
struct BlocKitSliderMathTests {
    private func expectClose(_ actual: Double, _ expected: Double, accuracy: Double = 1e-12) {
        #expect(abs(actual - expected) <= accuracy, "Expected \(expected) ± \(accuracy), got \(actual)")
    }

    @Test("Endpoints map 0 to target min and 1 to target max")
    func endpoints() {
        expectClose(0.0.convert(fromRange: (0, 1), toRange: (10, 50)), 10.0)
        expectClose(1.0.convert(fromRange: (0, 1), toRange: (10, 50)), 50.0)
        expectClose(0.0.convert(fromRange: (0, 1), toRange: (0, 255)), 0.0)
        expectClose(1.0.convert(fromRange: (0, 1), toRange: (0, 255)), 255.0)
    }

    @Test("Midpoint maps linearly to target midpoint")
    func midpoint() {
        expectClose(0.5.convert(fromRange: (0, 1), toRange: (10, 50)), 30.0)
        expectClose(50.0.convert(fromRange: (20, 80), toRange: (0, 1)), 0.5)
    }

    @Test(
        "Inverted target range (100, 0) maps monotonically downward",
        arguments: [
            (0.0, 100.0),
            (0.25, 75.0),
            (0.5, 50.0),
            (0.75, 25.0),
            (1.0, 0.0),
        ]
    )
    func invertedTargetRange(input: Double, expected: Double) {
        expectClose(input.convert(fromRange: (0, 1), toRange: (100, 0)), expected)
    }

    @Test(
        "Negative source range (-50, 50) maps to (0, 1)",
        arguments: [
            (-50.0, 0.0),
            (-25.0, 0.25),
            (0.0, 0.5),
            (25.0, 0.75),
            (50.0, 1.0),
        ]
    )
    func negativeSourceRange(input: Double, expected: Double) {
        expectClose(input.convert(fromRange: (-50, 50), toRange: (0, 1)), expected)
    }

    struct RoundTripCase: Sendable {
        let value: Double
        let fromMin: Double
        let fromMax: Double
        let toMin: Double
        let toMax: Double
    }

    @Test(
        "Round-trip conversion is invertible across standard, negative, and inverted ranges",
        arguments: [
            RoundTripCase(value: 0.0, fromMin: 0.0, fromMax: 1.0, toMin: 10.0, toMax: 250.0),
            RoundTripCase(value: 0.37, fromMin: 0.0, fromMax: 1.0, toMin: 10.0, toMax: 250.0),
            RoundTripCase(value: 1.0, fromMin: 0.0, fromMax: 1.0, toMin: 10.0, toMax: 250.0),
            RoundTripCase(value: -12.5, fromMin: -50.0, fromMax: 50.0, toMin: 0.0, toMax: 1.0),
            RoundTripCase(value: 0.625, fromMin: 0.0, fromMax: 1.0, toMin: 100.0, toMax: 0.0),
            RoundTripCase(value: 42.0, fromMin: -100.0, fromMax: 100.0, toMin: 500.0, toMax: -200.0),
        ]
    )
    func roundTripInvertibility(_ c: RoundTripCase) {
        let forward = c.value.convert(fromRange: (c.fromMin, c.fromMax), toRange: (c.toMin, c.toMax))
        let roundTripped = forward.convert(fromRange: (c.toMin, c.toMax), toRange: (c.fromMin, c.fromMax))
        expectClose(roundTripped, c.value)
    }

    @Test(
        "Zero-width source range returns safe 0 fallback instead of NaN or infinity",
        arguments: [
            (0.0, 0.0, 0.0, 100.0),
            (5.0, 5.0, 10.0, 50.0),
            (-10.0, -10.0, 0.0, 1.0),
        ]
    )
    func zeroWidthSourceRangeReturnsZero(input: Double, bound: Double, toMin: Double, toMax: Double) {
        let result = input.convert(fromRange: (bound, bound), toRange: (toMin, toMax))
        #expect(result.isFinite)
        #expect(!result.isNaN)
        #expect(result == 0.0)
    }
}
