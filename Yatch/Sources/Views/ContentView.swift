import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image(systemName: "sailboat.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(.blue.gradient)

                Text("Yatch")
                    .font(.largeTitle.bold())

                Text("Welcome aboard")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
            .padding()
            .navigationTitle("Yatch")
        }
    }
}

#Preview {
    ContentView()
}
