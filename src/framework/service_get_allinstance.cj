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
