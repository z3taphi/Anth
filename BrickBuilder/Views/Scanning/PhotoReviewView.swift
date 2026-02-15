import SwiftUI

/// Allows users to review captured photos before processing.
struct PhotoReviewView: View {
    @Environment(\.dismiss) private var dismiss
    let images: [UIImage]
    let onProcess: () -> Void
    @State private var selectedIndex = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Main image
                TabView(selection: $selectedIndex) {
                    ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .automatic))
                .frame(maxHeight: .infinity)
                .background(.black)

                // Bottom section
                VStack(spacing: 16) {
                    // Thumbnails
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                                Image(uiImage: image)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 56, height: 56)
                                    .clipShape(RoundedRectangle(cornerRadius: 6))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 6)
                                            .stroke(selectedIndex == index ? .blue : .clear, lineWidth: 2)
                                    )
                                    .onTapGesture {
                                        selectedIndex = index
                                    }
                            }
                        }
                        .padding(.horizontal)
                    }

                    Text("\(images.count) photo(s) ready for processing")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Button {
                        onProcess()
                        dismiss()
                    } label: {
                        Label("Identify Pieces", systemImage: "sparkle.magnifyingglass")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.blue)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
                .background(.ultraThinMaterial)
            }
            .navigationTitle("Review Photos")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
