import Foundation
import SwiftAstro

/// A game on the landing page, linking to the player.
struct FeaturedGame: Sendable {
    let name: String
    let image: String

    static let all = [
        FeaturedGame(name: "Slope", image: "/files/slope/splash.png"),
        FeaturedGame(name: "PolyTrack", image: "/files/polytrack/splash.png"),
        FeaturedGame(name: "1v1.lol", image: "/files/1v1lol/splash.png"),
        FeaturedGame(name: "Monkey Mart", image: "/files/monkeymart/file/bg_loading.png"),
        FeaturedGame(name: "Snow Rider 3D", image: "/files/snowrider-3d/splash.jpg"),
        FeaturedGame(name: "Cookie Clicker", image: "/files/cookieclicker/game/splash.png"),
    ]

    var playURL: String {
        Route.play.path + "?" + (name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? name)
    }
}

struct HomePage: PrerenderedPage {
    var meta: PageMeta {
        PageMeta(title: "Home | Hypackel", description: "Welcome to Hypackel, your best option for unblocked games on the internet.").exactTitle()
    }

    var content: some HTML {
        div(.class("hero")) {
            div(.class("hero-copy")) {
                h1 { "Over 100 games, ready to play in your browser" }
                p(.class("lead")) { "Hypackel Lite is your best option for unblocked games on the internet. Nothing to install." }
                div(.class("actions")) {
                    Link(to: Route.library) { "Browse all games" }.attributes(.class("button primary large"))
                }
            }
            ul(.class("game-mosaic")) {
                for game in FeaturedGame.all {
                    li {
                        a(.class("game-tile"), .href(game.playURL)) {
                            img(.src(game.image), .alt(""), .custom(name: "width", value: "320"), .custom(name: "height", value: "200"))
                            span { game.name }
                        }
                    }
                }
            }
        }
        section(.class("requested")) {
            div(.class("section-head")) {
                h2 { "Recently requested" }
                p(.class("muted")) {
                    "Want a game added? Email "
                    ExternalLink("mailto:samrokcen@gmail.com") { "samrokcen@gmail.com" }
                    "."
                }
            }
            ul(.class("request-list")) {
                li {
                    a(.href("/files/tanuki-sunset/index.html")) {
                        img(.src("/files/tanuki-sunset/favicon.png"), .alt(""), .custom(name: "width", value: "48"), .custom(name: "height", value: "48"))
                        "Tanuki Sunset"
                    }
                }
                li {
                    a(.href("/files/resent-client/index.html")) {
                        img(.src("/files/resent-client/communityIcon_pq26dp829f9b1.jpeg"), .alt(""), .custom(name: "width", value: "48"), .custom(name: "height", value: "48"))
                        "Resent Client"
                    }
                }
            }
        }
        div(.class("notice")) {
            h2 { "English Writing Journal has moved" }
            p(.class("muted")) {
                "The old journal was blocked. "
                ExternalLink("https://docs.google.com/document/d/17ZuzqlWf6KESTwROJMNQ_x52Ob-cvuM5YWL-GU_rZtc/edit?tab=t.3t8l6tv2t8f0") { "Request access to the new one" }
                "."
            }
        }
        SiteScripts()
        Script(src: PublicAsset.globalPrivacyControlJs.href)
    }

    static func routes(in site: Site<Route>) -> [Route] { [.home] }
    static func load(_ route: Route, in context: PrerenderContext<Route>) -> HomePage { HomePage() }
}

struct LibraryPage: PrerenderedPage {
    let games: [Game]

    var meta: PageMeta {
        PageMeta(title: "Games | Hypackel", description: "Browse and search the Hypackel games library.").exactTitle()
    }

