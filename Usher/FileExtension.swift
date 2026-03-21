import Foundation
import UniformTypeIdentifiers
import AppKit

struct FileExtension: Identifiable {
    let id: String  // the extension itself
    let category: String
    let utType: UTType?

    var displayName: String { ".\(id)" }

    init(_ ext: String, category: String) {
        self.id = ext
        self.category = category
        self.utType = UTType(filenameExtension: ext)
    }

    var defaultAppBundleID: String? {
        guard let utType else { return nil }
        return LSCopyDefaultRoleHandlerForContentType(
            utType.identifier as CFString,
            LSRolesMask.all
        )?.takeRetainedValue() as String?
    }

    var availableApps: [(bundleID: String, name: String, icon: NSImage)] {
        guard let utType else { return [] }

        var allBundleIDs = Set<String>()

        // Handlers for the specific type and its supertypes
        var typesToQuery: [UTType] = [utType]
        typesToQuery.append(contentsOf: utType.supertypes)

        // For text-based categories, also include all plain-text and source-code editors
        let textCategories: Set<String> = ["Code", "Web", "Config", "Data", "Docs"]
        if textCategories.contains(category) {
            typesToQuery.append(.plainText)
            typesToQuery.append(.sourceCode)
        }

        for type in typesToQuery {
            let handlers = LSCopyAllRoleHandlersForContentType(
                type.identifier as CFString,
                LSRolesMask.all
            )?.takeRetainedValue() as? [String] ?? []
            for h in handlers {
                allBundleIDs.insert(h.lowercased())
            }
        }

        return allBundleIDs.compactMap { bundleID in
            guard let url = NSWorkspace.shared.urlForApplication(
                withBundleIdentifier: bundleID
            ) else { return nil }
            let name = FileManager.default.displayName(atPath: url.path)
                .replacingOccurrences(of: ".app", with: "")
            let icon = NSWorkspace.shared.icon(forFile: url.path)
            icon.size = NSSize(width: 20, height: 20)
            return (bundleID, name, icon)
        }
        .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    func setDefault(bundleID: String) {
        guard let utType else { return }
        LSSetDefaultRoleHandlerForContentType(
            utType.identifier as CFString,
            LSRolesMask.all,
            bundleID as CFString
        )
    }

    static let common: [FileExtension] = [
        // Documents
        FileExtension("pdf", category: "Documents"),
        FileExtension("txt", category: "Documents"),
        FileExtension("rtf", category: "Documents"),
        FileExtension("doc", category: "Documents"),
        FileExtension("docx", category: "Documents"),
        FileExtension("xls", category: "Documents"),
        FileExtension("xlsx", category: "Documents"),
        FileExtension("ppt", category: "Documents"),
        FileExtension("pptx", category: "Documents"),
        // Images
        FileExtension("jpg", category: "Images"),
        FileExtension("jpeg", category: "Images"),
        FileExtension("png", category: "Images"),
        FileExtension("gif", category: "Images"),
        FileExtension("svg", category: "Images"),
        FileExtension("webp", category: "Images"),
        FileExtension("heic", category: "Images"),
        FileExtension("tiff", category: "Images"),
        FileExtension("ico", category: "Images"),
        // Video
        FileExtension("mp4", category: "Video"),
        FileExtension("m4v", category: "Video"),
        FileExtension("mov", category: "Video"),
        FileExtension("avi", category: "Video"),
        FileExtension("mpg", category: "Video"),
        FileExtension("mpeg", category: "Video"),
        FileExtension("wmv", category: "Video"),
        FileExtension("flv", category: "Video"),
        FileExtension("m2ts", category: "Video"),
        FileExtension("3gs", category: "Video"),
        FileExtension("mkv", category: "Video"),
        FileExtension("webm", category: "Video"),
        // Audio
        FileExtension("mp3", category: "Audio"),
        FileExtension("wav", category: "Audio"),
        FileExtension("aac", category: "Audio"),
        FileExtension("flac", category: "Audio"),
        FileExtension("aiff", category: "Audio"),
        FileExtension("wma", category: "Audio"),
        FileExtension("caf", category: "Audio"),
        // Code — Languages
        FileExtension("js", category: "Code"),
        FileExtension("ts", category: "Code"),
        FileExtension("py", category: "Code"),
        FileExtension("swift", category: "Code"),
        FileExtension("rs", category: "Code"),
        FileExtension("go", category: "Code"),
        FileExtension("rb", category: "Code"),
        FileExtension("java", category: "Code"),
        FileExtension("kt", category: "Code"),
        FileExtension("c", category: "Code"),
        FileExtension("cpp", category: "Code"),
        FileExtension("h", category: "Code"),
        FileExtension("cs", category: "Code"),
        FileExtension("php", category: "Code"),
        FileExtension("lua", category: "Code"),
        FileExtension("zig", category: "Code"),
        FileExtension("ex", category: "Code"),
        FileExtension("r", category: "Code"),
        FileExtension("sh", category: "Code"),
        // Code — Web/Frontend
        FileExtension("html", category: "Web"),
        FileExtension("css", category: "Web"),
        FileExtension("jsx", category: "Web"),
        FileExtension("tsx", category: "Web"),
        FileExtension("vue", category: "Web"),
        FileExtension("svelte", category: "Web"),
        FileExtension("scss", category: "Web"),
        FileExtension("sass", category: "Web"),
        FileExtension("less", category: "Web"),
        FileExtension("graphql", category: "Web"),
        // Config/DevOps
        FileExtension("json", category: "Config"),
        FileExtension("jsonl", category: "Config"),
        FileExtension("xml", category: "Config"),
        FileExtension("yaml", category: "Config"),
        FileExtension("yml", category: "Config"),
        FileExtension("toml", category: "Config"),
        FileExtension("env", category: "Config"),
        FileExtension("ini", category: "Config"),
        FileExtension("tf", category: "Config"),
        FileExtension("hcl", category: "Config"),
        FileExtension("plist", category: "Config"),
        // Data
        FileExtension("sql", category: "Data"),
        FileExtension("proto", category: "Data"),
        FileExtension("parquet", category: "Data"),
        FileExtension("csv", category: "Data"),
        FileExtension("tsv", category: "Data"),
        // Docs/Markup
        FileExtension("md", category: "Docs"),
        FileExtension("mdx", category: "Docs"),
        FileExtension("rst", category: "Docs"),
        FileExtension("tex", category: "Docs"),
        FileExtension("log", category: "Docs"),
        // Archives
        FileExtension("zip", category: "Archives"),
        FileExtension("tar", category: "Archives"),
        FileExtension("gz", category: "Archives"),
        FileExtension("rar", category: "Archives"),
        FileExtension("7z", category: "Archives"),
    ]

    static var categories: [String] {
        let seen = NSMutableOrderedSet()
        for ext in common {
            seen.add(ext.category)
        }
        return seen.array as! [String]
    }

    /// All unique apps that are the default handler for at least one common extension.
    static var defaultApps: [AppInfo] {
        var seen = Set<String>()
        var apps: [AppInfo] = []
        for ext in common {
            guard let bundleID = ext.defaultAppBundleID?.lowercased() else { continue }
            if seen.contains(bundleID) { continue }
            seen.insert(bundleID)
            guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else { continue }
            let name = FileManager.default.displayName(atPath: url.path)
                .replacingOccurrences(of: ".app", with: "")
            let icon = NSWorkspace.shared.icon(forFile: url.path)
            icon.size = NSSize(width: 20, height: 20)
            apps.append(AppInfo(bundleID: bundleID, name: name, icon: icon))
        }
        return apps.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    /// Extensions where this bundle ID is the current default.
    static func extensions(defaultingTo bundleID: String) -> [FileExtension] {
        common.filter { $0.defaultAppBundleID?.lowercased() == bundleID.lowercased() }
    }

    /// Union of all available apps across a set of extensions.
    static func allAvailableApps(for extensions: [FileExtension]) -> [(bundleID: String, name: String, icon: NSImage)] {
        var seen = Set<String>()
        var result: [(bundleID: String, name: String, icon: NSImage)] = []
        for ext in extensions {
            for app in ext.availableApps {
                let key = app.bundleID.lowercased()
                if !seen.contains(key) {
                    seen.insert(key)
                    result.append(app)
                }
            }
        }
        return result.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    /// Set default app for multiple extensions at once.
    static func setDefaultForAll(_ extensions: [FileExtension], bundleID: String) {
        for ext in extensions {
            ext.setDefault(bundleID: bundleID)
        }
    }
}

struct AppInfo: Identifiable, Hashable {
    let bundleID: String
    let name: String
    let icon: NSImage
    var id: String { bundleID }

    static func == (lhs: AppInfo, rhs: AppInfo) -> Bool { lhs.bundleID == rhs.bundleID }
    func hash(into hasher: inout Hasher) { hasher.combine(bundleID) }
}
