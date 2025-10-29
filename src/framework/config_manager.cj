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

import yaml4cj.yaml.*
import std.posix.*
import std.io.*
import std.fs.*
import stdx.encoding.json.*
import std.collection.*
import gateway_cj.framework.log.*

public class ConfigManager {
    private static let logger:Logger = Logger.getLogger()
    public static func getKind(kind: JsonKind): Int64 {
        let idx = match (kind) {
            case JsonKind.JsObject => 1
            case JsonKind.JsArray => 2
            case JsonKind.JsString => 3
            case JsonKind.JsInt => 4
            case JsonKind.JsBool => 5
            case JsonKind.JsFloat => 6
            case JsonKind.JsNull => 7
        }

        return idx
    }

    private static func mergeJsonObjByKey(first: JsonObject, second: JsonObject) : JsonObject {
        var resultObj = JsonObject()
        var firstItems = first.getFields()
        for ((k, v) in firstItems) {
            resultObj.put(k, v)
        }

        var resultItems = resultObj.getFields()
        for ((k, v) in second.getFields()) {
            if (!resultObj.containsKey(k)) {
                resultObj.put(k, v)
            } else {
                if (getKind(v.kind()) == 1 && getKind(resultObj.get(k).getOrThrow().kind()) == 1) {
                    var mergeObj = mergeJsonObjByKey(resultObj.get(k).getOrThrow().asObject(), v.asObject())
                    resultObj.put(k, mergeObj)
                }
            }
        }

        return resultObj
    }

    private static func mergeJsonArrById(first: JsonArray, second: JsonArray) : JsonArray {
        var resultArr = JsonArray()
        var mapItems = HashMap<String, JsonObject>()
        for (item in first.getItems()) {
            if (getKind(item.kind()) == 1) {
                var itemObj = item.asObject()
                mapItems.add(itemObj.get("id").getOrThrow().asString().toString(), itemObj)
            }
        }

        // 补充没有的id
        for (item in second.getItems()) {
            if (getKind(item.kind()) == 1) {
                var itemObj = item.asObject()
                var id = itemObj.get("id").getOrThrow().asString().toString()
                if (!mapItems.contains(id)) {
                    mapItems.add(id, itemObj)
                }
            }
        }
        
        for ((k, v) in mapItems) {
            resultArr.add(v)
        }

        return resultArr
    }

    public static func mergeGatewayConfig(first: JsonValue, second: JsonValue) : JsonValue {
        if (getKind(second.kind()) != 1) {
            return first
        }
        var secondFields = second.asObject().getFields()

        if (getKind(first.kind()) != 1) {
            return second
        }
        var firstFields = first.asObject().getFields()

        var result : JsonValue = JsonObject()
        var resultFields = result.asObject().getFields()

        // 处理 "gateway" 标签
        if (!firstFields.contains("gateway") && secondFields.contains("gateway")) {
            resultFields.add(all : secondFields)
            return result
        } else if (firstFields.contains("gateway") && !secondFields.contains("gateway")) {
            resultFields.add(all : firstFields)
            return result
        }

        var resultGateway = JsonObject()
        var firstGateway = firstFields.get("gateway").getOrThrow().asObject()
        var secondGateway = secondFields.get("gateway").getOrThrow().asObject()

        // 处理 "globals" 标签
        var globalsString = "globals"
        if (firstGateway.containsKey(globalsString) && secondGateway.containsKey(globalsString)) {
            var obj = mergeJsonObjByKey(firstGateway.get(globalsString).getOrThrow().asObject(), secondGateway.get(globalsString).getOrThrow().asObject())
            resultGateway.put(globalsString, obj)
        } else if (firstGateway.containsKey(globalsString) && !secondGateway.containsKey(globalsString)) {
            resultGateway.put(globalsString, firstGateway.get(globalsString).getOrThrow().asObject())
        } else if (!firstGateway.containsKey(globalsString) && secondGateway.containsKey(globalsString)) {
            resultGateway.put(globalsString, secondGateway.get(globalsString).getOrThrow().asObject())
        }

        // 处理 "routes" 标签
        var routesString = "routes"
        if (firstGateway.containsKey(routesString) && secondGateway.containsKey(routesString)) {
            var arr = mergeJsonArrById(firstGateway.get(routesString).getOrThrow().asArray(), secondGateway.get(routesString).getOrThrow().asArray())
            resultGateway.put(routesString, arr)
        } else if (firstGateway.containsKey(routesString) && !secondGateway.containsKey(routesString)) {
            resultGateway.put(routesString, firstGateway.get(routesString).getOrThrow().asArray())
        } else if (!firstGateway.containsKey(routesString) && secondGateway.containsKey(routesString)) {
            resultGateway.put(routesString, secondGateway.get(routesString).getOrThrow().asArray())
        }

        resultFields.add("gateway", resultGateway)
        return result
    }

    private static func printJson(value: JsonValue): Unit {
        let kind = getKind(value.kind())

        if (kind == 1) {
            var obj = value.asObject()
            var items = obj.getFields()
            logger.info("type:asObject")
            for ((k, v) in items) {
                logger.info("key:${k}")
                printJson(v)
            }
        } else if(kind == 2) {
            logger.info("type:asArray")
            var arr = value.asArray()
            var items = arr.getItems()
            for (item in items) {
                printJson(item)
            }
        } else if (kind == 3) {
            var v = value.asString()
            logger.info("type:asString, value:${v}")
        } else if (kind == 4) {
            var v = value.asInt()
            logger.info("type:asInt, value:${v}")
        } else if (kind == 5) {
            var v = value.asBool()
            logger.info("type:asBool, value:${v}")
        } else if (kind == 6) {
            var v = value.asFloat()
            logger.info("type:asFloat, value:${v}")
        } else if (kind == 7) {
            var v = value.asNull()
            logger.info("type:asNull, value:${v}")
        }
    }

    public static func readYamlFromFile(path : String) : JsonValue {
        var fs: File = File(path, OpenMode.Read)
        if (fs.canRead()) {
            var res = Array<UInt8>(fs.length, repeat: 0)
            fs.read(res)
            fs.close()
            return decode(res)
        } else {
            throw Exception("file ${path} not exist.")
        }

        return JsonNull()
    }

    public static func readYamlFromBuffer(buffer : Array<UInt8>) : JsonValue {
        return decode(buffer)
    }

    private static func testYaml() : Unit {
        var first = readYamlFromFile("F:\\work\\cangjie\\config1.yaml")
        var second = readYamlFromFile("F:\\work\\cangjie\\config2.yaml")
        var empty = readYamlFromFile("F:\\work\\cangjie\\config3.yaml")
        first = mergeGatewayConfig(first, second)

        logger.info("${first.toJsonString()}")
    }

    public static func test() : Unit {
        testYaml()
    }
}