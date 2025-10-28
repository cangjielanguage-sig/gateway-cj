package gateway_cj.framework

import std.collection.*
import stdx.encoding.json.*
import gateway_cj.framework.context.*

//Method 路由断言实现
public class AddMethodPredicate <: RoutePredicate {

    private var methodConfig: ArrayList<String> 

    init(configLine: JsonValue) {
        //解析配置数据
        super(configLine)

        //获取共享列表
        this.methodConfig = ArrayList<String> ()
        let parsedList = MethodPredicateParser().MethodDateMatch(configLine)
        for (item in parsedList) {
            this.methodConfig.add(item)
        }
    }
    
    //断言标识
    public mut prop patternKey: String {
        get() {
            return "method"
        }
        set(value) {

        }
    }

    public override func isMatch(context: Context): Bool {

        var domatch = false

        //调用断言工厂
        let predicateFunc = MethodRoutePredicate.MethodRoutePredicateFactory(this.methodConfig)
        let rqs = context.httpContext.request
        let matchresult = predicateFunc(rqs)
        if (matchresult) {
            domatch = true
        } 

        return domatch
    }

}