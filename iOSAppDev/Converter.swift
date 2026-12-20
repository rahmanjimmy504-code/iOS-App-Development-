import Foundation

/// A single unit within a category, defined relative to the category's base unit.
struct Unit: Identifiable, Hashable {
    let id = UUID()
    let name: String      // Localized display name, e.g. "Kilometer"
    let symbol: String    // Short symbol shown in the UI, e.g. "km"
    let factor: Double    // Value of 1 of this unit expressed in the base unit

    /// Special base factors used for non-linear (temperature) conversions.
    static let celsius   = Unit(name: "Celsius",    symbol: "°C", factor: 1)
    static let fahrenheit = Unit(name: "Fahrenheit", symbol: "°F", factor: 1)
    static let kelvin    = Unit(name: "Kelvin",     symbol: "K",  factor: 1)
}

/// A group of mutually convertible units (length, mass, temperature, ...).
struct Category: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let systemImage: String
    let isTemperature: Bool
    let units: [Unit]
}

/// All categories offered by the app. Order here is the default tab order.
let categories: [Category] = [
    Category(name: "Length", systemImage: "ruler", isTemperature: false, units: [
        Unit(name: "Meter",      symbol: "m",    factor: 1),
        Unit(name: "Kilometer",  symbol: "km",   factor: 1000),
        Unit(name: "Centimeter", symbol: "cm",   factor: 0.01),
        Unit(name: "Millimeter", symbol: "mm",   factor: 0.001),
        Unit(name: "Mile",       symbol: "mi",   factor: 1609.344),
        Unit(name: "Yard",       symbol: "yd",   factor: 0.9144),
        Unit(name: "Foot",       symbol: "ft",   factor: 0.3048),
        Unit(name: "Inch",       symbol: "in",   factor: 0.0254),
    ]),
    Category(name: "Mass", systemImage: "scalemass", isTemperature: false, units: [
        Unit(name: "Kilogram",   symbol: "kg",   factor: 1),
        Unit(name: "Gram",       symbol: "g",    factor: 0.001),
        Unit(name: "Milligram",  symbol: "mg",   factor: 0.000001),
        Unit(name: "Metric Ton", symbol: "t",    factor: 1000),
        Unit(name: "Pound",      symbol: "lb",   factor: 0.45359237),
        Unit(name: "Ounce",      symbol: "oz",   factor: 0.028349523125),
    ]),
    Category(name: "Temperature", systemImage: "thermometer", isTemperature: true, units: [
        .celsius, .fahrenheit, .kelvin,
    ]),
    Category(name: "Speed", systemImage: "speedometer", isTemperature: false, units: [
        Unit(name: "Meters / sec",  symbol: "m/s",  factor: 1),
        Unit(name: "Km / hour",     symbol: "km/h", factor: 1000.0 / 3600.0),
        Unit(name: "Miles / hour",  symbol: "mph",  factor: 0.44704),
        Unit(name: "Knot",          symbol: "kn",   factor: 1852.0 / 3600.0),
    ]),
    Category(name: "Volume", systemImage: "drop", isTemperature: false, units: [
        Unit(name: "Liter",         symbol: "L",     factor: 1),
        Unit(name: "Milliliter",    symbol: "mL",    factor: 0.001),
        Unit(name: "Cubic meter",   symbol: "m³",    factor: 1000),
        Unit(name: "US Gallon",     symbol: "gal",   factor: 3.785411784),
        Unit(name: "Quart",         symbol: "qt",    factor: 0.946352946),
        Unit(name: "Cup",           symbol: "cup",   factor: 0.2365882365),
        Unit(name: "Fluid ounce",   symbol: "fl oz", factor: 0.0295735295625),
    ]),
    Category(name: "Area", systemImage: "square.resize", isTemperature: false, units: [
        Unit(name: "Square meter",     symbol: "m²",   factor: 1),
        Unit(name: "Square kilometer", symbol: "km²",  factor: 1_000_000),
        Unit(name: "Square centimeter",symbol: "cm²",  factor: 0.0001),
        Unit(name: "Hectare",          symbol: "ha",   factor: 10_000),
        Unit(name: "Acre",             symbol: "ac",   factor: 4046.8564224),
        Unit(name: "Square foot",      symbol: "ft²",  factor: 0.09290304),
    ]),
    Category(name: "Time", systemImage: "clock", isTemperature: false, units: [
        Unit(name: "Second", symbol: "s",   factor: 1),
        Unit(name: "Minute", symbol: "min", factor: 60),
        Unit(name: "Hour",   symbol: "h",   factor: 3600),
        Unit(name: "Day",    symbol: "d",   factor: 86_400),
        Unit(name: "Week",   symbol: "wk",  factor: 604_800),
    ]),
    Category(name: "Digital", systemImage: "externaldrive", isTemperature: false, units: [
        Unit(name: "Byte",      symbol: "B",   factor: 1),
        Unit(name: "Kilobyte",  symbol: "KB",  factor: 1024),
        Unit(name: "Megabyte",  symbol: "MB",  factor: 1024 * 1024),
        Unit(name: "Gigabyte",  symbol: "GB",  factor: 1024 * 1024 * 1024),
        Unit(name: "Terabyte",  symbol: "TB",  factor: 1024.0 * 1024 * 1024 * 1024),
    ]),
]

/// Convert `value` between two units of the same category.
func convert(_ value: Double, from: Unit, to: Unit, in category: Category) -> Double {
    if category.isTemperature {
        return convertTemperature(value, from: from, to: to)
    }
    return value * from.factor / to.factor
}

private func convertTemperature(_ value: Double, from: Unit, to: Unit) -> Double {
    let c: Double
    switch from.symbol {
    case "°C": c = value
    case "°F": c = (value - 32) * 5 / 9
    case "K":  c = value - 273.15
    default:   c = value
    }
    switch to.symbol {
    case "°C": return c
    case "°F": return c * 9 / 5 + 32
    case "K":  return c + 273.15
    default:   return c
    }
}

/// Format a number for display: groups thousands, trims trailing zeros, max 6 decimals.
func formatNumber(_ value: Double) -> String {
    guard !value.isNaN, !value.isInfinite else { return "—" }
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    formatter.maximumFractionDigits = 6
    formatter.minimumFractionDigits = 0
    formatter.usesGroupingSeparator = true
    return formatter.string(from: NSNumber(value: value)) ?? String(value)
}
