package gateway_cj.framework

import stdx.net.http.*
import std.collection.*
import stdx.encoding.url.*
import gateway_cj.framework.context.*
import std.unicode.UnicodeStringExtension
import gateway_cj.framework.log.*

public class SetResponseHeaderFilter <: RouteFilter {
    private let logger:Logger = Logger.getLogger()
    private let patternKey: String = "SetResponseHeader"
    private var configValue: Option<String> = Option<String>.None

    public init(configLine: String) {
        var config: ConfigLine = ConfigLine(configLine)
        this.configValue = config.getConfigValue()
    }

    public func doFilter(context: Context, filterChain: FilterChain): Unit {
        try {
            filterChain.doFilter(context)

            if (configValue.isSome()) {
                var headers = context.response.headers
                var values = configValue.getOrThrow().split(",", removeEmpty: true)
                for (value in values) {
                    var kv = value.trim().split(":", removeEmpty: true)
                    if (kv.size == 2) {
                        var k = kv[0].trim()
                        var v = kv[1].trim()
                        headers.set(k, v)
                    }
                }
            }
        } catch (e: Exception) {
            logger.error(e.message)
        }
    }
}
