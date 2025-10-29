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
import stdx.encoding.json.*
import std.collection.*
import std.regex.*
import gateway_cj.framework.log.*
import gateway_cj.framework.tools.*

/**
* Nacos服务管理列表发现与订阅
*/
public class NacosServicePageDiscovery {
    private static let logger:Logger = Logger.getLogger()

    //Nacos服务地址
    //private let nacosBaseUrl: String = "http://xxxx:8848"
    private var nacosBaseUrl: String = ""  //Nacos服务地址，通常和配置地址相同，暂定从配置上获取
    //查询服务实例的API路径
    private var servicePath: String = ""  //写死："/nacos/v1/ns/service/list"
    //命名空间（默认：public）
    private var defaultNamespaceId: String = ""
    //分组（分组查询时使用）
    //private var groupName: String = ""
    //权鉴信息（仅在开启鉴权时使用）
    private var username: String = ""
    private var password: String = ""  

    public init(url: String, user: String, passwd: String, path: String, space: String) {
        nacosBaseUrl = url
        username = user
        password = passwd
        servicePath = path
        defaultNamespaceId = space
    }

    public func getAllServiceNames(): Option<List<String>> {
        let client = ClientBuilder().build()
        let allServices = ArrayList<String>()
        var currentPage = 1
        let pageSize = 1000  
        var totalCount = -1  //总服务数
        try {
            while (true) {
                let url = buildPagedServiceListUrl(currentPage, pageSize)
                let request = buildServiceListRequest(url)
                let response = client.send(request)
                if (response.status != 200) {
                    logger.info("获取第${currentPage}页失败:${response.status}")
                    return Option.None
                }
                //解析响应
                let fetchedServices = parseServiceListResponse(response)
                //第一次获取时，记录 totalCount
                if (totalCount == -1) {
                    let responseCount = client.send(request)
                    if (responseCount.status != 200) {
                        logger.info("获取第服务总数页失败:${response.status}")
                        return Option.None
                    }
                    let count = parseCount(responseCount)
                    if (count >= 0) {
                        totalCount = count
                        logger.info("Nacos服务列表总服务数: ${totalCount}")
                    }
                }
                //添加到缓存
                for (servicename in fetchedServices) {
                    allServices.add(servicename)
                }
                //已缓存数量<总数 → 继续拉取
                if (allServices.size < totalCount) {
                    currentPage += 1
                    continue
                }
                break
            }
            logger.info("获取全部${allServices.size}个服务")
            return Option.Some(allServices)
        } catch (e: Exception) {
            logger.error("获取服务列表失败:${e.message}")
            return Option.None
        } finally {
            client.close()
        }
    }

    private func buildPagedServiceListUrl(pageNo: Int, pageSize: Int): String {
        let baseUrl = nacosBaseUrl + servicePath
        let queryParams = HashMap<String, String>([
            ("namespaceId", defaultNamespaceId),
            ("pageNo", pageNo.toString()),
            //("groupName", "DEFAULT_GROUP"),   //分组查询
            ("pageSize", pageSize.toString())
        ])
        let formBody = FormBody(queryParams)
        let queryString = formBody.encode()
        return baseUrl + "?" + queryString
    }

    private func buildServiceListRequest(url: String): HttpRequest {
        return HttpRequestBuilder()
            .method("GET")
            .url(url)
            .header("Accept", "application/json")
            //如果 Nacos 开启了鉴权，需要添加用户名密码
            .header("username", username)
            .header("password", password)
            .build()
    }

    private func parseServiceListResponse(response: HttpResponse): ArrayList<String> {
        /* 旧读取流
        * let buffer = Array<Byte>(4096, repeat: 0)
        * let length = response.body.read(buffer)
        * let responseData = String.fromUtf8(buffer[..length])
        */
        //新读取流
        let responseData = StreamTools.readInputStream(response.body)
        //解析JSON
        let jsonValue = JsonValue.fromStr(responseData)
        //提取servicelist 数组
        let nacosServicelist = jsonValue.asObject().getFields()
        //println(nacosServicelist)
        let serviceNamelist = nacosServicelist.get("doms").getOrThrow()
        let serviceNames = ArrayList<String>()
        let listKind = ConfigManager.getKind(serviceNamelist.kind())
        if (listKind == 2) {
            //servicelist 是数组 [ ... ]
            let nameArray = serviceNamelist.asArray().getItems()
            for (item in nameArray) {
                if (ConfigManager.getKind(item.kind()) == 3) {
                    //数组项是字符串
                    let nameStr = item.asString().getValue().replace(" ", "")
                    if (!nameStr.isEmpty()) {
                        serviceNames.add(nameStr)  //添加每个 name 字符串
                    }
                } else {
                    logger.info("ERROR: Each item in 'servicelist' array must be a string, but found: ${item}")
                }
            }    
        } else if (listKind == 3) {
            //兼容：servicelist 是单个字符串，此类型在配置合并时遗漏，稍后需完善
            let serviceStr = serviceNamelist.asString().getValue().replace(" ", "")
            if (!serviceStr.isEmpty()) {
                serviceNames.add(serviceStr)
            }
        }
       return serviceNames
    }

    private func parseCount(response: HttpResponse): Int64 {
        let buffer = Array<Byte>(4096, repeat: 0)
        let length = response.body.read(buffer)
        let responseData = String.fromUtf8(buffer[..length])
        let jsonValue = JsonValue.fromStr(responseData)
        let nacosServicelist = jsonValue.asObject().getFields()
        //println(nacosServicelist)
        let serviceNamelist = nacosServicelist.get("count").getOrThrow()
        var count = -1
        let listKind = ConfigManager.getKind(serviceNamelist.kind())
        if (listKind == 3) {
            let totalcount = serviceNamelist.asInt().getValue()
            if (totalcount != 0) {
                count = totalcount
            }
        }
       return count 
    }
}
