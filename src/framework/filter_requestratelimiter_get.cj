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
import stdx.encoding.json.*
import gateway_cj.framework.log.*

/**
* 限流器配置获取
* 适配全局限流器
*/
public class RequestRateLimiterParser {
    private static let logger:Logger = Logger.getLogger()
    public func RateLimiterParser(configJson: JsonValue) : String {
        var replenishRate = 0
        var burstCapacity = 0
        var result = String()
        if (ConfigManager.getKind(configJson.kind()) == 3) {
            //处理字符串形式："RequestRateLimiter=10:20"
            let predStr = configJson.asString().getValue()
            if (predStr.startsWith("RequestRateLimiter=")) {
                let bucketStr = predStr.split("RequestRateLimiter=")[1]
                if (bucketStr.isEmpty()) {
                    logger.info("ERROR: RemoveResponseHeader name is empty: ${predStr}")
                } else {
                    result = bucketStr
                }
            }
        } else if (ConfigManager.getKind(configJson.kind()) == 1) {
            //处理对象形式：{ "name": "RequestRateLimiter", "args": { "replenish-rate": [ "..." ] } }
            let predObj = configJson.asObject().getFields()
            if (predObj.contains("name")) {
                let nameVal = predObj.get("name").getOrThrow()
                //检查 name 是否为字符串且等于 "RequestRateLimiter"
                if (ConfigManager.getKind(nameVal.kind()) == 3 && nameVal.asString().getValue() == "RequestRateLimiter") {
                    if (predObj.contains("args")) {
                        let argsVal = predObj.get("args").getOrThrow()
                        //确保 args 是一个对象
                        if (ConfigManager.getKind(argsVal.kind()) == 1) {
                            let argsObj = argsVal.asObject().getFields() 
                            if (argsObj.contains("replenish-rate")) {
                                let rateVal = argsObj.get("replenish-rate").getOrThrow()
                                let rateKind = ConfigManager.getKind(rateVal.kind())
                                if (rateKind == 4) {
                                    let rateInt = rateVal.asInt().getValue()
                                    if (rateInt > 0) {
                                        replenishRate = rateInt
                                    } else {
                                        logger.info("ERROR: 'replenish-rate' could not less than 0, but found: ${rateInt}")
                                    }
                                } else {
                                    logger.info("ERROR: 'replenish-rate' must be a Int, but found kind: ${rateKind}")
                                }
                            }
                            if (argsObj.contains("burst-capacity")) {
                                let capacityVal = argsObj.get("burst-capacity").getOrThrow()
                                let capacityKind = ConfigManager.getKind(capacityVal.kind())
                                if (capacityKind == 4) {
                                    let capacityInt = capacityVal.asInt().getValue()
                                    if (capacityInt > replenishRate) {
                                        burstCapacity = capacityInt
                                    } else {
                                        logger.info("ERROR: 'burst-capacity' could not less than 'replenish-rate', but found: ${capacityInt}")
                                    }
                                } else {
                                    logger.info("ERROR: 'burst-capacity' must be a Int, but found kind: ${capacityKind}")
                                }
                            }
                        } else {
                            logger.info("ERROR: 'args' must be a JSON object")
                        }
                    } else {
                        logger.info("ERROR: Missing 'args' field in Method predicate")
                    }
                }
            }
        }
        result = replenishRate.toString() + ":" + burstCapacity.toString()
        return result
    }
}
