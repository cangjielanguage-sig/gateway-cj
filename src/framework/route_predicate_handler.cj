package gateway_cj.framework

import stdx.net.http.*
import std.collection.*
import gateway_cj.framework.context.*
import gateway_cj.framework.log.*

public class RoutePredicateHandler {
    private let logger:Logger = Logger.getLogger()
    func getRoutesByPredicate(context:Context, allRoute:List<Route>): List<Route> {
        let resultRouteList: List<Route> = ArrayList<Route>()    //所有匹配到的路由
        let routeList: List<Route> = allRoute  //从这里获取到所有路由

        var itRoute = routeList.iterator()
        while (let Some(route) <- itRoute.next()) {
            //遍历所有的route配置

            var itPredicate = route.predicates.iterator()
            var allMatch = true
            while (let Some(predicate) <- itPredicate.next()) {
                var isMatch = predicate.isMatch(context)
                logger.debug("route id:${route.id}, predicate:${predicate.patternKey}, match:${isMatch}")
                if (!isMatch) {
                    allMatch = false
                    break
                }
            }

            if (allMatch) {
                resultRouteList.add(route)
                break
            }
        }

        return resultRouteList
    }
}
