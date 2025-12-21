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

package gateway_cj.framework.apollo

import std.io.*
import std.fs.*
import stdx.net.http.*
import stdx.serialization.serialization.*
import stdx.encoding.json.*
import gateway_cj.framework.tools.StreamTools

public class ApolloClientwithToken{

    private var token:String=""
    private var portalAddress:String=""
    private var env:String=""
    private var appId:String=""
    private var cluster:String=""
    private var namespace:String=""

    public init(token:String,portalAddress:String,env:String,appId:String,cluster:String,namespace:String){
        this.token = token
        this.portalAddress = portalAddress
        this.env = env
        this.appId = appId
        this.cluster = cluster
        this.namespace = namespace
    }
    
    public func getConfig():String{
        var content:String=""
        //参考官方文档 https://www.apolloconfig.com/#/zh/portal/apollo-open-api-platform?id=_326-%e8%8e%b7%e5%8f%96%e6%9f%90%e4%b8%aanamespace%e4%bf%a1%e6%81%af%e6%8e%a5%e5%8f%a3
        var url= "${portalAddress}/openapi/v1/envs/${env}/apps/${appId}/clusters/${cluster}/namespaces/${namespace}/releases/latest"

        let client = ClientBuilder().build()
        try{
        var requestBuilder = HttpRequestBuilder()
        let req = requestBuilder
            .method("GET")
            .url(url)
            .header("Authorization", token)
            .build()
        let rsp = client.send(req)
        if(200 == rsp.status){
            var responseBody = StreamTools.readInputStream(rsp.body)
            content = extract(responseBody)
        }
        }catch (e:Exception) {
            
        }finally {
            client.close()
        }
        
        return content
    }

    //从返回报文中提取configurations.content字段
    private func extract(body:String):String{
        var jsonValue = JsonValue.fromStr(body)
        var yaml = jsonValue.asObject().get("configurations").getOrThrow().asObject().get("content").getOrThrow().asString().getValue()
        return yaml
    }

}

/**
示例调用
var client = ApolloClientwithToken("af47c008e824405b0cd8a34d5263f83bd5860348e8a8e00a7d3b6fd4ca151024","http://v.systemtest.cn:8070","LOCAL","app1","default","config1.yaml")
var config =client.getConfig()
println(config)
*/