package gateway_cj.framework

import stdx.net.http.*
import std.collection.*
import stdx.encoding.url.*
import gateway_cj.framework.context.*
import std.unicode.UnicodeStringExtension

public class MethodsGlobalFilter <: GlobalFilter {
    private let patternKey: String = "AllowMethod"
    private var configValue: Option<String> = Option<String>.None

    public init(configLine: String) {
        var config: ConfigLine = ConfigLine(configLine)
        this.configValue = config.getConfigValue()
    }

    public func doFilter(context: Context, filterChain: FilterChain): Unit {
        try {
            if (configValue.isSome()) {
                var request = context.request
                var values = configValue.getOrThrow().split(",", removeEmpty: true)
                var methods = HashMap<String, Int64>()
                for (value in values) {
                    methods.add(value.trim().toUpper(), 1)
                }

                if (methods.contains(request.method.toUpper())) {
                    filterChain.doFilter(context)
                }else{
                    var errorPage = ErrorPage("405","Method Not Allowed	")
                    context.response.status = 405
                    context.response.headers.add("Content-Type","text/html; charset=utf-8")
                    context.response.setBody(errorPage.getHtmlContent())
                }
            }
        } catch (e: Exception) {
        }
    }
}
