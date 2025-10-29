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
import gateway_cj.framework.log.*

//组内路由及权重
public struct WeightedRoute {
    let route: Route
    let weight: Int

    public init(route: Route, weight: Int) {
        this.route = route
        this.weight = weight
    }
}

public class WeightRoutingManager {

    private static let logger:Logger = Logger.getLogger()
    //包含权重的配置信息列表
    private var configweight: HashMap<String, HashMap<String, HashMap<String, Int64>>> = HashMap()

    //权重数据列表（按 group 分组）
    private var weightdata: HashMap<String, HashMap<String, ArrayList<(String, Int64)>>> = HashMap()

    //最终生成的断言函数
    private var weightPredicates: HashMap<String, HashMap<String, (ServerWebExchange) -> Bool>> = HashMap()

    //Nacos 配置管理器实例（可复用）
    private var configManager: NacosConfigManager = NacosConfigManager("", "", "", "")

    /**
     * 构建权重组哈希表（将所有路由按 group 分组，提取 weight）
     */
    private func buildWeightGroupTable(weightdata: HashMap<String, HashMap<String, Int64>>): HashMap<String, ArrayList<(String, Int64)>> {
        let groupTable: HashMap<String, ArrayList<(String, Int64)>> = HashMap()
        
        for ((routeId, weightMap) in weightdata) {
            for ((group, weight) in weightMap) {
                if (!groupTable.contains(group)) {
                    groupTable.add(group, ArrayList<(String, Int64)>())
                }
                let list = groupTable.get(group).getOrThrow()
                list.add((routeId, weight))
            }
        }
        return groupTable
    }

    /**
     * 从 Nacos 加载权重配置，并生成对应的路由断言函数
     */
    public func loadWeightConfiguration(servername: String, servegroup: String) {
        //获取 Nacos 配置
        let config = configManager.getConfig(servername, servegroup)
        
        //解析配置
        let weightpredicate = WeightPredicateParser()
        let configdata = weightpredicate.WeightDateMatch(config)  // 返回 HashMap<String, HashMap<String, Int64>>
        
        //缓存配置
        configweight.add(servername, configdata)
        let groupedByGroup = buildWeightGroupTable(configdata)
        weightdata.add(servername, groupedByGroup)
        
        //为每个 group 生成断言函数
        let predicatesForService: HashMap<String, (ServerWebExchange) -> Bool> = HashMap()
        
        for ((group, routeWeightList) in groupedByGroup) {
            let weightedRoutes: ArrayList<WeightedRoute> = ArrayList()
            for ((routeId, weight) in routeWeightList) {
                let route = Route()  
                route.id = routeId
                let weightedRoute = WeightedRoute(route, weight)  
                weightedRoutes.add(weightedRoute)
            }
            
            //使用工厂创建断言函数
            let predicateFunc = WeightRoutePredicateFactory.createWeightPredicate(weightedRoutes)
            
            //存入该服务的断言映射
            predicatesForService.add(group, predicateFunc)
        }
        
        //缓存该服务的所有断言
        weightPredicates.add(servername, predicatesForService)
        
        //打印日志
        // logger.info("Weight predicates generated for service: ${servername}")
    }

    /**
     * 获取指定服务和 group 的断言函数
     */
    public func getPredicate(servername: String, group: String): Option<(ServerWebExchange) -> Bool> {
        match (weightPredicates.get(servername)) {
            case Some(serviceMap) => return serviceMap.get(group)
            case None => return None
        }
    }

    /**
     * 清除指定服务的缓存
     */
    public func clearCache(servername: String): Unit {
        configweight.remove(servername)
        weightdata.remove(servername)
        weightPredicates.remove(servername)
    }
}

