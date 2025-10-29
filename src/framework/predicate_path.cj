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
* Path路由断言获取
*/
public class PathPredicateParser {
    private static let logger:Logger = Logger.getLogger()
    public func PathDateMatch(configJson: JsonValue) : HashMap<String, Bool> {  
        
        let result = HashMap<String, Bool>()  

        if (ConfigManager.getKind(configJson.kind()) == 3) {
            //处理字符串形式："Path=/api/v1/**,..."
            let predStr = configJson.asString().getValue()
            if (predStr.startsWith("Path=")) {
                var endMatch = true
                let patternStr = predStr.split("Path=")[1]
                let patternList = patternStr.split(",")
                if (patternList.isEmpty()) {
                    logger.info("ERROR: Host pattern is empty: ${predStr}")
                } else {
                    let length = patternList.size - 1
                    if (patternList[length] == "true" || patternList[length] == "false") {
                        if (patternList[length] == "false") {
                            endMatch = false
                            for (i in 0 .. length) {
                                result.add(patternList[i].replace(" ", ""), endMatch)
                            }
                        } else {
                            for (i in 0 .. length) {
                                result.add(patternList[i].replace(" ", ""), endMatch)
                            }
                        }
                    } else {
                        for (pattern in patternList) {
                            result.add(pattern.replace(" ", ""), endMatch)
                        }
                    }
                }
            }
        }  else if (ConfigManager.getKind(configJson.kind()) == 1) {
            //处理对象形式：{ "name": "Path", "args": { ... } }
            let predObj = configJson.asObject().getFields()
            if (predObj.contains("name")) {
                let nameVal = predObj.get("name").getOrThrow()
                //检查 name 是否为字符串且等于 "Path"
                if (ConfigManager.getKind(nameVal.kind()) == 3 && nameVal.asString().getValue() == "Path") {
                    if (!predObj.contains("args")) {
                        logger.info("ERROR: Missing 'args' field in Path predicate")
                    }
                    let argsVal = predObj.get("args").getOrThrow()
                    //确保 args 是一个对象
                    if (ConfigManager.getKind(argsVal.kind()) != 1) {
                        logger.info("ERROR: 'args' must be a JSON object")
                    }
                    let argsObj = argsVal.asObject().getFields()
                    //解析 matchTrailingSlash：默认为 true
                    var matchTrailingSlash = true
                    if (argsObj.contains("matchTrailingSlash")) {
                        let mtsVal = argsObj.get("matchTrailingSlash").getOrThrow()
                        let mtsKind = ConfigManager.getKind(mtsVal.kind())
                        if (mtsKind == 5) { 
                            if (mtsVal.toString().replace(" ", "") == "false") {
                                matchTrailingSlash = false
                            }
                        } else {
                            logger.info("WARNING: 'matchTrailingSlash' must be a boolean, but found kind: ${mtsKind}. Using default 'true'.")
                        }
                    }
                    //检测 patterns 字段是否存在
                    if (!argsObj.contains("patterns")) {
                        logger.info("ERROR: Missing 'patterns' field in Path args: ${argsObj}")
                    }
                    let patternsVal = argsObj.get("patterns").getOrThrow()
                    let patternsKind = ConfigManager.getKind(patternsVal.kind())
                    if (patternsKind == 2) {
                        //patterns 是数组
                        let patternArray = patternsVal.asArray().getItems()
                        for (item in patternArray) {
                            if (ConfigManager.getKind(item.kind()) == 3) {
                                let patternStr = item.asString().getValue().replace(" ", "")
                                if (!patternStr.isEmpty()) {
                                    result.add(patternStr, matchTrailingSlash)
                                } else {
                                    logger.info("WARNING: Empty string found in 'patterns' array, skipped.")
                                }
                            } else {
                                logger.info("ERROR: Each item in 'patterns' array must be a string, but found: ${item}")
                            }
                        }
                    } else if (patternsKind == 3) {
                        //patterns 是单个字符串
                        let patternStr = patternsVal.asString().getValue().replace(" ", "")
                        if (!patternStr.isEmpty()) {
                            result.add(patternStr, matchTrailingSlash)
                        } else {
                            logger.info("ERROR: 'patterns' is an empty string")
                        }
                    } else {
                        logger.info("ERROR: 'patterns' must be a string or array of strings, but found kind: ${patternsKind}")
                    }
                }
            }
        }
        return result
    }
}   