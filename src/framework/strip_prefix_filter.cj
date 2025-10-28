package gateway_cj.framework

import stdx.net.http.*
import std.collection.*
import std.convert.*
import stdx.encoding.url.*
import gateway_cj.framework.context.*
import gateway_cj.framework.log.*

public class StripPrefixFilter <: RouteFilter {
    private let logger:Logger = Logger.getLogger()
    private let patternKey: String = "StripPrefix"
    private var stripPrefix: Option<String> = Option<String>.None

    public init(configLine: String) {
        var config: ConfigLine = ConfigLine(configLine)
        this.stripPrefix = config.getConfigValue()
    }

    public func doFilter(context: Context, filterChain: FilterChain): Unit {
        try {
            
            if (stripPrefix.isSome()) {
                var pathCount = Int64.parse(stripPrefix.getOrThrow())

                var request = context.request
                var tmpPath = request.url.path
                for(i in (0..pathCount)){
                    var sign = tmpPath.indexOf("/",1)
                    if(sign.isSome()){
                        var arrayString = tmpPath.toRuneArray()
                        var arraySub =arrayString[sign.getOrThrow()..]
                        tmpPath = String(arraySub)
                        
                    }
                }
                request.url = request.url.replace(path:tmpPath)
            }
        } catch (e: Exception) {
            logger.error(e.message)
        } finally {
            filterChain.doFilter(context)
        }
    }
}
