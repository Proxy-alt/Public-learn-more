import Foundation
import SwiftAstro

// swift run swift-astro dev        serve at http://127.0.0.1:4321/ while you edit
// scripts/assemble.sh              write the finished site, with its static folders, to dist/
let site = makeSite(url: ProcessInfo.processInfo.environment["SITE_URL"] ?? "https://coaler.addidasnmdcitysock.com")
exit(await SiteCommand.run(site))