    private func arrow(_ path: String) -> RawHTML {
        RawHTML(unsafe: #"<svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="\#(path)"></path></svg>"#)
    }

    var content: some HTML {
        // gms.js reveals this when the browser has saved games to show.
        section(.class("recent"), .custom(name: "hidden", value: "")) {
            h2 { "Jump back in" }
            div(.class("recent-row")) {
                button(.class("prev-button"), .custom(name: "hidden", value: ""), .custom(name: "aria-label", value: "Scroll back")) {
                    arrow("M19.5 12h-15m0 0l6.75 6.75M4.5 12l6.75-6.75")
                }
                button(.class("next-button"), .custom(name: "aria-label", value: "Scroll forward")) {
                    arrow("M4.5 12h15m0 0l-6.75 6.75M19.5 12l-6.75-6.75")
                }
                div(.id("recentPlaysContainer")) {}
            }
        }
        AdSlot(slot: "5552399251", responsive: true)
        div {
            div(.class("library-head")) {
                h1 {
                    "Games"
                    span(.class("game-count")) { String(games.count) }
                }
                // Search needs JavaScript, so gms.js reveals it.
                input(
                    .custom(name: "type", value: "search"), .class("search"), .id("searchInput"), .custom(name: "hidden", value: ""),
                    .custom(name: "placeholder", value: "Search games or tags…"), .custom(name: "aria-label", value: "Search games or tags"),
                    .custom(name: "autocomplete", value: "off")
                )
            }
            div(.id("app-list"), .class("library-games")) {
                for game in games {
                    a(.class("app-card"), .href(game.playURL), .custom(name: "data-name", value: game.name), .custom(name: "data-tags", value: game.tags ?? "")) {
                        img(.class("app-image"), .src(game.imageURL), .alt(""), .custom(name: "loading", value: "lazy"), .custom(name: "width", value: "320"), .custom(name: "height", value: "200"))
                        h2(.class("gms-title")) { game.name }
                    }
                }
            }
            p(.id("noResults"), .class("muted"), .custom(name: "role", value: "status"), .custom(name: "hidden", value: "")) { "No games match your search. Try a different name or tag." }
        }
        AdSlot(slot: "5850500894", responsive: true)
        SiteScripts()
        Script(src: "/assets/js/gms.js")
    }

    static func routes(in site: Site<Route>) -> [Route] { [.library] }
    static func load(_ route: Route, in context: PrerenderContext<Route>) throws -> LibraryPage {
        LibraryPage(games: try Game.all())
    }
}

/// Tells visitors with JavaScript turned off why part of a page does nothing.
struct NeedsJavaScript: HTML, Sendable {
    let feature: String

    var body: some HTML {
        noscript { p(.class("warning")) { "\(feature) need JavaScript. Turn it on in your browser to use them." } }
    }
}

struct AdSlot: HTML, Sendable {
    let slot: String
    var format = "auto"
    var responsive = false

    var body: some HTML {
        div {
            if responsive {
                ins(.class("adsbygoogle"), .custom(name: "data-ad-client", value: "ca-pub-7128870281959256"), .custom(name: "data-ad-slot", value: slot), .custom(name: "data-ad-format", value: format), .custom(name: "data-full-width-responsive", value: "true")) {}
            } else {
                ins(.class("adsbygoogle"), .custom(name: "data-ad-client", value: "ca-pub-7128870281959256"), .custom(name: "data-ad-slot", value: slot), .custom(name: "data-ad-format", value: format)) {}
            }
            Shared.adSlot
        }
    }
}

struct SettingsPage: PrerenderedPage {
    var meta: PageMeta {
        PageMeta(title: "Settings | Hypackel", description: "Change how Hypackel opens and appears in your browser.").exactTitle()
    }

    var content: some HTML {
        h1 { "Settings" }
        NeedsJavaScript(feature: "These settings")
        div(.class("settings")) {
            section(.class("setting")) {
                h2 { "about:blank" }
                label(.class("switch-row")) {
                    span(.class("muted")) { "Open the site in an about:blank tab, which doesn't appear in search history." }
                    input(.custom(name: "type", value: "checkbox"), .id("open_blank"))
                }
            }
            section(.class("setting")) {
                h2 { "Tab cloak" }
                p(.class("muted")) { "Changes this tab's title and icon. If you're in about:blank, reopen the site after changing it." }
                div(.id("tab")) { div(.id("tabCloakButtons")) {} }
            }
            section(.class("setting")) {
                h2 { "Your data" }
                p(.class("muted")) { "Move your saved data to another computer." }
                div(.class("actions")) {
                    Link(to: Route.export) { "Export or import data" }.attributes(.class("button"))
                }
            }
        }
        Script(src: "/assets/js/gtag.js")
        Script(src: "/assets/js/settings.js")
        Script(src: "/assets/js/script.js")
    }

    static func routes(in site: Site<Route>) -> [Route] { [.settings] }
    static func load(_ route: Route, in context: PrerenderContext<Route>) -> SettingsPage { SettingsPage() }
}

struct ExportPage: PrerenderedPage {
    var meta: PageMeta {
        PageMeta(title: "Hypackel Takeout", description: "Export your Hypackel data to a file.").exactTitle()
    }

    var content: some HTML {
        div(.class("prose")) {
            h1 { "Hypackel Takeout" }
            NeedsJavaScript(feature: "Export and import")
            p(.class("muted")) { "Switching computers? Export your data here, then import the file on the new one." }
            p(.class("warning")) { "This doesn't work with Unity games, because they store information specific to your computer." }
            div(.class("actions")) {
                button(.class("button primary"), .id("export")) { "Export data" }
                button(.class("button"), .id("import")) { "Import data…" }
            }
            input(.custom(name: "type", value: "file"), .id("importFile"), .custom(name: "accept", value: ".txt"))
            a(.id("downloadLink")) { "Download data" }
        }
        Script(src: "/assets/js/gtag.js")
        Script(src: PublicAsset.exportDataJs.href)
        Script(src: "/assets/js/script.js")
    }

    static func routes(in site: Site<Route>) -> [Route] { [.export] }
    static func load(_ route: Route, in context: PrerenderContext<Route>) -> ExportPage { ExportPage() }
}

/// Shown in the player's iframe while a game starts.
struct LoadingPage: PrerenderedPage {
    var meta: PageMeta {
        var meta = PageMeta(title: "Loading | Hypackel", description: "Loading a game.").exactTitle()
        meta.noindex = true
        return meta
    }

