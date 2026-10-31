import Foundation
import SwiftAstro

// Elements the pages' scripts and stylesheets depend on that Skerry doesn't export yet: forms
// and buttons arrive with its typed form APIs in a later phase, and it owns script and link.
// RawHTML is its one escape hatch, so these write only tags and escaped attributes.

struct Attr: Sendable {
    let markup: String

    static func custom(name: String, value: String) -> Attr {
        let escaped = value
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "\"", with: "&quot;")
            .replacingOccurrences(of: "<", with: "&lt;")
        return Attr(markup: " \(name)=\"\(escaped)\"")
    }

    static func `class`(_ value: String) -> Attr { custom(name: "class", value: value) }
    static func id(_ value: String) -> Attr { custom(name: "id", value: value) }
    static func src(_ value: String) -> Attr { custom(name: "src", value: value) }
    static func alt(_ value: String) -> Attr { custom(name: "alt", value: value) }
    static func href(_ value: String) -> Attr { custom(name: "href", value: value) }
}

struct Element<Content: HTML>: HTML {
    let name: String
    let attributes: [Attr]
    let content: Content

    var body: some HTML {
        RawHTML(unsafe: "<\(name)\(attributes.map(\.markup).joined())>")
        content
        RawHTML(unsafe: "</\(name)>")
    }
}

extension Element: Sendable where Content: Sendable {}

func a<C: HTML>(_ attributes: Attr..., @HTMLBuilder content: () -> C) -> Element<C> { Element(name: "a", attributes: attributes, content: content()) }
func button<C: HTML>(_ attributes: Attr..., @HTMLBuilder content: () -> C) -> Element<C> { Element(name: "button", attributes: attributes, content: content()) }
func form<C: HTML>(_ attributes: Attr..., @HTMLBuilder content: () -> C) -> Element<C> { Element(name: "form", attributes: attributes, content: content()) }
func h1<C: HTML>(_ attributes: Attr..., @HTMLBuilder content: () -> C) -> Element<C> { Element(name: "h1", attributes: attributes, content: content()) }
func h2<C: HTML>(_ attributes: Attr..., @HTMLBuilder content: () -> C) -> Element<C> { Element(name: "h2", attributes: attributes, content: content()) }
func h3<C: HTML>(_ attributes: Attr..., @HTMLBuilder content: () -> C) -> Element<C> { Element(name: "h3", attributes: attributes, content: content()) }
func h4<C: HTML>(_ attributes: Attr..., @HTMLBuilder content: () -> C) -> Element<C> { Element(name: "h4", attributes: attributes, content: content()) }
func h5<C: HTML>(_ attributes: Attr..., @HTMLBuilder content: () -> C) -> Element<C> { Element(name: "h5", attributes: attributes, content: content()) }
func h6<C: HTML>(_ attributes: Attr..., @HTMLBuilder content: () -> C) -> Element<C> { Element(name: "h6", attributes: attributes, content: content()) }
func i<C: HTML>(_ attributes: Attr..., @HTMLBuilder content: () -> C) -> Element<C> { Element(name: "i", attributes: attributes, content: content()) }
func label<C: HTML>(_ attributes: Attr..., @HTMLBuilder content: () -> C) -> Element<C> { Element(name: "label", attributes: attributes, content: content()) }
func nav<C: HTML>(_ attributes: Attr..., @HTMLBuilder content: () -> C) -> Element<C> { Element(name: "nav", attributes: attributes, content: content()) }
func section<C: HTML>(_ attributes: Attr..., @HTMLBuilder content: () -> C) -> Element<C> { Element(name: "section", attributes: attributes, content: content()) }
func textarea<C: HTML>(_ attributes: Attr..., @HTMLBuilder content: () -> C) -> Element<C> { Element(name: "textarea", attributes: attributes, content: content()) }

func img(_ attributes: Attr...) -> RawHTML { RawHTML(unsafe: "<img\(attributes.map(\.markup).joined())>") }
func input(_ attributes: Attr...) -> RawHTML { RawHTML(unsafe: "<input\(attributes.map(\.markup).joined())>") }

/// A stylesheet linked from the page body, since Skerry's `<head>` takes only site-wide ones.
struct Stylesheet: HTML, Sendable {
    let href: String
    var integrity: String?

    init(_ href: String, integrity: String? = nil) {
        self.href = href
        self.integrity = integrity
    }

    var body: some HTML {
        var attributes: [Attr] = [.custom(name: "rel", value: "stylesheet"), .href(href)]
        if let integrity {
            attributes += [.custom(name: "integrity", value: integrity), .custom(name: "crossorigin", value: "anonymous")]
        }
        return RawHTML(unsafe: "<link\(attributes.map(\.markup).joined())>")
    }
}

struct Script: HTML, Sendable {
    let src: String
    var integrity: String?
    var crossOrigin = false

    var body: some HTML {
        // Deferred, so no page waits on a script before it can be read.
        var attributes: [Attr] = [.src(src), .custom(name: "defer", value: "")]
        if let integrity { attributes.append(.custom(name: "integrity", value: integrity)) }
        if crossOrigin || integrity != nil { attributes.append(.custom(name: "crossorigin", value: "anonymous")) }
        return RawHTML(unsafe: "<script\(attributes.map(\.markup).joined())></script>")
    }
}
