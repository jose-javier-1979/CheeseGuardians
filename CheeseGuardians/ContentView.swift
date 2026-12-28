import SwiftUI

struct ContentView: View {
    @State private var cheese = CloudGeneratedRule.initial

    var body: some View {
        VStack(spacing: 24) {
            Text("CheeseGuardians · Cloud experiment")
                .font(.headline)
            Text("Cheese: \(cheese)")
                .monospacedDigit()
                .accessibilityIdentifier("cg.balance")
            Button("Collect cheese") {
                cheese = CloudGeneratedRule.collect(cheese)
            }
            .accessibilityIdentifier("cg.collect")
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}
