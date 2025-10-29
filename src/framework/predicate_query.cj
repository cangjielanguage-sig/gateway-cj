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
* Query路由断言获取
*/
public class QueryPredicateParser {
    private static let logger:Logger = Logger.getLogger()
    public func QueryDataMatch(configJson: JsonValue): HashMap<String, ArrayList<String>> {
        let result = HashMap<String, ArrayList<String>>()

        let kind = ConfigManager.getKind(configJson.kind())

        if (kind == 3) {
            //处理字符串形式："Query=color, gree."
            let predStr = configJson.asString().getValue().replace(" ", "")
            if (predStr.contains("Query=")) {
                let queryStr = predStr.split("Query=")[1].replace(" ", "") 
                let parts = queryStr.split(",", 2)  //先拆成两部分
                if (parts.size < 2) {
                    logger.info("ERROR: Invalid Query string format (expected 'param, regexp'): ${predStr}")
                    return result
                }
                let paramName = parts[0].replace(" ", "")
                let regexpStr = parts[1].replace(" ", "")
                if (paramName.isEmpty()) {
                    logger.info("ERROR: Query parameter name is empty in: ${predStr}")
                    return result
                }
                if (regexpStr.isEmpty()) {
                    logger.info("WARNING: Empty regexp for param '${paramName}' in string format")
                }
                //初始化 list 并添加
                if (!result.contains(paramName)) {
                    result.add(paramName, ArrayList<String>())
                }
                result.get(paramName).getOrThrow().add(regexpStr)
            } else {
                logger.info("WARNING: String does not start with 'Query=': ${predStr}")
            }
        } else if (kind == 1) {
            //处理对象形式：{ "name": "Query", "args": { "param": "...", "regexp": "..." } }
            let predObj = configJson.asObject().getFields()
            if (!predObj.contains("name")) {
                return result
            }
            let nameVal = predObj.get("name").getOrThrow()
            if (ConfigManager.getKind(nameVal.kind()) != 3 || nameVal.asString().getValue() != "Query") {
                return result  // 不是 Query 类型，直接返回
            }
            if (!predObj.contains("args")) {
                logger.info("ERROR: Missing 'args' in Query object: ${predObj}")
                return result
            }
            let argsVal = predObj.get("args").getOrThrow()
            if (ConfigManager.getKind(argsVal.kind()) != 1) {
                logger.info("ERROR: 'args' must be a JSON object")
                return result
            }
            let argsObj = argsVal.asObject().getFields()
            if (!argsObj.contains("param") || !argsObj.contains("regexp")) {
                logger.info("ERROR: Missing 'param' or 'regexp' in Query args: ${argsObj}")
                return result
            }
            let paramVal = argsObj.get("param").getOrThrow()
            let regexpVal = argsObj.get("regexp").getOrThrow()
            if (ConfigManager.getKind(paramVal.kind()) != 3 || ConfigManager.getKind(regexpVal.kind()) != 3) {
                logger.info("ERROR: 'param' and 'regexp' must be strings in Query: ${argsObj}")
                return result
            }
            let paramName = paramVal.asString().getValue().replace(" ", "")
            let regexpStr = regexpVal.asString().getValue().replace(" ", "")
            if (paramName.isEmpty()) {
                logger.info("ERROR: Query parameter name is empty in: ${argsObj}")
                return result
            }
            if (regexpStr.isEmpty()) {
                logger.info("WARNING: Empty regexp for param '${paramName}'")
            }
            //初始化 list 并添加 regexp
            if (!result.contains(paramName)) {
                result.add(paramName, ArrayList<String>())
            }
            let regexpList = regexpStr.split("|")
            for (regexp in regexpList) {
                result.get(paramName).getOrThrow().add(regexp.replace(" ", ""))
            }
        } else {
            logger.info("ERROR: Unsupported JSON type for QueryMatch, expected string or object, got kind: ${kind}")
        }
        return result
    }
}  