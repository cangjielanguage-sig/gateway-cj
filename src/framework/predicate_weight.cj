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

import stdx.encoding.json.*
import std.collection.*
import std.convert.*
import gateway_cj.framework.log.*

/**
* Weight路由断言获取
*/
public class WeightMatcher {

    private static let logger:Logger = Logger.getLogger()

    public func WeightDataMatch(configJson: JsonValue): HashMap<String, HashMap<String, Int64>> {
        
        let result: HashMap<String, HashMap<String, Int64>> = HashMap()

        if (ConfigManager.getKind(configJson.kind()) != 1) {
            logger.info("配置数据无效: 根节点不是JSON对象")
            return result
        }
        let jsonObj = configJson.asObject().getFields()

        if (!jsonObj.contains("gateway")) {
            logger.info("配置数据无效：缺少 'gateway' 字段")
            return result
        }
        let gatewayVal = jsonObj.get("gateway").getOrThrow()

        if (ConfigManager.getKind(gatewayVal.kind()) != 1) {
            logger.info("配置数据无效：'gateway' 字段不是对象")
            return result
        }
        let gatewayObj = gatewayVal.asObject().getFields()

        if (!gatewayObj.contains("routes")) {
            logger.info("配置数据无效：缺少 'gateway.routes' 字段")
            return result
        }
        let routesVal = gatewayObj.get("routes").getOrThrow()
        if (ConfigManager.getKind(routesVal.kind()) != 2) {
            logger.info("配置数据无效：'gateway.routes' 字段不是数组")
            return result
        }
        let routesArr = routesVal.asArray()

        var routeIndex = 0
        for (routeVal in routesArr.getItems()) {  
            if (ConfigManager.getKind(routeVal.kind()) != 1) {
                logger.info("警告: routes 数组中第 ${routeIndex + 1} 个元素不是对象，已跳过")
                routeIndex += 1
                continue
            }
            let routeObj = routeVal.asObject().getFields()

            if (!routeObj.contains("id")) {
                logger.info("警告：第 ${routeIndex + 1} 个路由缺少 'id' 字段，已跳过")
                routeIndex += 1
                continue
            }
            let idVal = routeObj.get("id").getOrThrow()
            let uriVal = routeObj.get("uri").getOrThrow()
            if (ConfigManager.getKind(idVal.kind()) != 3) {
                logger.info("警告：第 ${routeIndex + 1} 个路由的 'id' 不是字符串类型，已跳过")
                routeIndex += 1
                continue
            }
            
            let routeId = idVal.asString().toString()
            let routeUri = uriVal.asString().toString()
            let weightmap = HashMap<String, Int64>()

            if (!routeObj.contains("predicates")) {
                routeIndex += 1
                continue
            }
            let predicatesVal = routeObj.get("predicates").getOrThrow()
            if (ConfigManager.getKind(predicatesVal.kind()) != 2) {
                logger.info("警告：路由 '${routeId}' 的 'predicates' 字段不是数组，已跳过")
                routeIndex += 1
                continue
            }
            let predicatesArr = predicatesVal.asArray()
            for (predVal in predicatesArr.getItems()) {
                if (ConfigManager.getKind(predVal.kind()) == 3) {
                    let predStr = predVal.asString().getValue().replace(" ", "")
                    if (predStr.contains("Weight=")) {
                        let weightStr = predStr.split("Weight=")[1].replace(" ", "") 
                        let wmap = weightStr.split(",")  
                        if (wmap.size < 2) {
                            logger.info("ERROR: Invalid Weight string format (expected 'group, weight'): ${predStr}")
                            return result
                        }
                        let grouppart = wmap[0].replace(" ", "")
                        let weightpart = wmap[1].replace(" ", "")
                        if (grouppart.isEmpty() || weightpart.isEmpty()) {
                            logger.info("ERROR: Invalid Weight string format (expected 'group, weight'): ${predStr}")
                            return result
                        }
                        let weightdata = Int64.parse(weightpart)
                        weightmap.add(grouppart, weightdata)
                    }
                } else if (ConfigManager.getKind(predVal.kind()) == 1) {
                    let predObj = predVal.asObject().getFields()
                    if (predObj.contains("name")) {
                        let nameVal = predObj.get("name").getOrThrow()
                        if (ConfigManager.getKind(nameVal.kind()) != 3 || nameVal.asString().getValue() != "weight") {
                            continue  
                        }
                        if (!predObj.contains("args")) {
                            logger.info("ERROR: Missing 'args' in Weight object: ${predObj}")
                            break
                        }
                        
                        let pweight = predObj.get("args").getOrThrow()
                        if (ConfigManager.getKind(pweight.kind()) != 1) {
                            logger.info("ERROR: 'args' must be a JSON object")
                            return result
                        }
                        let argsObj = pweight.asObject().getFields()
                        if (!argsObj.contains("group") || !argsObj.contains("weight")) {
                            logger.info("ERROR: Missing 'group' or 'weight' in Weight args: ${argsObj}")
                            return result
                        }
                        let groupVal = argsObj.get("group").getOrThrow()
                        let weightVal = argsObj.get("weight").getOrThrow()
                        if (ConfigManager.getKind(groupVal.kind()) != 3 || ConfigManager.getKind(weightVal.kind()) != 4) {
                            logger.info("ERROR: 'group' must be strings and 'weight' must be ints in Query: ${argsObj}")
                            return result
                        }
                        let groupdata = groupVal.asString().getValue().replace(" ", "")
                        let weightpart = weightVal.asInt().getValue()
                        if (groupdata.isEmpty()) {
                            logger.info("ERROR: Invalid Weight string format (expected 'group, weight'): ${argsObj}")
                            return result
                        }
                        weightmap.add(groupdata, weightpart)
                    }
                }
            }
            result.add(routeId.replace('"', ""), weightmap)
            routeIndex += 1
        }
        return result
    }
}