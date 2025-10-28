package gateway_cj.framework

import stdx.encoding.json.*
import std.collection.*
import gateway_cj.framework.log.*

/**
* StripPrefix网关过滤器获取
*/
public class StripPrefixFilterParser {
    private static let logger:Logger = Logger.getLogger()
    public func StripPrefixDateMatch(configJson: JsonValue) : String {
        var result = String()  

        if (ConfigManager.getKind(configJson.kind()) == 3) {
            //处理字符串形式："StripPrefix=401"
            let predStr = configJson.asString().getValue()
            if (predStr.startsWith("StripPrefix=")) {
                let partsStr = predStr.split("StripPrefix=")[1]
                if (partsStr.isEmpty()) {
                    logger.info("ERROR: StripPrefix config is empty: ${predStr}")
                } else {
                    result = partsStr
                }
            }
        }  else if (ConfigManager.getKind(configJson.kind()) == 1) {
            //处理对象形式：{ "name": "StripPrefix", "args": { "parts": "..." }
            let predObj = configJson.asObject().getFields()
            if (predObj.contains("name")) {
                let nameVal = predObj.get("name").getOrThrow()
                if (ConfigManager.getKind(nameVal.kind()) == 3 && nameVal.asString().getValue() == "StripPrefix") {
                    if (predObj.contains("args")) {
                        let argsVal = predObj.get("args").getOrThrow()
                        if (ConfigManager.getKind(argsVal.kind()) == 1) {
                            let argsObj = argsVal.asObject().getFields() //获取 args 对象的字段
                            if (argsObj.contains("parts")) {
                                let parts = argsObj.get("parts").getOrThrow()
                                if (ConfigManager.getKind(parts.kind()) == 3) {
                                    let partsdata = parts.asString().getValue().replace(" ", "")
                                    if (partsdata.isEmpty()) {
                                        logger.info("ERROR: StripPrefix config is empty: ${argsObj}")
                                    } else {
                                        result = partsdata
                                    } 
                                } else if (ConfigManager.getKind(parts.kind()) == 4) {
                                    let partsdata = parts.asInt().getValue()
                                    if (partsdata is Nothing) {
                                        logger.info("ERROR: StripPrefix config is empty: ${argsObj}")
                                    } else {
                                        result = partsdata.toString()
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