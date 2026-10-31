import SwiftAstro

enum Shared {
    static let adSlot = Script(src: PublicAsset.adSlotJs.href)
}

/// The analytics and shared script (ads and tab cloak) that most pages load.
struct SiteScripts: HTML, Sendable {
    var body: some HTML {
        Script(src: "/assets/js/gtag.js")
        Script(src: "/assets/js/script.js")
    }
}

struct SiteChrome: SiteLayout {
    var pageHeader: some HTML {
        header(.class("site-header")) {
            div(.class("site-header-inner")) {
                Link(to: Route.home) {
                    Img(decorative: .appPng, width: 32, height: 32, loading: .eager)
                    "Hypackel"
                }
                .attributes(.class("brand"))
                Nav(label: "Main") {
                    ul {
                        li { Link(to: Route.library) { "Games" }.attributes(.class("nav-link")) }
                        li { a(.class("nav-link"), .href("/staticproxy/index.html")) { "Indium Lite" } }
                        li { Link(to: Route.settings) { "Settings" }.attributes(.class("nav-link")) }
                    }
                }
            }
        }
    }

    var pageFooter: some HTML {
        footer(.class("site-footer")) {
            div(.class("site-footer-inner")) {
                p { "Credit to Hypackel for the website" }
                Nav(label: "Footer") {
                    ul {
                        li { ExternalLink("https://discord.gg/xjMnZn3R5f") { "Discord" }.attributes(.class("nav-link")) }
                        li { ExternalLink("https://bit.ly/hypackellinks") { "Links" }.attributes(.class("nav-link")) }
                        li { ExternalLink("https://github.com/proxy-alt/learn-more") { "GitHub" }.attributes(.class("nav-link")) }
                        li { Link(to: Route.legal) { "Legal" }.attributes(.class("nav-link")) }
                    }
                }
            }
        }
    }
}
