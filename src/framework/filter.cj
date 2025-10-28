package gateway_cj.framework

import stdx.net.http.*
import std.collection.*
import gateway_cj.framework.context.*

public interface Filter{
    func doFilter(context: Context,filterChain:FilterChain):Unit
}