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
import stdx.encoding.url.*
import stdx.net.tls.*
import std.io.*
import std.fs.*
import stdx.crypto.x509.X509Certificate
import gateway_cj.framework.context.*
import gateway_cj.framework.log.*

public class HttpSender {
    private static let logger:Logger = Logger.getLogger()
    public func send(context: Context, route: Route): Unit {
        var request: Request = context.request
        var isHeadRequest: Bool = (request.method == "HEAD")
        var backendMethod: String = String()
        if (isHeadRequest) {
            backendMethod = "GET"
        } else {
            backendMethod = request.method
        }
        try {
            var routeURL = URL.parse(route.url)
            var url:URL = request.url.replace(scheme: routeURL.scheme, hostName: routeURL.hostName, port: routeURL.port)
            
            var clientBuilder = ClientBuilder()

            var responseTimeout = GlobalParams.responseTimeout
            var connectTimeout = GlobalParams.connectTimeout
            if (responseTimeout != 0) {
                clientBuilder.readTimeout(Duration.millisecond * responseTimeout)
            }
            if (connectTimeout != 0) {
                clientBuilder.writeTimeout(Duration.millisecond * connectTimeout)
            }

            // 加载tls
            if (route.url.startsWith("https")) {
                var tlsConfig = TlsClientConfig()
                var hasTls = false
                if (route.trustAll) {
                    hasTls = true
                    tlsConfig.verifyMode = CertificateVerifyMode.TrustAll
                } else if (route.crtFilepath.size > 0) {
                    hasTls = true
                    let crtData = String.fromUtf8(readToEnd(File(route.crtFilepath, Read)))
                    tlsConfig.verifyMode = CustomCA(X509Certificate.decodeFromPem(crtData))
                }

                if (hasTls) {
                    tlsConfig.alpnProtocolsList = ["http/1.1", "h2"]
                    clientBuilder.tlsConfig(tlsConfig)
                }
            }
            var headers = context.request.headers
            headers.set("Host",routeURL.hostName)

            let client = clientBuilder.build()
            var httpRequest: HttpRequest = HttpRequestBuilder().method(backendMethod)
                .url(url)
                .body(request.body)
                .setHeaders(request.headers)
                .addTrailers(request.trailers)
                .build()
            
            // 2. 发送 request
            let httpResponse = client.send(httpRequest)
            // 3. 读取response
            // logger.info(resp)
            var response:Response = Response(httpResponse)
            // 如果是 HEAD 请求，清理响应体和相关头部
            if (isHeadRequest) {
                // 设置空响应体
                response.body = Array<Byte>()
            }
            context.response = response
            // context.httpContext.responseBuilder.addHeaders(resp.headers).status(resp.status).body(resp.body).setTrailers(resp.trailers).version(resp.version).build()
            // 4. 关闭连接
            client.close()
        } catch (ex: Exception) {
            throw ex
        }
    }
}
