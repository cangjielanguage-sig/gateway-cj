package gateway_cj.framework

import stdx.net.http.*
import std.collection.*
import stdx.encoding.url.*
import gateway_cj.framework.context.*
import std.unicode.UnicodeStringExtension
import gateway_cj.framework.log.*

public class AllowMethodFilter <: RouteFilter {
    private let logger:Logger = Logger.getLogger()
    private let patternKey: String = "AllowMethod"
    private var configValue: Option<String> = Option<String>.None

    public init(configLine: String) {
        var config: ConfigLine = ConfigLine(configLine)
        this.configValue = config.getConfigValue()
    }

    public func doFilter(context: Context, filterChain: FilterChain): Unit {
        try {
            if (configValue.isSome()) {
                var method = context.request.method
                var values = configValue.getOrThrow().split(",", removeEmpty: true)
                for (value in values) {
                    var allowMethod = value.trim()
                    if(allowMethod.equalsIgnoreAsciiCase(method)){
                        filterChain.doFilter(context)
                        return 
                    }
                }
                var errorPage = ErrorPage("405","Method Not Allowed	")
                context.response.status = 405
                context.response.headers.add("Content-Type","text/html; charset=utf-8")
                context.response.setBody(errorPage.getHtmlContent())
            }
        } catch (e: Exception) {
            logger.error(e.message)
        } finally {
            
        }
    }
}
