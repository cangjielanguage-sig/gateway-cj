package gateway_cj.framework

import std.collection.*
import stdx.encoding.json.*
import gateway_cj.framework.context.*

//Path 路由断言实现
public class AddPathPredicate <: RoutePredicate {

    private var pathConfig: HashMap<String, Bool> 

    init(configLine: JsonValue) {
        //解析配置数据
        super(configLine)

        //获取共享列表
        this.pathConfig = HashMap<String, Bool>()
        let parsedList = PathPredicateParser().PathDateMatch(configLine)
        for ((key, value) in parsedList) {
            this.pathConfig.add(key, value)
        }
    }
    
    //断言标识
    public mut prop patternKey: String {
        get() {
            return "path"
        }
        set(value) {

        }
    }

    public override func isMatch(context: Context): Bool {

        var domatch = false

        for ((pattern, endMatch) in this.pathConfig) {
            //调用断言工厂
            let predicateFunc = PathRoutePredicateFactory.PathRoutePredicate(pattern, endMatch)
            let rqs = context.httpContext.request
            let rsp = context.httpContext.responseBuilder
            let exchange = ServerWebExchange(rqs, rsp)
            let matchresult = predicateFunc(exchange)
            if (matchresult) {
                domatch = true
                //由于path断言匹配采用“或”逻辑，匹配一个即可返回
                break
            } 
        }

        return domatch
    }

}

