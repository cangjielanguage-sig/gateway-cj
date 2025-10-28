package gateway_cj.framework

import stdx.encoding.json.*
import std.collection.*
import gateway_cj.framework.log.*

/**
* SetStatus网关过滤器获取
*/
public class SetStatusFilterParser {
    private static let logger:Logger = Logger.getLogger()
    public func SetStatusDateMatch(configJson: JsonValue) : String {
        var result = String()  

        if (ConfigManager.getKind(configJson.kind()) == 3) {
            //处理字符串形式："SetStatus=401"
            let predStr = configJson.asString().getValue()
            if (predStr.startsWith("SetStatus=")) {
                let statuStr = predStr.split("SetStatus=")[1]
                if (statuStr.isEmpty()) {
                    logger.info("ERROR: SetStatus config is empty: ${predStr}")
                } else {
                    result = statuStr
                }
            }
        }  else if (ConfigManager.getKind(configJson.kind()) == 1) {
            //处理对象形式：{ "name": "SetStatus", "args": { "status": "..." }
            let predObj = configJson.asObject().getFields()
            if (predObj.contains("name")) {
                let nameVal = predObj.get("name").getOrThrow()
                if (ConfigManager.getKind(nameVal.kind()) == 3 && nameVal.asString().getValue() == "SetStatus") {
                    if (predObj.contains("args")) {
                        let argsVal = predObj.get("args").getOrThrow()
                        if (ConfigManager.getKind(argsVal.kind()) == 1) {
                            let argsObj = argsVal.asObject().getFields() //获取 args 对象的字段
                            if (argsObj.contains("status")) {
                                let status = argsObj.get("status").getOrThrow()
                                if (ConfigManager.getKind(status.kind()) == 3) {
                                    let statusdata = status.asString().getValue().replace(" ", "")
                                    if (statusdata.isEmpty()) {
                                        logger.info("ERROR: SetStatus config is empty: ${argsObj}")
                                    } else {
                                        result = statusdata
                                    } 
                                } else if (ConfigManager.getKind(status.kind()) == 4) {
                                    let statusdata = status.asInt().getValue()
                                    if (statusdata is Nothing) {
                                        logger.info("ERROR: SetStatus config is empty: ${argsObj}")
                                    } else {
                                        result = statusdata.toString()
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