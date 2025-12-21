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
import stdx.net.http.*
import std.collection.HashMap
import std.io.*
import std.fs.*
import stdx.encoding.json.*
import std.collection.*
import std.unicode.UnicodeStringExtension
import gateway_cj.framework.log.Logger as Log
import gateway_cj.framework.apollo.*
import stdx.crypto.digest.*
import std.convert.*
import std.crypto.digest.*
import stdx.encoding.hex.*
import stdx.net.tls.*
import stdx.crypto.x509.{X509Certificate, PrivateKey}
import stdx.log.*
import stdx.logger.*
import std.env.*

public class NaiveDistributor <: HttpRequestDistributor {
    private let dispatcher = DispatcherHandler()

    public init() {
    }
    public func register(path: String, handler: HttpRequestHandler): Unit {
    }

    public func distribute(path: String): HttpRequestHandler {
        return dispatcher
    }
}

public class ServerManager {
    private static let logger:Log = Log.getLogger()
    private static var configDigest=""

    private static func loadGlobals(globalsObj : JsonObject) : List<GlobalFilter> {
        // 加载全局配置
        if (globalsObj.get("connect-timeout").isSome()) {
            GlobalParams.connectTimeout = globalsObj.get("connect-timeout").getOrThrow().asInt().getValue()
        }
        
        if (globalsObj.get("response-timeout").isSome()) {
            GlobalParams.responseTimeout = globalsObj.get("response-timeout").getOrThrow().asInt().getValue()
        }

        var filterList:List<GlobalFilter> = ArrayList<GlobalFilter>()
        var filtersArr = globalsObj.get("filters")
        if (!filtersArr.isSome()) {
            return filterList
        }

        // 加载全局过滤器
        var filters = filtersArr.getOrThrow().asArray().getItems()
        for (filter in filters) {
            var filterStr = filter.asString().getValue()
            var parts = filterStr.split("=", 2, removeEmpty: true)
            if (parts.size != 2) {
                logger.info("loadGlobals failed, filter string: ${filterStr}")
                continue
            }

            var filterKey = parts[0].trimAscii().toLower()
            var filterObj : GlobalFilter = match (filterKey) {
                case "allowmethod" => MethodsGlobalFilter(filterStr)
                case _ => throw Exception("cannot paser global filter string:${filterStr}")
            }
            filterList.add(filterObj)
        }

        GlobalParams.globalFilterList = filterList
        return filterList
    }

    private static func allocatePredicate(predicate : JsonValue) : RoutePredicate{
        var key = ""
        if (ConfigManager.getKind(predicate.kind()) == 1) {
            var name = predicate.asObject().get("name")
            if (name.isSome()) {
                key = name.getOrThrow().asString().getValue()
            } else {
                throw Exception("未找到 gateway.routes.predicates.name 配置项，请检查配置\ncannot paser predicate string:${predicate.toString()}")
            }
        } else if (ConfigManager.getKind(predicate.kind()) == 3) {
            var predicateStr = predicate.asString().getValue()
            var parts = predicateStr.split("=", 2, removeEmpty: true)
            if (parts.size != 2){
                throw Exception("allocatePredicate failed, predicate string: ${predicateStr}")
            }

            key = parts[0].trimAscii()
        } else {
            throw Exception("cannot paser predicate string:${predicate.toString()}")
        }

        key = key.toLower()
        return match (key) {
            case "path" => AddPathPredicate(predicate)
            case "host" => AddHostPredicate(predicate)
            case "method" => AddMethodPredicate(predicate)
            case "after" => AddAfterPredicate(predicate)
            case "before" => AddBeforePredicate(predicate)
            case "between" => AddBetweenPredicate(predicate)
            case "xforwardedremoteaddr" => AddXForwardedRemoteAddrPredicate(predicate)
            case "remoteaddr" => AddRemoteAddrPredicate(predicate)
            case "cookie" => AddCookiePredicate(predicate)
            case "header" => AddHeaderPredicate(predicate)
            case "query" => AddQueryPredicate(predicate)
            case "weight" => AddWeightPredicate(predicate)
            case _ => throw Exception("cannot paser predicate string:${predicate.toString()}")
        }
    }