    var content: some HTML {
        div(.class("loader")) {
            p { "Loading…" }
            div(.class("progress")) { div {} }
        }
    }

    static func routes(in site: Site<Route>) -> [Route] { [.loading] }
    static func load(_ route: Route, in context: PrerenderContext<Route>) -> LoadingPage { LoadingPage() }
}

struct PlayPage: PrerenderedPage {
    var meta: PageMeta {
        PageMeta(title: "Play | Hypackel", description: "Play a game on Hypackel.").exactTitle()
    }

    var content: some HTML {
        NeedsJavaScript(feature: "Games")
        div(.class("player-layout")) {
            div {
                div(.class("game-iframe-container"), .id("game-player")) {
                    div(.id("game-placeholder")) {
                        img(.src("/app.png"), .id("contentBackground"), .class("game-img"), .alt(""))
                        div(.class("play-now")) {
                            button(.id("play-now-btn"), .class("button primary")) { "Play" }
                        }
                    }
                }
                div(.class("game-info")) {
                    h1(.id("game-title")) { "Loading…" }
                    a(.id("fullscreen-btn"), .class("button fullscreen-btn-disabled"), .custom(name: "role", value: "button")) { "Fullscreen" }
                }
                p(.id("FullscreenGlitchText")) {
                    "Fullscreen or game not working? "
                    a(.id("FullscreenGlitchUrl"), .href("#")) { "Open the game directly" }
                }
            }
            moreGames
        }
        AdSlot(slot: "4398483733", format: "autorelaxed")
        Script(src: "/assets/js/gtag.js")
        Script(src: "/assets/js/script.js")
        Script(src: "/play/main.js")
    }

    private var moreGames: some HTML {
        Aside {
            h2 { "More games" }
            div(.id("random-games")) {}
            AdSlot(slot: "3113322229", responsive: true)
        }
    }

    static func routes(in site: Site<Route>) -> [Route] { [.play] }
    static func load(_ route: Route, in context: PrerenderContext<Route>) -> PlayPage { PlayPage() }
}

struct LegalPage: PrerenderedPage {
    var meta: PageMeta {
        PageMeta(title: "Legal | Hypackel", description: "Hypackel's legal documents.").exactTitle()
    }

    var content: some HTML {
        section {
            h1 { "Legal" }
            ul(.class("link-list")) {
                li { Link(to: Route.cookie) { "Cookie policy" } }
                li { Link(to: Route.privacy) { "Privacy policy" } }
                li { ExternalLink("https://app.termly.io/notify/9380bf85-e3fa-493c-ac04-5d3ca11a5b49") { "Delete your data" } }
            }
        }
        SiteScripts()
        Script(src: PublicAsset.globalPrivacyControlJs.href)
    }

    static func routes(in site: Site<Route>) -> [Route] { [.legal] }
    static func load(_ route: Route, in context: PrerenderContext<Route>) -> LegalPage { LegalPage() }
}

/// The Termly-generated policies, kept word for word as the markup Termly produced.
struct PolicyPage: PrerenderedPage {
    let route: Route

    var meta: PageMeta {
        route == .privacy
            ? PageMeta(title: "Privacy Policy", description: "Hypackel's privacy policy.").exactTitle()
            : PageMeta(title: "Cookie Policy", description: "Hypackel's cookie policy.").exactTitle()
    }

    var content: some HTML {
        div(.class("policy")) { RawHTML(unsafe: Self.markup(route == .privacy ? "privacy" : "cookie")) }
        Script(src: "/assets/js/gtag.js")
    }

    private static func markup(_ name: String) -> String {
        guard let url = Bundle.module.url(forResource: "Fragments/\(name)", withExtension: "html"),
              let markup = try? String(contentsOf: url, encoding: .utf8)
        else { fatalError("Fragments/\(name).html is missing from the resource bundle") }
        return PublicAsset.all.reduce(markup) { $0.replacingOccurrences(of: "{{asset:\($1.source)}}", with: $1.href) }
    }

    static func routes(in site: Site<Route>) -> [Route] { [.privacy, .cookie] }
    static func load(_ route: Route, in context: PrerenderContext<Route>) -> PolicyPage { PolicyPage(route: route) }
}

struct NotFoundPage: PageContent {
    var meta: PageMeta {
        .status(title: "Page not found", description: "There is no page at this address.")
    }

    var content: some HTML {
        div(.class("prose")) {
            h1 { "Page not found" }
            p(.class("muted")) { "There's no page at this address. It may have moved, or the link may be mistyped." }
            div(.class("actions")) {
                Link(to: Route.home) { "Go home" }.attributes(.class("button primary"))
                Link(to: Route.library) { "Browse games" }.attributes(.class("button"))
            }
        }
        Script(src: "/assets/js/gtag.js")
    }
}
