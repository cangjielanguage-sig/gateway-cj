package gateway_cj.framework

import stdx.net.http.*
import std.collection.*
import stdx.encoding.url.*
import gateway_cj.framework.context.*

public class PrefixPathFilter <: RouteFilter {
    private let patternKey: String = "PrefixPath"
    private var path: Option<String> = Option<String>.None

    public init(configLine: String) {
        var config: ConfigLine = ConfigLine(configLine)
        this.path = config.getConfigValue()
    }

    public func doFilter(context: Context, filterChain: FilterChain): Unit {
        try {
            if (path.isSome()) {
                var request = context.request
                var originalPath = request.url.path
                if (path.getOrThrow().endsWith("/")) {
                    var replacePath = path.getOrThrow() + originalPath
                    var url: URL = request.url.replace(path: replacePath)
                    request.url = url
                } else {
                    var replacePath = path.getOrThrow() + "/" + originalPath
                    var url: URL = request.url.replace(path: replacePath)
                    request.url = url
                }
            }
        } catch (e: Exception) {
        } finally {
            filterChain.doFilter(context)
        }
    }
}
