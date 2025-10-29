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

/**
* Between路由断言获取
*/
public class BetweenDateMatcher {
    //统一标准时间
    private var dateConfigConverter: DateConfigConverter = DateConfigConverter()

    public func extractBetweenTimes(configJson: JsonValue) : HashMap<String, String> {  
        
        let result = HashMap<String, String>()  

        if (ConfigManager.getKind(configJson.kind()) == 3) {
            //处理字符串形式："Between=2025-09-01T..."
            let predStr = configJson.asString().getValue()
            if (predStr.startsWith("Between=")) {
                let timeStr = predStr.split("Between=")[1]
                let timeList = timeStr.split(",")
                let time1 = timeList[0].replace(" ", "").replace("\"", "").replace(",", "")
                let time2 = timeList[1].replace(" ", "").replace("\"", "").replace(",", "")
                let utcTime1 = dateConfigConverter.convert(time1)
                let utcTime2 = dateConfigConverter.convert(time2)
                result.add(utcTime1, utcTime1)
            }
        }  else if (ConfigManager.getKind(configJson.kind()) == 1) {
            //处理对象形式：{ "name": "Between", "args": { "datetime1": "...", "datetime2": "..." } }
            let predObj = configJson.asObject().getFields()
            if (predObj.contains("name")) {
                let nameVal = predObj.get("name").getOrThrow()
                if (ConfigManager.getKind(nameVal.kind()) == 3 && nameVal.asString().getValue() == "Between") {
                    if (predObj.contains("args")) {
                        let argsVal = predObj.get("args").getOrThrow()
                        if (ConfigManager.getKind(argsVal.kind()) == 1) {
                            let argsObj = argsVal.asObject().getFields() //获取 args 对象的字段
                            if (argsObj.contains("datetime1") && argsObj.contains("datetime2")) {
                                let datetime1Val = argsObj.get("datetime1").getOrThrow()
                                let datetime2Val = argsObj.get("datetime2").getOrThrow()
                                if (ConfigManager.getKind(datetime1Val.kind()) == 3 && ConfigManager.getKind(datetime2Val.kind()) == 3) {
                                    let time1 = datetime1Val.asString().getValue().replace("\"", "").replace(",", "")
                                    let time2 = datetime2Val.asString().getValue().replace("\"", "").replace(",", "")
                                    let utcTime1 = dateConfigConverter.convert(time1)
                                    let utcTime2 = dateConfigConverter.convert(time2)
                                    result.add(utcTime1, utcTime2)
                                }
                            }
                        }   
                    }
                }
            }
        }
        return result
    }
}      
    
