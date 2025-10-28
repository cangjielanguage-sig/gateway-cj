package gateway_cj.framework

import std.collection.*
import stdx.encoding.json.*
import gateway_cj.framework.context.*

//X-Forwarded-For 路由断言实现
public class AddXForwardedRemoteAddrPredicate <: RoutePredicate {

    private var addrConfig: ArrayList<String> 

    init(configLine: JsonValue) {
        //解析配置数据
        super(configLine)

        // 获取共享列表
        this.addrConfig = ArrayList<String> ()
        let parsedList = XForwardedRemoteAddrPredicateParser().XForwardedRemoteAddrDateMatch(configLine)
        for (item in parsedList) {
            this.addrConfig.add(item)
        }
    }
    
    //断言标识
    public mut prop patternKey: String {
        get() {
            return "xforwardedremoteaddr"
        }
        set(value) {

        }
    }

    public override func isMatch(context: Context): Bool {

        var domatch = false

        //调用断言工厂
        let xfaFunc = XForwardedRemoteAddrRoutePredicateFactory()
        let predicateFunc = xfaFunc.XForwardedRemoteAddrPredicate(this.addrConfig)
        let rqs = context.httpContext.request
        let rsp = context.httpContext.responseBuilder
        let exchange = ServerWebExchange(rqs, rsp)
        let matchresult = predicateFunc(exchange)
        if (matchresult) {
            domatch = true
        } 

        return domatch
    }
}