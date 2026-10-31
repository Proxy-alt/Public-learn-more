import SwiftAstro

func makeSite(url: String) -> Site<Route> {
    Site(
        name: "Hypackel",
        url: url,
        description: "Hypackel Lite, your best option for unblocked games on the internet.",
        language: "en",
        publisher: .organization(name: "Hypackel"),
        pages: [
            HomePage.self, LibraryPage.self, SettingsPage.self, ExportPage.self, LoadingPage.self,
            PlayPage.self, LegalPage.self, PolicyPage.self,
        ],
        page: { route in
            switch route {
            case .home: HomePage.self
            case .library: LibraryPage.self
            case .settings: SettingsPage.self
            case .export: ExportPage.self
            case .loading: LoadingPage.self
            case .play: PlayPage.self
            case .legal: LegalPage.self
            case .privacy, .cookie: PolicyPage.self
            }
        },
        layout: SiteChrome(),
        notFound: NotFoundPage(),
        stylesheets: [.appCss],
        favicon: .appPng,
        assets: PublicAsset.all,
        stage: .fromEnvironment()
    )
}
