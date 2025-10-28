package gateway_cj.framework.apollo

import std.io.*
import std.fs.*
import stdx.net.http.*
import stdx.serialization.serialization.*
import stdx.encoding.json.*
import gateway_cj.framework.tools.StreamTools

public class ApolloClient{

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
        var yaml = jsonValue.asObject().get("configurations").getOrThrow().asObject().get("content").getOrThrow().toString()
        return yaml
    }

}

/**
示例调用
var client = ApolloClient("af47c008e824405b0cd8a34d5263f83bd5860348e8a8e00a7d3b6fd4ca151024","http://v.systemtest.cn:8070","LOCAL","app1","default","config1.yaml")
var config =client.getConfig()
println(config)
*/