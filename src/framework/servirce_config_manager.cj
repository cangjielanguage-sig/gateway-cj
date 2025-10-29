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

import stdx.net.http.*
import std.collection.*
import gateway_cj.framework.log.*
import gateway_cj.framework.tools.*

/**
* Nacos服务配置获取
*/
public class NacosConfigManager {
    private static let logger:Logger = Logger.getLogger()

    //Nacos服务基础地址
    private var nacosBaseUrl: String = ""
    //获取配置的API路径
    private var configPath: String = ""
    //用户名和密码（仅在开启鉴权时使用，默认为：nacos）
    private var username: String = ""
    private var password: String = ""
    
    //配置缓存：key为"dataId@@group"，value为配置内容
    private var configCache: HashMap<String, String> = HashMap<String, String>()
    
    //HTTP客户端（可复用）
    //private var httpClient: Client = ClientBuilder().build()

    public init(url: String, user: String, passwd: String, path: String) {
        nacosBaseUrl = url
        username = user
        password = passwd
        configPath = path
    }
  
    /**
     * 获取指定 dataId 和 group 的配置内容
     * 若缓存中存在，则直接返回
     * 否则从 Nacos 拉取并缓存
     * 
     * @param dataId 配置项的 dataId
     * @param group 配置项的 group（默认为 DEFAULT_GROUP）
     * @return String 配置内容（纯文本）
     */
    public func getConfig(dataId: String, group: String): String {
        let cacheKey = "${dataId}@@${group}"
        //查询是否已缓存
        if (configCache.contains(cacheKey)) {
            return configCache.get(cacheKey).getOrThrow()
        }
        //构造请求URL
        let params = HashMap<String, String>([
            ("dataId", dataId),
            ("group", group)
        ])
        let formBody = FormBody(params)  
        let queryString = formBody.encode()
        let client = ClientBuilder().build()
        let url = "${nacosBaseUrl}${configPath}?${queryString}"
        //构造请求
        let request = HttpRequestBuilder()
            .method("GET")
            .url(url)
            .header("Accept", "text/plain")
            .header("Content-Type", "application/json")
            .header("username", username)
            .header("password", password)
            .build()
        var configContent: String = ""
        try {
            let response = client.send(request)
            try {
                // 判断响应状态
                if (response.status == 200) {
                // 成功日志
                // logger.info("配置获取成功: ${dataId}@@${group}")
                } else {
                    logger.info("配置获取失败: ${dataId}@@${group}, 状态码: ${response.status.toString()}")
                    let emptyConfig = ""
                    configCache.add(cacheKey, emptyConfig)
                    return emptyConfig
                }
                /*
                * 旧读取流
                * configContent = readResponseBody(response)
                */
                //新读取流
                configContent = StreamTools.readInputStream(response.body)
            } finally {
            //关闭响应
            client.close()
            }
            // 缓存并返回
            configCache.add(cacheKey, configContent)
            return configContent
        } catch (e: Exception) {
            logger.info("请求异常: ${e.message}")
            let emptyConfig = ""
            configCache.add(cacheKey, emptyConfig)
            return emptyConfig
        }
    }

    /**
     * 循环读取响应体，确保大文本完整读取
     * 避免因 buffer 大小限制导致内容截断
     * @param body 响应体输入流
     * @return String 完整的响应字符串
     * 暂时废弃
     */
    private func readResponseBody(response: HttpResponse): String {
        let buffer = Array<Byte>(4096, repeat: 0)  //缓冲区
        let result = StringBuilder()                //动态拼接字符串
        while (true) {
            let length = response.body.read(buffer)
            if (length <= 0) {
                break  //读取结束或出错
            }
            result.append(String.fromUtf8(buffer[0..length]))
        }
        
        return result.toString()
    }

    // 辅助方法：可在此添加清除缓存、刷新配置、监听变更等功能
    /**
     * 清除指定 dataId 和 group 的缓存
     * @param dataId 配置 dataId
     * @param group 配置 group
     */
    public func clearCache(dataId: String, group: String): Unit {
        let cacheKey = "${dataId}@@${group}"
        configCache.remove(cacheKey)
    }

    /**
     * 清空全部缓存
     */
    public func clearAllCache(): Unit {
        configCache.clear()
    }
}
