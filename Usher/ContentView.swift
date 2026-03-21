import SwiftUI
import AppKit

enum ViewMode: String, CaseIterable {
    case categories = "Categories"
    case applications = "Applications"
}

struct ContentView: View {
    @State private var viewMode: ViewMode = .categories
    @State private var selectedCategory = "Documents"
    @State private var selectedAppBundleID: String?
    @State private var searchText = ""
    @State private var refreshID = UUID()
    @State private var showingBulkPicker = false

    private var filteredExtensions: [FileExtension] {
        let base: [FileExtension]
        switch viewMode {
        case .categories:
            base = FileExtension.common.filter { $0.category == selectedCategory }
        case .applications:
            if let appID = selectedAppBundleID {
                base = FileExtension.extensions(defaultingTo: appID)
            } else {
                base = []
            }
        }
        if searchText.isEmpty { return base }
        return base.filter { $0.id.localizedCaseInsensitiveContains(searchText) }
    }

    private var apps: [AppInfo] {
        FileExtension.defaultApps
    }

    var body: some View {
        HSplitView {
            // Sidebar
            VStack(alignment: .leading, spacing: 0) {
                Picker("", selection: $viewMode) {
                    ForEach(ViewMode.allCases, id: \.self) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 12)
                .padding(.top, 12)
                .padding(.bottom, 8)

                switch viewMode {
                case .categories:
                    List(FileExtension.categories, id: \.self, selection: $selectedCategory) { category in
                        Label(category, systemImage: iconForCategory(category))
                    }
                    .listStyle(.sidebar)

                case .applications:
                    List(apps, selection: $selectedAppBundleID) { app in
                        HStack(spacing: 8) {
                            Image(nsImage: app.icon)
                            Text(app.name)
                                .lineLimit(1)
                        }
                        .tag(app.bundleID)
                    }
                    .listStyle(.sidebar)
                }

                Text("v\(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.2")")
                    .font(.caption2)
                    .foregroundStyle(.secondary.opacity(0.6))
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)
                    .padding(.top, 4)
            }
            .frame(width: 190)

            // Main content
            VStack(spacing: 0) {
                // Search bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    TextField("Filter extensions...", text: $searchText)
                        .textFieldStyle(.plain)
                }
                .padding(8)
                .background(.quaternary)
                .clipShape(.rect(cornerRadius: 8))
                .padding([.horizontal, .top], 12)

                let exts = filteredExtensions
                if exts.isEmpty {
                    Spacer()
                    Text(emptyMessage)
                        .foregroundStyle(.secondary)
                    Spacer()
                } else {
                    // Bulk action bar
                    HStack {
                        Text("\(exts.count) extensions")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Spacer()

                        Button(bulkButtonLabel) {
                            showingBulkPicker = true
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                        .popover(isPresented: $showingBulkPicker, arrowEdge: .bottom) {
                            BulkAppPickerView(
                                extensions: exts,
                                title: bulkPickerTitle,
                                isPresented: $showingBulkPicker,
                                onChanged: { refreshID = UUID() }
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 4)

                    // Extension list
                    List {
                        ForEach(exts) { ext in
                            ExtensionRow(ext: ext, showCategory: viewMode == .applications, onChanged: { refreshID = UUID() })
                                .id("\(ext.id)-\(refreshID)")
                        }
                    }
                    .listStyle(.inset)
                }
            }
        }
        .frame(minWidth: 700, minHeight: 450)
        .frame(width: 800, height: 500)
    }

    private var bulkButtonLabel: String {
        switch viewMode {
        case .categories: return "Set all to..."
        case .applications: return "Replace all with..."
        }
    }

    private var bulkPickerTitle: String {
        switch viewMode {
        case .categories: return "Set all \(selectedCategory) to:"
        case .applications:
            if let appID = selectedAppBundleID,
               let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: appID) {
                let name = FileManager.default.displayName(atPath: url.path)
                    .replacingOccurrences(of: ".app", with: "")
                return "Replace \(name) with:"
            }
            return "Replace with:"
        }
    }

    private var emptyMessage: String {
        switch viewMode {
        case .categories: return "No extensions found"
        case .applications: return selectedAppBundleID == nil ? "Select an app from the sidebar" : "No extensions found"
        }
    }

