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
import std.regex.*
import std.crypto.digest.*
import gateway_cj.framework.log.*

public class NacosDataFetcher {
    private static let logger:Logger = Logger.getLogger()

    //Nacos服务列表
    private var instanceBaseUrl: String = ""  
    private var instancePath: String = ""  
    private var NamespaceId: String = ""
    private var healthyOnly: String = ""  
    private var instancename: String = ""
    private var instancepass: String = ""

    //Nacos服务管理 
    private var ServicePath: String = ""
    private var defaultNamespaceId: String = ""
    //分组（分组查询时使用）
    //private var groupName: String = ""

    public init(surl: String, suser: String, spass: String, spath: String, lpath: String, sspace: String, lspace:String, health: String) {
        instanceBaseUrl = surl
        instancename = suser
        instancepass = spass
        instancePath = spath
        ServicePath = lpath
        NamespaceId = sspace
        defaultNamespaceId = lspace
        healthyOnly = health
    }

    /**
     * 获取 Nacos 服务实例
     * @param serviceName 服务名
     * @param onServiceDataReceived 每次成功获取后调用，传入实例列表
     */
    public func getService(): HashMap<String, ArrayList<String>> {

        let pagediscovery = NacosServicePageDiscovery(instanceBaseUrl, instancename, instancepass, ServicePath, defaultNamespaceId)

        let listdiscovery = NacosServiceDiscovery(instanceBaseUrl, instancename, instancepass, instancePath, NamespaceId, healthyOnly)

        let serviceOpt = pagediscovery.getAllServiceNames().getOrThrow()
        if (serviceOpt.size == 0) {
            logger.info("Nacos未对接服务")
            return HashMap<String, ArrayList<String>>()
        } else {
            let allService = HashMap<String, ArrayList<String>>()
            for (serviceName in serviceOpt) {
                let instancesOpt = listdiscovery.getInstances(serviceName)
                let allInstances = ArrayList<String>()
                if (instancesOpt.isNone()) {
                    logger.info("服务 ${serviceName} 无可用实例")
                } else {
                    for (instances in instancesOpt.getOrThrow()) {
                        allInstances.add(instances)
                    }  
                }
                allService.add(serviceName, allInstances)
            }
            return allService
        }
    }
}