    private static func allocateFilter(filter : JsonValue) : RouteFilter{
        var filterStr = filter.asString().getValue()
        var parts = filterStr.split("=", 2, removeEmpty: true)
        if (parts.size != 2){
            throw Exception("cannot paser filter string:${filterStr}")
        }

        var filterKey = parts[0].trimAscii().toLower()
        return match (filterKey) {
            case "addrequestheader" => AddRequestHeaderFilter(filterStr)
            case "addrequestheadersifnotpresent" => AddRequestHeaderIfNotPresentFilter(filterStr)
            case "addrequestparameter" => AddRequestParameterFilter(filterStr)
            case "addresponseheader" => AddResponseHeaderFilter(filterStr)
            case "allowmethod" => AllowMethodFilter(filterStr)
            case "maprequestheader" => MapRequestHeaderFilter(filterStr)
            case "prefixpath" => PrefixPathFilter(filterStr)
            case "removerequestheader" => RemoveRequestHeaderFilter(filterStr)
            case "removerequestparameter" => RemoveRequestParameterFilter(filterStr)
            case "setrequestheader" => SetRequestHeaderFilter(filterStr)
            case "setresponseheader" => SetResponseHeaderFilter(filterStr)
            case "setstatus" => SetStatusFilter(filterStr)
            case "stripprefix" => StripPrefixFilter(filterStr)
            case "requestratelimiter" => RequestRateLimiterFilter(filterStr)
            case _ => throw Exception("cannot paser filter string:${filterStr}")
        }
    }

    private static func runTask(intervalMs : Int64) : Unit {
        spawn {=>
            while (true) {
                //休眠
                if (intervalMs > 0) {
                    sleep(intervalMs * Duration.millisecond)
                }
                //logger.debug("updating configuration.")
                try {
                    let localConfigPath = GlobalParams.localConfigPath
                    loadAllConfig(localConfigPath)
                } catch (e: Exception) {
                    logger.info("更新配置失败: ${e.message}")
                }

            }
        }
    }

    private static func loadRoutes(routesArr : JsonArray) : ArrayList<Route> {
        var routesList = ArrayList<Route>()

        // 加载所有路由
        for (route in routesArr.getItems()) {
            if (ConfigManager.getKind(route.kind()) != 1) {
                logger.info("loadRoutes failed, string:${route.toString()}")
                continue
            }

            var r = Route()
            if (!route.asObject().get("id").isSome()) {
                throw Exception("未找到 gateway.routes.id 配置项，请检查配置")
            }
            if (!route.asObject().get("uri").isSome()) {
                throw Exception("未找到 gateway.routes.uri 配置项，请检查配置")
            }
            r.id = route.asObject().get("id").getOrThrow().asString().getValue()
            r.url = route.asObject().get("uri").getOrThrow().asString().getValue()
            if (route.asObject().get("tls").isSome()) {
                var tls = route.asObject().get("tls").getOrThrow().asObject()
                if (tls.get("trust-all").isSome()) {
                    r.trustAll = tls.get("trust-all").getOrThrow().asBool().getValue()
                }
                if (tls.get("crt-filepath").isSome()) {
                    r.crtFilepath = tls.get("crt-filepath").getOrThrow().asString().getValue()
                }
            }

            // 加载断言
            if (route.asObject().get("predicates").isSome()) {
                var predicates = route.asObject().get("predicates").getOrThrow().asArray().getItems()
                for (item in predicates) {
                    r.predicates.add(allocatePredicate(item))
                }
            }
            
            // 加载过滤器
            if (route.asObject().get("filters").isSome()) {
                var filters = route.asObject().get("filters").getOrThrow().asArray().getItems()
                for (item in filters) {
                    r.filters.add(allocateFilter(item))
                }
            }

            routesList.add(r)
        }

        GlobalParams.routeList = routesList
        return routesList
    }

