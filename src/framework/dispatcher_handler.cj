package gateway_cj.framework

import stdx.net.http.*
import stdx.encoding.url.*
import std.collection.*
import gateway_cj.framework.context.*

public class DispatcherHandler <: HttpRequestHandler {
    
    private let loadBalancer: LoadBalancer = LoadBalancer() //负载均衡器
    private let routePredicateHandlerMapping: RoutePredicateHandler = RoutePredicateHandler() //匹配路由
    private let filterHandler: FilterHandler = FilterHandler() // 过滤器 
    public init(){
        
    }

    public func handle(httpContext: HttpContext): Unit {
        var context:Context = Context(httpContext)   //将HttpContext重新包装一下

        var allRouteList = GlobalParams.routeList
        var globalFilterList = GlobalParams.globalFilterList
        let routeList: List<Route> = routePredicateHandlerMapping.getRoutesByPredicate(context, allRouteList) //路由匹配
        if (routeList.size > 0) {
            let route = routeList.first.getOrThrow()
            loadBalancer.selectService(route)  //负载均衡器
            filterHandler.executeFilter(context, route, globalFilterList) //执行路由过滤器
            var response = context.response

            httpContext.responseBuilder.addHeaders(response.headers).body(response.body).status(response.status).setTrailers(response.trailers).version(Protocol.HTTP1_1).build()
        }else{
            var errorPage:ErrorPage = ErrorPage("404","页面未找到")
            httpContext.responseBuilder.addHeaders(errorPage.getHeaders()).status(404).body(errorPage.getHtmlContent()).build()
        }
        
        
    }

}
