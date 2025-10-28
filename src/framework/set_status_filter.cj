package gateway_cj.framework

import stdx.net.http.*
import std.collection.*
import std.convert.*
import stdx.encoding.url.*
import gateway_cj.framework.context.*
import gateway_cj.framework.log.*

public class SetStatusFilter <: RouteFilter {
    private let logger:Logger = Logger.getLogger()
    private let patternKey: String = "SetStatus"
    private var statusCode: Option<String> = Option<String>.None

    public init(configLine: String) {
        var config: ConfigLine = ConfigLine(configLine)
        this.statusCode = config.getConfigValue()
    }

    public func doFilter(context: Context, filterChain: FilterChain): Unit {
        try {
            filterChain.doFilter(context)
            if (statusCode.isSome()) {
                var code = UInt16.parse(this.statusCode.getOrThrow())
                context.response.status = code
            }
        } catch (e: Exception) {
            logger.error(e.message)
        }
    }
}
