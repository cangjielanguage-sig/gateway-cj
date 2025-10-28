package gateway_cj.framework

import std.collection.*
import stdx.encoding.json.*
import gateway_cj.framework.context.*

//Host 路由断言实现
public class AddHostPredicate <: RoutePredicate {

    private var hostConfig: ArrayList<String> //指向共享列表

    init(configLine: JsonValue) {
        //解析配置数据
        super(configLine)

        // 获取共享列表
        this.hostConfig = ArrayList<String>()
        let parsedList = HostPredicateParser().HostDateMatch(configLine)
        for (item in parsedList) {
            this.hostConfig.add(item)
        }
    }
    
    //断言标识
    public mut prop patternKey: String {
        get() {
            return "host"
        }
        set(value) {

        }
    }

    public override func isMatch(context: Context): Bool {

        var domatch = false

        //调用断言工厂
        let predicateFunc = HostRoutePredicate.HostRoutePredicateFactory(this.hostConfig)
        let rqs = context.httpContext.request
        let matchresult = predicateFunc(rqs)
        if (matchresult) {
            domatch = true
        } 

        return domatch
    }

}