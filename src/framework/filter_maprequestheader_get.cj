package gateway_cj.framework

import stdx.encoding.json.*
import std.collection.*
import gateway_cj.framework.log.*

/**
* MapRequestHeader网关过滤器获取
*/
public class MapRequestHeaderFilterParser {
    private static let logger:Logger = Logger.getLogger()
    public func MapRequestHeaderDateMatch(configJson: JsonValue) : String {
        var result = String()  

        if (ConfigManager.getKind(configJson.kind()) == 3) {
            //处理字符串形式："MapRequestHeader=Blue, X-Request-Red"
            let predStr = configJson.asString().getValue()
            if (predStr.startsWith("MapRequestHeader=")) {
                let headerStr = predStr.split("MapRequestHeader=")[1]
                if (headerStr.isEmpty()) {
                    logger.info("ERROR: MapRequestHeader config is empty: ${predStr}")
                } else {
                    result = headerStr
                }
            }
        }  else if (ConfigManager.getKind(configJson.kind()) == 1) {
            //处理对象形式：{ "name": "MapRequestHeader", "args": { "fromHeader": "...", "toHeader": "..." } }
            let predObj = configJson.asObject().getFields()
            if (predObj.contains("name")) {
                let nameVal = predObj.get("name").getOrThrow()
                if (ConfigManager.getKind(nameVal.kind()) == 3 && nameVal.asString().getValue() == "MapRequestHeader") {
                    if (predObj.contains("args")) {
                        let argsVal = predObj.get("args").getOrThrow()
                        if (ConfigManager.getKind(argsVal.kind()) == 1) {
                            let argsObj = argsVal.asObject().getFields() //获取 args 对象的字段
                            if (argsObj.contains("fromHeader") && argsObj.contains("toHeader")) {
                                let from = argsObj.get("fromHeader").getOrThrow()
                                let to = argsObj.get("toHeader").getOrThrow()
                                if (ConfigManager.getKind(from.kind()) == 3 && ConfigManager.getKind(to.kind()) == 3) {
                                    let fromdata = from.asString().getValue().replace(" ", "")
                                    let todata = to.asString().getValue().replace(" ", "")
                                    if (fromdata.isEmpty() || todata.isEmpty()) {
                                        logger.info("ERROR: MapRequestHeader config is empty: ${argsObj}")
                                    } else {
                                        result = fromdata + ", " + todata
                                    } 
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