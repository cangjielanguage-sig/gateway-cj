package gateway_cj.framework

import stdx.net.http.*
import std.collection.*
import gateway_cj.framework.context.*

/**
* 路由过滤器
*/
class FilterHandler{
    
    public func executeFilter(context: Context, route:Route, globalFilterList: List<GlobalFilter>):Unit{
        let filterChain:FilterChain = FilterChain()
        filterChain.setRoute(route)
        filterChain.addFilter(route.filters)
        filterChain.addFilter(globalFilterList)

        filterChain.doFilter(context)  //这里开始过滤器链
    }
}