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
                /**
                * 分流功能允许匹配多条路由
                * 分流异常自动触发分流器的安全兜底功能，此时默认选择第一个
                */
            }
        }

        return resultRouteList
    }
}
