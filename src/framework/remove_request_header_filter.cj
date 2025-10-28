package gateway_cj.framework

import stdx.net.http.*
import std.collection.*
import stdx.encoding.url.*
import gateway_cj.framework.context.*
import std.unicode.UnicodeStringExtension

public class RemoveRequestHeaderFilter <: RouteFilter {
    private let patternKey: String = "RemoveRequestHeader"
    private var configValue: Option<String> = Option<String>.None

    public init(configLine: String) {
        var config: ConfigLine = ConfigLine(configLine)
        var configValue: Option<String> = config.getConfigValue()
        this.configValue = configValue
    }

    public func doFilter(context: Context, filterChain: FilterChain): Unit {
        try {
            if (configValue.isSome()) {
                var headers = context.request.headers
                var values = configValue.getOrThrow().split(",", removeEmpty: true)
                for(v in values){
                    headers.del(v.trim())
                }
            }
        } catch (e: Exception) {
        } finally {
            filterChain.doFilter(context)
        }
    }
}
