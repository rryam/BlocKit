import SwiftUI
import Testing
@testable import BlocKit

@MainActor
@Suite("BlocKit ControlView")
struct BlocKitControlViewTests {
    @Test("ControlView guards against zero or negative hapticRange without trapping")
    func zeroOrNegativeHapticRangeDoesNotTrap() {
        let zeroRange = ControlView(.constant(0.5), step: 255, range: 0)
        #expect(zeroRange.shouldTriggerHaptic(for: 0.5, previousRounded: 0) == nil)

        let negativeRange = ControlView(.constant(0.5), step: 255, range: -5)
        #expect(negativeRange.shouldTriggerHaptic(for: 0.5, previousRounded: 0) == nil)
    }

    @Test("ControlView guards against zero or negative step on increment and decrement")
    func zeroOrNegativeStepGuardsDivisionByZero() {
        for invalidStep in [0.0, -10.0] {
            let control = ControlView(.constant(0.5), step: invalidStep, range: 10)
            #expect(control.nextIncrementedValue(from: 0.5) == nil)
            #expect(control.nextDecrementedValue(from: 0.5) == nil)
            #expect(control.shouldTriggerHaptic(for: 0.5, previousRounded: 0) == nil)
        }
    }

    @Test("ControlView increments, decrements, and triggers haptics normally for positive step and range")
    func normalStepAndHapticBehavior() throws {
        let control = ControlView(.constant(0.5), step: 100, range: 10)

        let incremented = try #require(control.nextIncrementedValue(from: 0.5))
        #expect(abs(incremented - 0.51) < 1e-12)

        let decremented = try #require(control.nextDecrementedValue(from: 0.5))
        #expect(abs(decremented - 0.49) < 1e-12)

        #expect(control.nextIncrementedValue(from: 1.0) == nil)
        #expect(control.nextDecrementedValue(from: 0.0) == nil)

        #expect(control.shouldTriggerHaptic(for: 0.2, previousRounded: 0) == 20)
        #expect(control.shouldTriggerHaptic(for: 0.2, previousRounded: 20) == nil)
        #expect(control.shouldTriggerHaptic(for: 0.23, previousRounded: 20) == nil)
    }

    @Test("ControlView renders with showText true and false")
    func rendersShowTextToggle() throws {
        let withText = ImageRenderer(content: ControlView(.constant(0.5), showText: true, color: .red))
        let withoutText = ImageRenderer(content: ControlView(.constant(0.5), showText: false, color: .red))
        withText.proposedSize = ProposedViewSize(width: 240, height: nil)
        withoutText.proposedSize = ProposedViewSize(width: 240, height: nil)

        let imageWithText = try #require(withText.cgImage)
        let imageWithoutText = try #require(withoutText.cgImage)
        #expect(imageWithText.height > imageWithoutText.height)
    }
}