    private static func loadApollo(apolloObj : JsonObject) : JsonValue {
        if (!apolloObj.get("token").isSome() && !apolloObj.get("access-key-secret").isSome()) {
            throw Exception("未找到 gateway.apollo.token 或 gateway.apollo.access-key-secret 配置项，请检查配置")
        }
        if (!apolloObj.get("server-addr").isSome()) {
            throw Exception("未找到 gateway.apollo.server-addr 配置项，请检查配置")
        }
        if (!apolloObj.get("env").isSome()) {
            throw Exception("未找到 gateway.apollo.env 配置项，请检查配置")
        }
        if (!apolloObj.get("appid").isSome()) {
            throw Exception("未找到 gateway.apollo.appid 配置项，请检查配置")
        }
        if (!apolloObj.get("cluster").isSome()) {
            throw Exception("未找到 gateway.apollo.cluster 配置项，请检查配置")
        }
        if (!apolloObj.get("namespace").isSome()) {
            throw Exception("未找到 gateway.apollo.namespace 配置项，请检查配置")
        }
        var token = ""
        var accesskey = ""
        if (apolloObj.get("token").isSome()) {
            token = apolloObj.get("token").getOrThrow().asString().getValue()
        }
        //新增accesskey访问功能
        if (apolloObj.get("access-key-secret").isSome()) {
            accesskey = apolloObj.get("access-key-secret").getOrThrow().asString().getValue()
        }
        let serverAddr = apolloObj.get("server-addr").getOrThrow().asString().getValue()
        let env = apolloObj.get("env").getOrThrow().asString().getValue()
        let appid = apolloObj.get("appid").getOrThrow().asString().getValue()
        let cluster = apolloObj.get("cluster").getOrThrow().asString().getValue()
        let namespace = apolloObj.get("namespace").getOrThrow().asString().getValue()
        //token访问优先，但由于两种访问方式的serverAddr配置上存在差异，请不要同时配置
        if (!token.isEmpty())
        {
            let client = ApolloClientwithToken(token, serverAddr, env, appid, cluster, namespace)
            var config = client.getConfig()
            let apolloConfig = ConfigManager.readYamlFromBuffer(config.toArray())
            return apolloConfig
        } else {
            let client = ApolloClientWithAccessKey(appid, cluster, namespace, serverAddr, accesskey)
            var config = client.getConfig()
            let apolloConfig = ConfigManager.readYamlFromBuffer(config.toArray())
            return apolloConfig
        }
    }

