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
import std.convert.*
import std.unicode.*
import gateway_cj.framework.log.*

/**
* Weight路由断言获取
*/
public class WeightPredicateParser {
    private static let logger:Logger = Logger.getLogger()
    public func WeightDateMatch(configdata: String): HashMap<String, HashMap<String, Int64>> {
        let result: HashMap<String, HashMap<String, Int64>> = HashMap()
        var routeid = ArrayList<String>()
        var routecount = 0
        var isend = false

        //判断是否为空
        if (configdata.isEmpty() || configdata.size == 0) {
            logger.info("Not find configdata")
            return result 
        }

        //按行分割配置内容
        let lines = configdata.split("\n")
        let length = lines.size

        //遍历每一行寻找predicates部分
        for (i in 0 .. length) { 
            //去除首尾空白字符并跳过空行或注释
            let line = lines[i]
            let trimmedLine = line.trim()
            if (trimmedLine.size == 0 || trimmedLine.startsWith("#")) {
                continue
            }

            //通过"- id:"分割每个路由
            if (trimmedLine.startsWith("- id:")) {
                routecount = routecount + 1
                routeid.add(trimmedLine.split("- id:")[1].split("#")[0].trim())
                let weightmap: HashMap<String, Int64> = HashMap()
                let count = i + 1

                for (j in count .. length) { 
                    let nextline = lines[j]
                    let lengthcount = j
                    let trimmednextLine = nextline.trim()

                    if (lengthcount == (length - 1)) { //判断是否为结尾
                        isend = true
                    } else {
                        isend = false
                    }

                    if (trimmednextLine.startsWith("- id:") || isend == true) {
                        if (!weightmap.isEmpty()) {
                            result.add(routeid[routecount - 1], weightmap)
                        }
                        break
                    }

                    //检查是否包含"RemoteAddr="的配置格式
                    if (trimmednextLine.startsWith("- Weight=")) {
                        //提取"Query="后面的部分
                        let weightdata1 = trimmednextLine.split("- Weight=")[1].split("#")[0].trim()
                        //存入哈希表
                        let weightpart1 = weightdata1.split(",")
                        if (weightpart1.size < 2) {
                            logger.info("ERROR: invalid Weight format: missing value regex -> ${trimmednextLine}")
                            continue
                        } else {
                            let group1 = weightpart1[0].trim()
                            let snumber = weightpart1[1].trim()
                            let weight1 = Int64.parse(snumber)
                            if (group1 != "" && weight1 >= 0) {
                                weightmap.add(group1, weight1)

                            } else {
                                logger.info("ERROR: invalid Weight format: missing value regex -> ${trimmednextLine}")
                                continue
                            }
                        }
                    }

                    //检查是否包含"- name: Weight"的时间格式
                    if (trimmednextLine.startsWith("- name: Weight")) {
                        let lastcount = j + 1
                        var nextcount = 0 //判断是否为连续行
                        var group2 = ""
                        var weight2 = -1

                        for (k in lastcount .. length) { 
                            let lastline = lines[k]
                            let trimmedlastLine = lastline.trim()

                            if (trimmedlastLine.startsWith("- id:")) {
                                break
                            }
                            if (trimmedlastLine.startsWith("#") || trimmedlastLine.size == 0) {
                                continue
                            } else {
                                nextcount = nextcount + 1
                            }

                            //检查是否包含"group:"的配置格式
                            if (trimmedlastLine.startsWith("group:") && nextcount == 2) {
                                //提取"group:"后面的部分
                                let groupconfig = trimmedlastLine.split("group:", 2)[1].trim()
                                if (groupconfig.size != 0) {
                                    let groupdata2 = groupconfig.split("#")[0].trim()
                                    if (groupdata2 != "") {
                                        group2 = groupdata2
                                    } else {
                                        logger.info("ERROR: invalid group format: ${trimmednextLine}")
                                        break
                                    }
                                } else {
                                    logger.info("ERROR: invalid group format: ${trimmednextLine}")
                                    break
                                }
                            }

                            //检查是否包含"weight:"的配置格式
                            if (trimmedlastLine.startsWith("weight:") && nextcount == 3) {
                                //提取"weight:"后面的部分
                                let weightconfig = trimmedlastLine.split("weight:", 2)[1].trim()
                                if (weightconfig.size != 0) {
                                    let weightdata2 = weightconfig.split("#")[0].trim()
                                    if (weightdata2 != "") {
                                        weight2 = Int64.parse(weightdata2)
                                        if (group2 != "" && weight2 >= 0) {
                                            weightmap.add(group2, weight2)
                                        }
                                    } else {
                                        logger.info("ERROR: invalid weight format: ${trimmednextLine}")
                                        break
                                    }
                                } else {
                                    logger.info("ERROR: invalid weight format: ${trimmednextLine}")
                                    break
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