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

public class WeightedRouteDispatcher {
    func selectBestRoute(matchedRoutes: List<Route>, context: Context): Option<Route> {
        if (matchedRoutes.isEmpty()) {
            return None
        }

        // 如果只有一个匹配路由，直接返回
        if (matchedRoutes.size == 1) {
            return Some(matchedRoutes[0])
        }

        // 分离有权重配置和无权重配置的路由
        let weightedRoutes: List<Route> = ArrayList()
        let unweightedRoutes: List<Route> = ArrayList()

        for (route in matchedRoutes) {
            let group = WeightRoutingManager.shared.getGroupByRouteId(route.id)
            if (group != "") {
                weightedRoutes.add(route)
            } else {
                unweightedRoutes.add(route)
            }
        }

        // 优先处理有权重配置的路由
        if (!weightedRoutes.isEmpty()) {
            // 检查所有有权重的路由是否属于同一个 group
            let groupIdSet: HashSet<String> = HashSet()

            for (route in weightedRoutes) {
                let group = WeightRoutingManager.shared.getGroupByRouteId(route.id)
                groupIdSet.add(group)
            }

            // 如果所有有权重路由属于同一个 group，则启用权重选择
            if (groupIdSet.size == 1) {
                let group = groupIdSet.iterator().next().getOrThrow()
                return WeightRoutingManager.shared.selectOne(group, weightedRoutes)
            }
            // 如果有权重但分属多个 group，则按原逻辑选第一个有权重路由
            return Some(weightedRoutes[0])
        }

        // 若没有有权重路由，则退回到无权重路由中选择第一个
        if (!unweightedRoutes.isEmpty()) {
            return Some(unweightedRoutes[0])
        }

        // 理论上不会执行到这里，为防御性编程保留
        return Some(matchedRoutes[0])
    }
}