    private static func loadNacos(nacosObj : JsonObject) : JsonValue {
        // 加载nacos发现服务配置
        if (nacosObj.get("discovery").isSome()) {
            let nacosDiscovery = nacosObj.get("discovery").getOrThrow().asObject()
            if (!nacosDiscovery.get("server-addr").isSome()) {
                throw Exception("未找到 gateway.nacos.discovery.server-addr 配置项，请检查配置")
            }
            if (!nacosDiscovery.get("application-name").isSome()) {
                throw Exception("未找到 gateway.nacos.discovery.application-name 配置项，请检查配置")
            }
            if (!nacosDiscovery.get("group").isSome()) {
                throw Exception("未找到 gateway.nacos.discovery.group 配置项，请检查配置")
            }
            if (!nacosDiscovery.get("username").isSome()) {
                throw Exception("未找到 gateway.nacos.discovery.username 配置项，请检查配置")
            }
            if (!nacosDiscovery.get("password").isSome()) {
                throw Exception("未找到 gateway.nacos.discovery.password 配置项，请检查配置")
            }
            if (!nacosDiscovery.get("namespace").isSome()) {
                throw Exception("未找到 gateway.nacos.discovery.namespace 配置项，请检查配置")
            }
            if (!nacosDiscovery.get("instance-url-path").isSome()) {
                throw Exception("未找到 gateway.nacos.discovery.instance-url-path 配置项，请检查配置")
            }
            if (!nacosDiscovery.get("service-url-path").isSome()) {
                throw Exception("未找到 gateway.nacos.discovery.service-url-path 配置项，请检查配置")
            }

            let disUrl = nacosDiscovery.get("server-addr").getOrThrow().asString().getValue()
            let disUsername = nacosDiscovery.get("username").getOrThrow().asString().getValue()
            let disPassword = nacosDiscovery.get("password").getOrThrow().asString().getValue()
            let disInstanceUrlPath = nacosDiscovery.get("instance-url-path").getOrThrow().asString().getValue()
            let disServiceUrlPath = nacosDiscovery.get("service-url-path").getOrThrow().asString().getValue()
            let disServiceName = nacosDiscovery.get("application-name").getOrThrow().asString().getValue()
            let disServiceGroup = nacosDiscovery.get("group").getOrThrow().asString().getValue()
            let disNamespace = nacosDiscovery.get("namespace").getOrThrow().asString().getValue()

            let health = "true"  //健康实例排查
            //fetchers的参数从本地配置里解析或直接输入
            let servicefetchers = NacosDataFetcher(disUrl, disUsername, disPassword, disInstanceUrlPath, disServiceUrlPath, disNamespace, disNamespace, health)

            let servicelist = servicefetchers.getService()
            GlobalParams.serviceMap = servicelist
        }

        // 加载nacos上的配置
        if (nacosObj.get("config").isSome()) {
            let nacosConfigObj = nacosObj.get("config").getOrThrow().asObject()

            if (!nacosConfigObj.get("server-addr").isSome()) {
                throw Exception("未找到 gateway.nacos.config.server-addr 配置项，请检查配置")
            }
            if (!nacosConfigObj.get("username").isSome()) {
                throw Exception("未找到 gateway.nacos.config.username 配置项，请检查配置")
            }
            if (!nacosConfigObj.get("password").isSome()) {
                throw Exception("未找到 gateway.nacos.config.password 配置项，请检查配置")
            }
            if (!nacosConfigObj.get("service-name").isSome()) {
                throw Exception("未找到 gateway.nacos.config.service-name 配置项，请检查配置")
            }
            if (!nacosConfigObj.get("group").isSome()) {
                throw Exception("未找到 gateway.nacos.config.group 配置项，请检查配置")
            }
            if (!nacosConfigObj.get("url-path").isSome()) {
                throw Exception("未找到 gateway.nacos.config.url-path 配置项，请检查配置")
            }
            if (!nacosConfigObj.get("namespace").isSome()) {
                throw Exception("未找到 gateway.nacos.config.namespace 配置项，请检查配置")
            }

            let configUrl = nacosConfigObj.get("server-addr").getOrThrow().asString().getValue()
            let configUsername = nacosConfigObj.get("username").getOrThrow().asString().getValue()
            let configPassword = nacosConfigObj.get("password").getOrThrow().asString().getValue()
            let configUrlPath = nacosConfigObj.get("url-path").getOrThrow().asString().getValue()
            let configServiceName = nacosConfigObj.get("service-name").getOrThrow().asString().getValue()
            let configServiceGroup = nacosConfigObj.get("group").getOrThrow().asString().getValue()
            let configNamespace = nacosConfigObj.get("namespace").getOrThrow().asString().getValue()

            let configfetchers = NacosConfigManager(configUrl, configUsername, configPassword, configUrlPath)
        
            let configdata = configfetchers.getConfig(configServiceName, configServiceGroup)

            let nacosConfig = ConfigManager.readYamlFromBuffer(configdata.toArray())
            return nacosConfig
        }

        return JsonNull()
    }