    private func iconForCategory(_ category: String) -> String {
        switch category {
        case "Documents": return "doc.text"
        case "Images": return "photo"
        case "Video": return "film"
        case "Audio": return "music.note"
        case "Code": return "chevron.left.forwardslash.chevron.right"
        case "Web": return "globe"
        case "Config": return "gearshape"
        case "Data": return "cylinder"
        case "Docs": return "text.book.closed"
        case "Archives": return "archivebox"
        default: return "folder"
        }
    }
}

struct ExtensionRow: View {
    let ext: FileExtension
    var showCategory: Bool = false
    let onChanged: () -> Void

    @State private var showingPicker = false

    var body: some View {
        HStack {
            Text(ext.displayName)
                .font(.system(.body, design: .monospaced))
                .fontWeight(.medium)
                .frame(width: 80, alignment: .leading)

            if let utType = ext.utType {
                let description = utType.localizedDescription ?? ""
                let isDynamic = utType.identifier.hasPrefix("dyn.")
                Text(isDynamic ? ext.id.uppercased() + " file" : description)
                    .foregroundStyle(.secondary)
                    .font(.caption)
                    .frame(width: 140, alignment: .leading)
                    .lineLimit(1)
            }

            if showCategory {
                Text(ext.category)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.secondary.opacity(0.12))
                    .clipShape(.rect(cornerRadius: 4))
            }

            Spacer()

            if let bundleID = ext.defaultAppBundleID,
               let appURL = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) {
                let icon = NSWorkspace.shared.icon(forFile: appURL.path)
                let appName = FileManager.default.displayName(atPath: appURL.path)
                    .replacingOccurrences(of: ".app", with: "")

                HStack(spacing: 6) {
                    Image(nsImage: {
                        let img = icon
                        img.size = NSSize(width: 18, height: 18)
                        return img
                    }())
                    Text(appName)
                        .font(.callout)
                }
            } else {
                Text("None")
                    .foregroundStyle(.secondary)
                    .font(.callout)
            }

            Button("Change") {
                showingPicker = true
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .popover(isPresented: $showingPicker, arrowEdge: .trailing) {
                AppPickerView(ext: ext, isPresented: $showingPicker, onChanged: onChanged)
            }
        }
        .padding(.vertical, 2)
    }
}

struct AppPickerView: View {
    let ext: FileExtension
    @Binding var isPresented: Bool
    let onChanged: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Open .\(ext.id) with:")
                .font(.headline)
                .padding(.bottom, 4)

            let apps = ext.availableApps
            if apps.isEmpty {
                Text("No apps available")
                    .foregroundStyle(.secondary)
            } else {
                ScrollView {
                    VStack(spacing: 2) {
                        ForEach(apps, id: \.bundleID) { app in
                            let isCurrent = app.bundleID == ext.defaultAppBundleID
                            Button(action: {
                                ext.setDefault(bundleID: app.bundleID)
                                onChanged()
                                isPresented = false
                            }) {
                                HStack(spacing: 8) {
                                    Image(nsImage: app.icon)
                                    Text(app.name)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    if isCurrent {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.tint)
                                    }
                                }
                                .contentShape(Rectangle())
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                            }
                            .buttonStyle(.plain)
                            .background(isCurrent ? Color.accentColor.opacity(0.1) : Color.clear)
                            .clipShape(.rect(cornerRadius: 4))
                        }
                    }
                }
                .frame(maxHeight: 300)
            }
        }
        .padding(12)
        .frame(width: 250)
    }
}

struct BulkAppPickerView: View {
    let extensions: [FileExtension]
    let title: String
    @Binding var isPresented: Bool
    let onChanged: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .padding(.bottom, 4)

            let apps = FileExtension.allAvailableApps(for: extensions)
            if apps.isEmpty {
                Text("No apps available")
                    .foregroundStyle(.secondary)
            } else {
                ScrollView {
                    VStack(spacing: 2) {
                        ForEach(apps, id: \.bundleID) { app in
                            Button(action: {
                                FileExtension.setDefaultForAll(extensions, bundleID: app.bundleID)
                                onChanged()
                                isPresented = false
                            }) {
                                HStack(spacing: 8) {
                                    Image(nsImage: app.icon)
                                    Text(app.name)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                .contentShape(Rectangle())
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .frame(maxHeight: 300)
            }
        }
        .padding(12)
        .frame(width: 270)
    }
}
