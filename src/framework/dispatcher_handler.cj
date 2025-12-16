/**
 * Copyright 2025 Beijing Baolande Software Corporation
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *    http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Runtime Library Exception to the Apache 2.0 License:
 *
 * As an exception, if you use this Software to compile your source code and
 * portions of this Software are embedded into the binary product as a result,
 * you may redistribute such product without providing attribution as would
 * otherwise be required by Sections 4(a), 4(b) and 4(d) of the License.
 */

package gateway_cj.framework

import stdx.net.http.*
import stdx.encoding.url.*
import std.collection.*
import gateway_cj.framework.context.*

public class DispatcherHandler <: HttpRequestHandler {
    
    private let loadBalancer: LoadBalancer = LoadBalancer() //负载均衡器
    private let routePredicateHandlerMapping: RoutePredicateHandler = RoutePredicateHandler() //匹配路由
    private let filterHandler: FilterHandler = FilterHandler() // 过滤器 
    // private let weightedDispatcher: WeightedRouteDispatcher = WeightedRouteDispatcher() // 权重选择器
    public init(){
        
    }

    public func handle(httpContext: HttpContext): Unit {
        var context:Context = Context(httpContext)   //将HttpContext重新包装一下

        var allRouteList = GlobalParams.routeList
        var globalFilterList = GlobalParams.globalFilterList
        let routeList: List<Route> = routePredicateHandlerMapping.getRoutesByPredicate(context, allRouteList) //路由匹配
        if (routeList.size > 0) {
            // var selectedRoute: Option<Route> = weightedDispatcher.selectBestRoute(routeList, context) //权重选择
            // if (selectedRoute.isNone()) {
            //     selectedRoute = Some(routeList.first.getOrThrow())
            // }
            let route = routeList.first.getOrThrow()
            // let route = selectedRoute.getOrThrow()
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
