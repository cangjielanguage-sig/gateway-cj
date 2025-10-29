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
