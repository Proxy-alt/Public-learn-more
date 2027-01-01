import Foundation
import Skerry

// swift run skerry dev     preview pages and styles at http://127.0.0.1:4321/, following each save.
//                          Scripts and static folders only work in the assembled site.
// scripts/assemble.sh      write the finished site, with its static folders, to dist/
let site = makeSite(url: ProcessInfo.processInfo.environment["SITE_URL"] ?? "https://coaler.addidasnmdcitysock.com")
exit(await SiteCommand.run(site))
