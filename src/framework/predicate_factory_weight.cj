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

import std.collection.*
import std.random.*

/**
 * Weight路由断言工厂
 */
public class WeightRoutePredicateFactory {

    //断言内部需要的路由列表和总权重
    private var routesList: ArrayList<WeightedRoute>
    private var totalWeight: Int64

    private init(routes: ArrayList<WeightedRoute>) {
        this.routesList = routes
        
        //计算总权重
        this.totalWeight = 0
        for (item in routes) {
            this.totalWeight += item.weight
        }
    }

    /**
     * 静态工厂方法：创建一个 WeightRoutePredicateFactory 实例，并返回其断言函数
     * 
     * @param routes 按权重分组的路由列表
     * @return (ServerWebExchange) -> Bool 一个断言函数
     */
    public static func createWeightPredicate(routes: ArrayList<WeightedRoute>): (ServerWebExchange) -> Bool {
        //输入校验
        if (routes.isEmpty()) {
            //如果路由列表为空，返回一个永远返回 false 的断言
            func emptyPredicate(exchange: ServerWebExchange): Bool {
                return false
            }
            return emptyPredicate
        }

        //创建工厂实例
        let factory = WeightRoutePredicateFactory(routes)

        //如果总权重为0，也返回 false
        if (factory.totalWeight <= 0) {
            func zeroWeightPredicate(exchange: ServerWebExchange): Bool {
                return false
            }
            return zeroWeightPredicate
        }

        //返回断言函数
        return factory.predicate
    }

    /**
     * 实例方法
     */
    private func predicate(exchange: ServerWebExchange): Bool {
        //生成一个 [0, totalWeight) 范围内的随机数
        let randomValue = Random().nextInt64() % this.totalWeight

        var sum: Int64 = 0
        var selectedRouteId = ""

        //遍历路由，累加权重
        for (item in this.routesList) {
            sum += item.weight
            //当累加和第一次大于随机值时，选中该路由
            if (randomValue < sum) {
                selectedRouteId = item.route.id
                break
            }
        }

        //安全兜底
        if (selectedRouteId.isEmpty()) {
            selectedRouteId = this.routesList[0].route.id
        }

        //获取 exchange 中的当前路由ID
        let attrOpt = exchange.getAttribute("current_route_id")
        if (attrOpt.isNone()) {
            return false
        }
        let currentRouteId = attrOpt.getOrThrow() as String

        //判断是否匹配选中的路由
        return currentRouteId == selectedRouteId
    }
}
