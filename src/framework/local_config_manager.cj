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
import std.fs.*
import std.io.*
import gateway_cj.framework.log.*

/**
* 本地服务配置获取
*/
public class LocalConfigManager {
    private static let logger:Logger = Logger.getLogger()
    //配置缓存：key为配置文件路径，value为配置内容
    private var configCache: HashMap<String, String> = HashMap<String, String>()
    
    /*
    * 本地服务配置获取函数
    * 暂时手动录入配置路径进行获取，后续可修改从环境变量中获取
    * 注意，仓颉严格检测字符串格式，部分路径常用的字符组合不合法，不能直接使用拷贝的路径 
    * 合法的路径示例："D:/workspace_springcloud/spring_cloud_syh/src/main/resources/application.yml"
    */
    public func getConfig(configPath: String): String {
        //校验传入路径是否为空
        if (configPath.isEmpty()) {
            logger.info("错误：配置文件路径不能为空")
            return ""
        }

        let path = canonicalize(configPath) //规范化路径
        let configPathKey = path.toString()

        //查询是否已缓存
        if (configCache.contains(configPathKey)) {
            return configCache.get(configPathKey).getOrThrow()
        }

        //检查文件是否存在
        if (!exists(path)) {
            logger.info("本地配置文件不存在: ${configPathKey}")
            let emptyConfig = ""
            configCache.add(configPathKey, emptyConfig)
            return emptyConfig
        }

        //检查是否为yml或yaml文件，如不需要则删去这部分配置
        if (path.extensionName != "yml" && path.extensionName != "yaml") {
            logger.info("配置路径不是合法文件: ${configPathKey}")
            let emptyConfig = ""
            configCache.add(configPathKey, emptyConfig)
            return emptyConfig
        }

        //以只读模式打开文件
        var file: File = File(path, Read)
        let fileContent = readFileContent(file)
        file.close()

        //缓存并返回
        configCache.add(configPathKey, fileContent)
        return fileContent
    }

    private func readFileContent(file: File): String {
        let bytes: Array<Byte> = readToEnd(file)
        return String.fromUtf8(bytes)
    }

    /**
     * 辅助函数
     * 清空全部配置缓存
     */
    public func clearCache(): Unit {
        configCache.clear()
    }

    /**
     * 辅助函数
     * 清除指定路径配置缓存
     */
    public func reloadConfig(configPath: String): String {
        let key = canonicalize(configPath).toString()
        configCache.remove(key)
        return getConfig(configPath)
    }
}



