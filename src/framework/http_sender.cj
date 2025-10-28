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

            let client = clientBuilder.build()
            var httpRequest: HttpRequest = HttpRequestBuilder().method(request.method)
                .url(url)
                .body(request.body)
                .setHeaders(request.headers)
                .addTrailers(request.trailers)
                .build()
            
            // 2. 发送 request
            let httpResponse = client.send(httpRequest)
            // 3. 读取response
            //logger.info(resp)
            var response:Response = Response(httpResponse)
            context.response = response
            // context.httpContext.responseBuilder.addHeaders(resp.headers).status(resp.status).body(resp.body).setTrailers(resp.trailers).version(resp.version).build()
            // 4. 关闭连接
            client.close()
        } catch (ex: Exception) {
            throw ex
        }
    }
}
