package gateway_cj.framework

import std.collection.*
import std.time.*
import gateway_cj.framework.log.*
import std.unicode.UnicodeStringExtension

/**
* 负载均衡器
*/
public class LoadBalancer {
    private static let logger:Logger = Logger.getLogger()
    private let innerMetadataKey:String = "LoadBalancer"

    public func selectService(route: Route): Unit {
        roundRobin(route)
    }

    // 轮询
    private func roundRobin(route: Route): Unit {
        let lbStart = "lb://"
        if (!route.url.startsWith(lbStart)) {
            return
        }

        var urlArr = route.url.toRuneArray()
        urlArr = urlArr[lbStart.size..]
        var url = String(urlArr)
        var serviceName = url.split("/", 1, removeEmpty: false)[0].trim()
        logger.info("serviceName:${serviceName}")
        
        let serviceMap = GlobalParams.serviceMap
        let serviceMapIndex = GlobalParams.serviceMapIndex
        if (serviceMap.get(serviceName).isSome()) {
            let serviceArr = serviceMap.get(serviceName).getOrThrow()
            if (serviceArr.size <= 0) {
                throw Exception("cannot parser url:${route.url}, serviceName:${serviceName} list is empty")
            }

            var index = 0
            if (serviceMapIndex.get(serviceName).isSome()) {
                index = serviceMapIndex.get(serviceName).getOrThrow()
                serviceMapIndex.replace(serviceName, index + 1)
            } else {
                serviceMapIndex.add(serviceName, index + 1)
            }

            route.url = "http://" + serviceArr[index % serviceArr.size] + String(urlArr[serviceName.size..])
        } else {
            throw Exception("cannot parser url:${route.url}, cannot find serviceName:${serviceName}")
        }
    }
}
