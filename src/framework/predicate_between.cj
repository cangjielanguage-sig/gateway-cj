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
    
