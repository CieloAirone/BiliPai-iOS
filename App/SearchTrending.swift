import Foundation

/// An entry from Bilibili's public search-square hot list.
struct SearchTrending: Identifiable, Hashable {
    let keyword: String
    let showName: String
    let icon: String
    let heat: Int

    var id: String { keyword }
    var displayName: String { showName.isEmpty ? keyword : showName }

    init?(_ json: JSON) {
        let keyword = json["keyword"].string.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !keyword.isEmpty else { return nil }
        self.keyword = keyword
        let shown = json["show_name"].string.trimmingCharacters(in: .whitespacesAndNewlines)
        showName = shown.isEmpty ? keyword : shown
        var icon = json["icon"].string.trimmingCharacters(in: .whitespacesAndNewlines)
        if icon.hasPrefix("//") { icon = "https:" + icon }
        icon = icon.replacingOccurrences(of: "http://", with: "https://")
        self.icon = icon
        heat = json["heat_score"].int
    }

    /// Parse `data.trending.list` and drop blank/duplicate keywords.
    static func parse(_ data: JSON) -> [SearchTrending] {
        var seen = Set<String>()
        return data["trending"]["list"].array
            .compactMap { SearchTrending($0) }
            .filter { seen.insert($0.keyword).inserted }
    }
}