    private static func loadAllConfig(localConfigPath : String) : JsonValue {
        // 读取本地配置
        let localConfig = ConfigManager.readYamlFromFile(localConfigPath)

        if (!localConfig.asObject().get("gateway").isSome()) {
            throw Exception("未找到 gateway 配置项，请检查配置")
        }
        var gatewayObj = localConfig.asObject().get("gateway").getOrThrow().asObject()
        var config : JsonValue = localConfig

        var serverObj : JsonValue = JsonNull()
        // 读服务配置信息
        if (gatewayObj.get("server").isSome()) {
            serverObj = gatewayObj.get("server").getOrThrow().asObject()
        }

        // 初始化nacos服务、配置
        if (gatewayObj.get("nacos").isSome()) {
            let nacosConfig = loadNacos(gatewayObj.get("nacos").getOrThrow().asObject())

            // 合并后的完整配置
            config = ConfigManager.mergeGatewayConfig(localConfig, nacosConfig)
        }
        
        if (gatewayObj.get("apollo").isSome()) {
            let apolloConfig = loadApollo(gatewayObj.get("apollo").getOrThrow().asObject())

            // 合并后的完整配置
            config = ConfigManager.mergeGatewayConfig(config, apolloConfig)
        }

        gatewayObj = config.asObject().get("gateway").getOrThrow().asObject()
        var globalOpObj = gatewayObj.asObject().get("globals")
        var routesOpObj = gatewayObj.asObject().get("routes")

        if (globalOpObj.isSome()) {
            loadGlobals(globalOpObj.getOrThrow().asObject())
        }

        if (routesOpObj.isSome()) {
            loadRoutes(routesOpObj.getOrThrow().asArray())
        }

        if (ConfigManager.getKind(serverObj.kind()) == 1) {
            var serverConfigObj = serverObj.asObject()
            if (serverConfigObj.get("output-console").isSome()) {
                var outputConsole = serverConfigObj.get("output-console").getOrThrow().asBool().getValue()

                if (outputConsole) {
                    let tl = SimpleLogger(getStdOut())
                    tl.level = LogLevel.DEBUG
                    setGlobalLogger(tl)
                }
            }
        }

        printDifferences(config)
        return serverObj
    }
    private static func printDifferences(config:JsonValue){
        var jsonString = config.toJsonString()

        var md5Instance = MD5()
        md5Instance.write(jsonString.toArray())
        var md: Array<Byte> = md5Instance.finish()
        var md5Result: String = toHexString(md)

        if(configDigest != md5Result){
            logger.info(jsonString)
            configDigest = md5Result
        }
    }

    public static func startServer(localConfigPath : String) : Unit {
        var serverValue = loadAllConfig(localConfigPath)
        var serverObj = JsonObject()

        var host = "0.0.0.0"
        var port = 8080
        var outputConsole = true
        var intervalMs = GlobalParams.intervalMs

        if (ConfigManager.getKind(serverValue.kind()) == 1) {
            serverObj = serverValue.asObject()
            if (serverObj.get("interval-ms").isSome()) {
                intervalMs = serverObj.get("interval-ms").getOrThrow().asInt().getValue()
                GlobalParams.intervalMs = intervalMs
            }

            if (serverObj.get("host").isSome()) {
                host = serverObj.get("host").getOrThrow().asString().getValue()
            }
            if (serverObj.get("port").isSome()) {
                port = serverObj.get("port").getOrThrow().asInt().getValue()
            }
        }
        
        // 配置分流选择器
        //let configObj = serverValue.asObject()
        //  WeightRoutingManager.shared.loadWeightConfiguration(configObj)

        var builder = ServerBuilder().addr(host).port(UInt16(port)).distributor(NaiveDistributor())
        var httpStr = "http"
        // 配置tls
        if (serverObj.get("tls").isSome()) {
            let tlsObj = serverObj.get("tls").getOrThrow().asObject()
            if (!tlsObj.get("key-filepath").isSome()) {
                throw Exception("未找到 gateway.server.tls.key-filepath 配置项，请检查配置")
            }
            if (!tlsObj.get("crt-filepath").isSome()) {
                throw Exception("未找到 gateway.server.tls.crt-filepath 配置项，请检查配置")
            }

            let keyFilepath = tlsObj.get("key-filepath").getOrThrow().asString().getValue()
            let crtFilepath = tlsObj.get("crt-filepath").getOrThrow().asString().getValue()
            let keyData = String.fromUtf8(readToEnd(File(keyFilepath, Read)))
            let crtData = String.fromUtf8(readToEnd(File(crtFilepath, Read)))
            var tlsConfig = TlsServerConfig(X509Certificate.decodeFromPem(crtData), PrivateKey.decodeFromPem(keyData))
            tlsConfig.supportedAlpnProtocols = ["http/1.1", "h2"]

            builder = builder.tlsConfig(tlsConfig)
            httpStr = "https"
        }

        // 启动定时任务
        runTask(intervalMs)
        
        let server = builder.build()
        // 2. 启动服务
        logger.info("Server running on ${httpStr}://${host}:${port}")
        server.serve()
    }
}
