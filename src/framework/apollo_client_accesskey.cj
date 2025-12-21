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

import std.io.*
import std.fs.*
import stdx.net.http.*
import std.time.*
import stdx.serialization.serialization.*
import stdx.encoding.json.*
import gateway_cj.framework.tools.StreamTools

class ApolloClientWithAccessKey {
    private var appId: String
    private var cluster: String
    private var namespace: String
    private var configServiceAddress: String
    private var accessKeySecret: String

    public init(
        appId: String,
        cluster: String,
        namespace: String,
        configServiceAddress: String,
        accessKeySecret: String
    ) {
        this.appId = appId
        this.cluster = cluster
        this.namespace = namespace
        this.configServiceAddress = configServiceAddress
        this.accessKeySecret = accessKeySecret
    }

    public func getConfig(): String {
        // let startCPUProfiling()
        // let ip = "" //灰度处理
        // let query = "ip=" + ip
        // let fullPathWithQuery = path + "?" + query
        let path = "/configs/" + this.appId + "/" + this.cluster + "/" + this.namespace
        let fullPathWithQuery = path
        let url = this.configServiceAddress + fullPathWithQuery
        // 获取当前毫秒时间戳
        let timestamp = DateTime.now().toUnixTimeStamp().toMilliseconds().toString()

        // 签名原文：timestamp + "\n" + path?query
        let stringToSign = timestamp + "\n" + fullPathWithQuery

        // 生成签名（Base64 编码的 HMAC-SHA1）
        let hmac = HmacSha1(this.accessKeySecret.toArray())
        let signatureB64 = hmac.signToBase64(stringToSign.toArray())

        // 构造 Authorization 头
        let authHeader = "Apollo " + this.appId + ":" + signatureB64

        let client = ClientBuilder().build()
        var content = ""

        try {
            let request = HttpRequestBuilder()
                .method("GET")
                .url(url)
                .header("Authorization", authHeader)
                .header("Timestamp", timestamp)
                .build()

            let response = client.send(request)

            if (response.status == 200) {
                var responseBody = StreamTools.readInputStream(response.body)
                content = extract(responseBody)
            } else {
                throw Exception("HTTP error: " + response.status.toString())
            }
        } catch (e: Exception) {
            throw Exception("Apollo config fetch failed: " + e.message)
        } finally {
            client.close()
        }

        return content
    }

    //从返回报文中提取configurations.content字段
    private func extract(body:String):String{
        var jsonValue = JsonValue.fromStr(body)
        var jsonValueContent=jsonValue.asObject().get("configurations").getOrThrow().asObject().get("content").getOrThrow().asString().getValue()
        //var yaml = jsonValue.asObject().get("configurations").getOrThrow().asObject().get("content").getOrThrow().toString()
        return jsonValueContent
    }
}

/**
示例调用
var client = ApolloClientWithAccessKey("app1","default","config1.yaml","http://v.systemtest.cn:8070","138b63f805b8408681f4d4fce7ae116a")
var config =client.getConfig()
println(config)
*/
