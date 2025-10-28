package gateway_cj.framework

import stdx.net.http.*
import std.collection.*
import stdx.encoding.url.*
import gateway_cj.framework.context.*
import std.unicode.UnicodeStringExtension
import gateway_cj.framework.log.*

public class MapRequestHeaderFilter <: RouteFilter {
    private static let logger:Logger = Logger.getLogger()
    private let patternKey: String = "MapRequestHeader"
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
                
                if(values.size == 2){
                    var from = values[0].trim()
                    var to = values[1].trim()

                    var fromValues = headers.get(from)
                    for(v in fromValues){
                        headers.add(to,v)
                    }
                }
            }
        } catch (e: Exception) {
            logger.info(e.message)
        } finally {
            filterChain.doFilter(context)
        }
    }
}
