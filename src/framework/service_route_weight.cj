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
import std.collection.concurrent.*
import stdx.encoding.json.*
import std.random.*
import gateway_cj.framework.log.*
import std.unittest.prop_test.RandomSource

// 组内路由及权重
public struct WeightedRoute {
    let route: Route
    let weight: Int

    public init(route: Route, weight: Int) {
        this.route = route
        this.weight = weight
    }
}

// 权重相关数据
private struct WeightSnapshot {
    let configweight: HashMap<String, HashMap<String, Int64>>
    let weightdata: HashMap<String, ArrayList<(String, Int64)>>

    public init(
        configweight: HashMap<String, HashMap<String, Int64>>,
        weightdata: HashMap<String, ArrayList<(String, Int64)>>
    ) {
        this.configweight = configweight
        this.weightdata = weightdata
    }
}

public class WeightRoutingManager {

    private static let logger: Logger = Logger.getLogger()

    // 静态实例，方便使用
    public static let shared: WeightRoutingManager = WeightRoutingManager()

    private var currentSnapshot: WeightSnapshot = WeightSnapshot(HashMap(), HashMap())

    private func buildWeightGroupTable(weightgroup: HashMap<String, HashMap<String, Int64>>): HashMap<String, ArrayList<(String, Int64)>> {
        let groupTable: HashMap<String, ArrayList<(String, Int64)>> = HashMap()
        for ((routeId, weightMap) in weightgroup) {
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

    public func loadWeightConfiguration(configjson: JsonValue) {
        let weightpredicate = WeightMatcher()
        let configdata = weightpredicate.WeightDataMatch(configjson)
        let weightdataMap = buildWeightGroupTable(configdata)
        this.currentSnapshot = WeightSnapshot(configdata, weightdataMap)
    }

    public func getGroupByRouteId(routeId: String): String {
        if (!this.currentSnapshot.configweight.contains(routeId)) {
            return ""
        } else {
            let groupweightmap = this.currentSnapshot.configweight.get(routeId).getOrThrow()
            if (!groupweightmap.isEmpty()) {
                for ((group, weight) in groupweightmap) {
                    return group
                }
            } 
            return "" 
        }
    }

    public func selectOne(group: String, candidates: List<Route>): Option<Route> {
        // 1. 从快照中获取该 group 的 (routeId, weight) 列表
        let snapshot = this.currentSnapshot
        if (!snapshot.weightdata.contains(group)) {
            return None
        }

        let routeWeightList = snapshot.weightdata.get(group).getOrThrow()
        if (routeWeightList.isEmpty()) {
            return None
        }

        // 2. 构建 routeId -> weight 映射（便于快速查找）
        let weightMap: HashMap<String, Int64> = HashMap()
        for ((routeId, weight) in routeWeightList) {
            weightMap.add(routeId, weight)
        }

        // 3. 计算总权重（仅限 candidates 中存在的 route）
        var totalWeight: Int64 = 0
        var validRoutes: ArrayList<Route> = ArrayList()
        for (route in candidates) {
            if (weightMap.contains(route.id)) {
                let w = weightMap.get(route.id).getOrThrow()
                totalWeight = totalWeight + w
                validRoutes.add(route)
            }
        }

        if (validRoutes.isEmpty() || totalWeight <= 0) {
            return None
        }

        // 4. 生成 [1, totalWeight] 范围内的随机数
        let randomValue = Random().nextInt64(totalWeight) + 1

        // 5. 遍历 validRoutes，按权重累积匹配
        var accumulated: Int64 = 0
        for (route in validRoutes) {
            let w = weightMap.get(route.id).getOrThrow()
            accumulated = accumulated + w
            if (randomValue <= accumulated) {
                return Some(route)
            }
        }

        // 6. 安全兜底，返回第一个
        return Some(validRoutes[0])
    }
}


