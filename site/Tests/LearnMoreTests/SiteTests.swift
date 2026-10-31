import Testing
import SwiftAstro
import SwiftAstroTesting
@testable import LearnMore

let site = makeSite(url: "https://example.com")

@Test func everyRouteRenders() async throws {
    let check = try await checkEveryRoute(site)
    #expect(check.prerendered.sorted() == [
        "/", "/export/", "/legal/", "/legal/Privacy/", "/legal/cookie/",
        "/library/", "/loading/", "/play/", "/settings/",
    ])
}

@Test func theLibraryKeepsWhatItsScriptsNeed() async throws {
    let check = try await checkEveryRoute(site)
    let html = try #require(check.html["/library/"])
    for needed in [#"id="searchInput""#, #"id="noResults""#, #"src="/assets/js/gms.js""#] {
        #expect(html.contains(needed))
    }
}

@Test func theLibraryListsEveryGameWithoutJavaScript() async throws {
    let check = try await checkEveryRoute(site)
    let html = try #require(check.html["/library/"])
    let games = try Game.all()
    #expect(games.count > 100)
    #expect(html.components(separatedBy: #"class="app-card""#).count - 1 == games.count)
    #expect(html.contains(#"href="/play/?Geometry%20Dash""#))
}

@Test func pagesLinkToEachOtherByRoute() async throws {
    let check = try await checkEveryRoute(site)
    let home = try #require(check.html["/"])
    #expect(home.contains(#"href="/legal/""#))
    #expect(!home.contains("<script>"))
}

// Hosts such as `serve` and Netlify redirect index.html URLs, and some of them lose the query
// that names the game, which sends the player back to the library.
@Test func gameLinksUseTheCanonicalPlayURL() async throws {
    let check = try await checkEveryRoute(site)
    let home = try #require(check.html["/"])
    #expect(home.contains(#"href="/play/?Slope""#))
    #expect(!home.contains("/play/index.html"))
}
