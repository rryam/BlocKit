import SwiftUI
import Testing
@testable import BlocKit

@MainActor
@Suite("BlocKit iOS 18 View Rendering")
struct BlocKitViewRenderingTests {
    private func expectRenders<V: View>(
        _ view: V,
        size: CGSize = CGSize(width: 240, height: 64)
    ) throws {
        let renderer = ImageRenderer(content: view)
        renderer.proposedSize = ProposedViewSize(size)
        let image = try #require(renderer.cgImage)
        #expect(image.width > 0)
        #expect(image.height > 0)
    }

    @Test("PrimaryButton renders non-empty image")
    func rendersPrimaryButton() throws {
        try expectRenders(PrimaryButton("Evaluate", {}))
    }

    @Test("PrimaryGradientButton renders non-empty image")
    func rendersPrimaryGradientButton() throws {
        try expectRenders(PrimaryGradientButton("Next", .blue, {}))
    }

    @Test("SecondaryButton renders enabled and disabled states")
    func rendersSecondaryButton() throws {
        try expectRenders(SecondaryButton("Try Again", {}))
        try expectRenders(SecondaryButton("Try Again", {}).disabled(true))
    }

    @Test(
        "SecondaryGradientButton renders enabled and disabled states",
        arguments: [false, true]
    )
    func rendersSecondaryGradientButton(disabled: Bool) throws {
        try expectRenders(
            SecondaryGradientButton(title: "Show Score", color: .blue, disabled: disabled, {})
        )
    }

    @Test(
        "WideStepperButton renders plus/minus across enabled/disabled conditions",
        arguments: [
            (StepperButtonImage.plus, true),
            (StepperButtonImage.plus, false),
            (StepperButtonImage.minus, true),
            (StepperButtonImage.minus, false),
        ]
    )
    func rendersWideStepperButton(symbol: StepperButtonImage, condition: Bool) throws {
        try expectRenders(
            WideStepperButton(condition: condition, color: .red, systemName: symbol, action: {}),
            size: CGSize(width: 64, height: 64)
        )
    }

    @Test(
        "WideStepper renders at boundary and midpoint values",
        arguments: [0.0, 0.5, 1.0]
    )
    func rendersWideStepper(value: Double) throws {
        try expectRenders(
            WideStepper(
                .constant(value),
                color: .green,
                onIncrement: {},
                onDecrement: {},
                content: {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.green.opacity(0.2))
                        .frame(height: 32)
                }
            )
        )
    }

    @Test(
        "BoxView renders target and yours headers",
        arguments: [BoxHeaderType.target, BoxHeaderType.yours]
    )
    func rendersBoxView(header: BoxHeaderType) throws {
        try expectRenders(
            BoxView(header, Color.orange) {
                Text("Preview")
                    .foregroundStyle(.white)
            },
            size: CGSize(width: 240, height: 140)
        )
    }
}
