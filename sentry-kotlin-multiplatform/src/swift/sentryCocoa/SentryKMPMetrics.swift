import Foundation
import Sentry

/// Objective-C entry points for Cocoa's Swift-only metrics API.
@objc(SentryKMPMetrics)
@objcMembers public final class SentryKMPMetrics: NSObject {
    public static func count(_ name: String, value: UInt64, attributes: [String: SentryAttribute]) {
        guard let value = UInt(exactly: value) else { return }
        SentrySDK.metrics.count(name, value: value, options: metricOptions(attributes))
    }

    public static func gauge(_ name: String, value: Double, unit: String?, attributes: [String: SentryAttribute]) {
        SentrySDK.metrics.gauge(name, value: value, options: metricOptions(attributes, unit: unit))
    }

    public static func distribution(_ name: String, value: Double, unit: String?, attributes: [String: SentryAttribute]) {
        SentrySDK.metrics.distribution(name, value: value, options: metricOptions(attributes, unit: unit))
    }

    public static func setBeforeSend(_ options: Options, beforeSend: @escaping (SentryKMPMetric) -> SentryKMPMetric?) {
        options.beforeSendMetric = { metric in
            beforeSend(SentryKMPMetric(metric))?.metric
        }
    }

    private static func metricOptions(_ attributes: [String: SentryAttribute], unit: String? = nil) -> SentryMetricOptions {
        let values: [String: any SentryAttributeValue] = attributes.compactMapValues { attribute in
            switch attribute.type {
            case "string": return attribute.value as? String
            case "boolean": return (attribute.value as? NSNumber)?.boolValue
            case "integer": return (attribute.value as? NSNumber)?.intValue
            case "double": return (attribute.value as? NSNumber)?.doubleValue
            default: return nil
            }
        }
        return SentryMetricOptions(unit: unit.flatMap(SentryUnit.init(rawValue:)), attributes: values)
    }
}

/// Mutable view of a native metric for the Kotlin `beforeSend` callback.
@objc(SentryKMPMetric)
@objcMembers public final class SentryKMPMetric: NSObject {
    @nonobjc fileprivate var metric: SentryMetric

    @nonobjc fileprivate init(_ metric: SentryMetric) {
        self.metric = metric
        super.init()
    }

    public var timestamp: Double { metric.timestamp.timeIntervalSince1970 }
    public var traceId: String { metric.traceId.sentryIdString }
    public var spanId: String? { metric.spanId?.sentrySpanIdString }

    public var name: String { metric.name }
    public var unit: String? { metric.unit?.rawValue }

    // Explicit setters avoid emitting Swift coroutine accessors that older linkers cannot resolve.
    public func setName(_ name: String) {
        metric.name = name
    }

    public func setUnit(_ unit: String?) {
        metric.unit = unit.flatMap(SentryUnit.init(rawValue:))
    }

    public var type: String {
        switch metric.value {
        case .counter: return "counter"
        case .gauge: return "gauge"
        case .distribution: return "distribution"
        @unknown default: return "unknown"
        }
    }

    public var value: Double {
        switch metric.value {
        case .counter(let value): return Double(value)
        case .gauge(let value), .distribution(let value): return value
        @unknown default: return .nan
        }
    }

    /// Returns false if the value can't be stored, for example a fractional counter.
    public func replaceValue(_ value: Double) -> Bool {
        switch metric.value {
        case .counter(let current):
            // Counters above 2^53 don't round-trip through Double; keep them if unchanged.
            if Double(current) == value { return true }
            guard let counter = UInt(exactly: value) else { return false }
            metric.value = .counter(counter)
        case .gauge:
            metric.value = .gauge(value)
        case .distribution:
            metric.value = .distribution(value)
        @unknown default:
            return false
        }
        return true
    }

    /// Scalar attributes only. Setting replaces them and keeps other native attribute types.
    public var attributes: [String: SentryAttribute] {
        metric.attributes.compactMapValues { content in
            switch content {
            case .string(let value): return SentryAttribute(string: value)
            case .boolean(let value): return SentryAttribute(boolean: value)
            case .integer(let value): return SentryAttribute(integer: value)
            case .double(let value): return SentryAttribute(double: value)
            default: return nil
            }
        }
    }

    public func setAttributes(_ attributes: [String: SentryAttribute]) {
        metric.attributes = metric.attributes.filter { _, value in
            switch value {
            case .string, .boolean, .integer, .double: return false
            default: return true
            }
        }
        for (key, attribute) in attributes {
            switch attribute.type {
            case "string":
                if let value = attribute.value as? String { metric.attributes[key] = .string(value) }
            case "boolean":
                if let value = attribute.value as? NSNumber { metric.attributes[key] = .boolean(value.boolValue) }
            case "integer":
                if let value = attribute.value as? NSNumber { metric.attributes[key] = .integer(value.intValue) }
            case "double":
                if let value = attribute.value as? NSNumber { metric.attributes[key] = .double(value.doubleValue) }
            default: break
            }
        }
    }
}
