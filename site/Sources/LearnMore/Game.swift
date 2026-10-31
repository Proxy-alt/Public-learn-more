import Foundation
import SwiftAstro

/// A game from index.json at the repository's root, which the player also reads at /index.json.
struct Game: Decodable, Sendable {
    let name: String
    let imageSrc: String
    let tags: String?
    let OnOtherServer: Bool?

    static func all() throws -> [Game] {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let data = try Data(contentsOf: root.appending(path: "index.json"))
        return try JSONDecoder().decode([Game].self, from: data)
    }

    var imageURL: String {
        OnOtherServer == true ? "https://hypackelcloudflare.pages.dev" + imageSrc : imageSrc
    }

    var playURL: String {
        Route.play.path + "?" + (name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? name)
    }
}
