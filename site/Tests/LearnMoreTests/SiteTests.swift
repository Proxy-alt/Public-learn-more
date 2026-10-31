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
    for needed in [#"id="app-list""#, #"id="searchInput""#, #"src="/assets/js/gms.js""#] {
        #expect(html.contains(needed))
    }
}

@Test func pagesLinkToEachOtherByRoute() async throws {
    let check = try await checkEveryRoute(site)
    let home = try #require(check.html["/"])
    #expect(home.contains(#"href="/legal/""#))
    #expect(!home.contains("<script>"))
}
