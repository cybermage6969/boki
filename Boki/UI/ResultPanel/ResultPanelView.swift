import SwiftUI

struct ResultPanelView: View {

    @ObservedObject var viewModel: ResultPanelViewModel
    @State private var copiedTranslation = false
    @State private var copiedOriginal = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Original text section
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Label("Original", systemImage: "doc.text")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    Button {
                        copyToClipboard(viewModel.originalText)
                        copiedOriginal = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            copiedOriginal = false
                        }
                    } label: {
                        Image(systemName: copiedOriginal ? "checkmark" : "doc.on.doc")
                            .font(.caption)
                    }
                    .buttonStyle(.plain)
                    .foregroundColor(.secondary)
                    .help("Copy original text")
                }

                ScrollView {
                    Text(viewModel.originalText)
                        .font(.system(size: 13))
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxHeight: 100)
            }
            .padding()
            .background(Color(NSColor.textBackgroundColor).opacity(0.5))

            Divider()

            // Translation section
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Label("Translation", systemImage: "character.bubble")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    if !viewModel.isLoading && !viewModel.translatedText.isEmpty && !viewModel.translatedText.hasPrefix("⚠️") {
                        Button {
                            copyToClipboard(viewModel.translatedText)
                            copiedTranslation = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                copiedTranslation = false
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: copiedTranslation ? "checkmark" : "doc.on.doc")
                                Text(copiedTranslation ? "Copied" : "Copy")
                            }
                            .font(.caption)
                        }
                        .buttonStyle(.plain)
                        .foregroundColor(copiedTranslation ? .green : .accentColor)
                    }
                }

                if viewModel.isLoading {
                    HStack(spacing: 8) {
                        ProgressView()
                            .scaleEffect(0.7)
                        Text("Translating…")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 8)
                } else {
                    ScrollView {
                        Text(viewModel.translatedText)
                            .font(.system(size: 14, weight: .regular))
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxHeight: 160)
                }
            }
            .padding()
        }
        .frame(minWidth: 360, idealWidth: 460, minHeight: 200)
    }

    private func copyToClipboard(_ text: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    }
}

#Preview {
    let vm = ResultPanelViewModel()
    vm.originalText = "The quick brown fox jumps over the lazy dog."
    vm.translatedText = "快速的棕色狐狸跳过了懒惰的狗。"
    return ResultPanelView(viewModel: vm)
        .frame(width: 460, height: 300)
}
