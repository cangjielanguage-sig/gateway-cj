package gateway_cj.framework

import stdx.net.http.*
import std.collection.*
import stdx.encoding.url.*
import gateway_cj.framework.context.*
import std.unicode.UnicodeStringExtension
import gateway_cj.framework.log.*

public class AddRequestParameterFilter <: RouteFilter {
    private let logger:Logger = Logger.getLogger()
    private let patternKey: String = "AddRequestParameter"
    private var configValue: Option<String> = Option<String>.None

    public init(configLine: String) {
        var config: ConfigLine = ConfigLine(configLine)
        this.configValue = config.getConfigValue()
    }

    public func doFilter(context: Context, filterChain: FilterChain): Unit {
        try {
            if (configValue.isSome()) {
                var method = context.request.method
                
                if("GET" == method){
                    var url = context.request.url
                    var queryString = url.query
                    var form:Form = Form()
                    if(queryString.isSome()){
                        form = Form(queryString.getOrThrow())
                    }

                    var values = configValue.getOrThrow().split(",", removeEmpty: true)
                    for (value in values) {
                        var kv = value.trim().split(":", removeEmpty: true)
                        if (kv.size == 2) {
                            var k = kv[0].trim()
                            var v = kv[1].trim()
                            form.add(k, v)
                        }
                    }
                    context.request.url = context.request.url.replace(query: form.toEncodeString())
                }
                
            }
        } catch (e: Exception) {
            logger.error(e.message)
        } finally {
            filterChain.doFilter(context)
        }
    }
}
