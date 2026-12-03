import HandheldKit
import SwiftUI

struct FilesView: View {
    let path: String, title: String
    @Environment(AppModel.self) private var app
    @State private var entries: [FileEntry] = []
    @State private var loading = true
    @State private var error: String?
    @State private var reading: FileEntry?
    var body: some View {
        List(entries) { e in
            if e.isDirectory {
                NavigationLink {
                    FilesView(path: e.path, title: e.name)
                } label: {
                    Label(e.name, systemImage: "folder.fill")
                }
            } else {
                Button {
                    reading = e
                } label: {
                    LabeledContent {
                        Text(e.size.formatted(.byteCount(style: .file)))
                    } label: {
                        Label(e.name, systemImage: "doc").lineLimit(1)
                    }
                }
                .tint(.primary)
            }
        }
        .overlay {
            if let error {
                ContentUnavailableView(
                    "Couldn’t open this folder", systemImage: "folder.badge.questionmark", description: Text(error))
            } else if entries.isEmpty {
                if loading && !app.isDemo {
                    ProgressView()
                } else {
                    ContentUnavailableView("Empty", systemImage: "folder")
                }
            }
        }
        .navigationTitle(title).navigationBarTitleDisplayMode(.inline)
        .task { await load() }.refreshable { await load() }
        .sheet(item: $reading) { FileReader(entry: $0) }
    }

    private func load() async {
        guard let api = app.api else {
            loading = false
            return
        }
        do {
            entries = try await api.list(path)
            error = nil
        } catch { if !error.isCancellation { self.error = error.friendly } }
        loading = false
    }
}

struct FileReader: View {
    let entry: FileEntry
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State private var text: String?
    @State private var image: UIImage?
    @State private var error: String?
    private var isImage: Bool {
        ["png", "jpg", "jpeg", "gif", "webp"].contains((entry.name as NSString).pathExtension.lowercased())
    }

    private var isMarkdown: Bool { entry.name.lowercased().hasSuffix(".md") }
    var body: some View {
        NavigationStack {
            ScrollView {
                if let image {
                    Image(uiImage: image).resizable().scaledToFit()
                } else if let text {
                    Group {
                        if isMarkdown {
                            MarkdownView(blocks: Markdown.parse(text))
                        } else {
                            Text(text)
                                .font(.callout.monospaced())
                                .textSelection(.enabled)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                } else if let error {
                    ContentUnavailableView(
                        "Can’t preview this file", systemImage: "doc.questionmark", description: Text(error))
                } else {
                    ProgressView().padding(60)
                }
            }
            .navigationTitle(entry.name).navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
                if let text { ToolbarItem(placement: .topBarLeading) { ShareLink(item: text) } }
            }
        }
        .task {
            guard let api = app.api else { return }
            do {
                if isImage, let d = try await api.media(entry.path) {
                    image = UIImage(data: d)
                } else {
                    let v = try await api.call("GET", "/api/fs/read-text", query: ["path": entry.path])
                    if v["binary"].bool == true { error = "It isn’t a text file." } else { text = v["text"].string }
                }
            } catch { self.error = error.friendly }
        }
    }
}
