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
import stdx.net.http.*
import stdx.encoding.json.*
import std.collection.*
import std.regex.*
import gateway_cj.framework.log.*
import gateway_cj.framework.tools.*

/**
* Nacos服务发现与订阅
*/
public class NacosServiceDiscovery {
    private static let logger:Logger = Logger.getLogger()

    //Nacos服务地址
    //private let nacosBaseUrl: String = "http://xxxx:8848"
    private var nacosBaseUrl: String = ""  //Nacos服务地址，通常和配置地址相同，暂定从配置上获取
    //查询服务实例的API路径
    private var instanceListPath: String = ""  //写死："/nacos/v1/ns/instance/list"
    //命名空间（默认：public）
    private var defaultNamespaceId: String = ""
    //是否只查询健康实例（默认：true）
    private var healthyOnly: String = ""  //原则上可删去，但为防止获取到多余信息，建议保留
    //权鉴信息（仅在开启鉴权时使用）
    private var username: String = ""
    private var password: String = ""  

    public init(url: String, user: String, passwd: String, path: String, space: String, health: String) {
        nacosBaseUrl = url
        username = user
        password = passwd
        instanceListPath = path
        defaultNamespaceId = space
        healthyOnly = health
    }

    /**
     * 查询指定服务名的所有健康实例
     * @param serviceName 服务名称，从配置中获取
     * @return Option<List<String>> 实例信息列表，格式为 "instanceId/ip:port/healthy"
     * 若请求失败或无实例，返回 None
     */
    public func getInstances(serviceName: String): Option<List<String>> {
        let client = ClientBuilder().build()
        let url = buildRequestUrl(serviceName)
        let request = buildRequest(url)
        let response = client.send(request)
        try {
            if (response.status == 200) {
                // 请求成功
                // logger.info("API请求成功!")
                let instanceList = parseResponse(response)
                return Option<List<String>>.Some(instanceList)
            } else {
                logger.info("API请求失败:" + response.status.toString())
                return Option<List<String>>.None
            }
        } finally {
            //关闭响应
            client.close()
        }
    }

    /**
     * 构建请求 URL
     * @param serviceName 服务名
     * @return 完整的请求 URL
     */
    private func buildRequestUrl(serviceName: String): String {
        let baseUrl = nacosBaseUrl + instanceListPath
        let queryParams = HashMap<String, String>([
            ("serviceName", serviceName),
            ("namespaceId", defaultNamespaceId),
            ("healthyOnly", healthyOnly)
        ])
        let formBody = FormBody(queryParams)
        let queryString = formBody.encode()
        return baseUrl + "?" + queryString
    }

    /**
     * 构造 HTTP 请求
     * @param url 请求地址
     * @return HttpRequest 对象
     */
    private func buildRequest(url: String): HttpRequest {
        return HttpRequestBuilder()
            .method("GET")
            .url(url)
            .header("Accept", "application/json")
            //注意：鉴权头仅在开启鉴权时使用
            //鉴权值必须和Nacos上所配置的严格相同
            //包括输入法在内的各种原因都可能导致错误
            .header("username", username)
            .header("password", password)
            .build()
    }

    /**
     * 解析 HTTP 响应体，提取实例信息
     * @param responseBody 响应体
     * @return ArrayList<String> 格式为 "instanceId/ip:port/healthy"
     */
    private func parseResponse(responseBody: HttpResponse): ArrayList<String> {
        /* 
        * 旧读取流
        * let buffer = Array<Byte>(4096, repeat: 0)
        * let length = responseBody.body.read(buffer)
        * let rspdata = String.fromUtf8(buffer[..length])
        */
        //新读取流
        let rspdata = StreamTools.readInputStream(responseBody.body)
        var jv: JsonValue = JsonValue.fromStr(rspdata)
        //测试用代码：查看提取到的服务实例列表（无空格换行符）
        //logger.info(rspdata)

        //转换为JSON格式字符串（带缩进），用于多行匹配调试
        //var jv: JsonValue = JsonValue.fromStr(rspdata)
        //var prettyres = jv.toJsonString()
        //logger.info(prettyres)
        var instances = ArrayList<String>()
        var hosts = jv.asObject().getFields().get("hosts").getOrThrow()
        if (ConfigManager.getKind(hosts.kind()) == 2) {
            let hostArry = hosts.asArray().getItems()
            if (hostArry.isEmpty()) {
                logger.info("服务数据异常：${hosts}")
                return instances
            } else {
                for (host in hostArry) {
                    var instanceId = host.asObject().getFields().get("instanceId").getOrThrow()  //使用命名组
                    var ip = host.asObject().getFields().get("ip").getOrThrow()
                    var port = host.asObject().getFields().get("port").getOrThrow()
                    var healthy = host.asObject().getFields().get("healthy").getOrThrow()
                    if (!instanceId.toString().isEmpty() && healthy.asBool().getValue() == true) {
                        let cleanIp = ip.toString().replace('"', '')
                        instances.add(cleanIp + ":" + port.toString())
                    } else {
                        logger.info("服务数据异常：${host}")
                        return instances
                    }  
                }
            }
        } else {
            logger.info("服务数据异常：${hosts}")
            return instances
        }
        return instances
    }

    // 辅助方法：可在此添加重试、缓存、健康检查等扩展功能
    // 示例：添加缓存机制（暂不实现）
    /*
    private var cache: HashMap<String, List<String>> = HashMap<String, List<String>>()
    private var cacheTime: HashMap<String, Int64> = HashMap<String, Int64>()
    private let cacheTtl: Int64 = 30000 // 30秒
    */
}