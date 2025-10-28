package gateway_cj.framework

import std.collection.*
import stdx.encoding.json.*
import gateway_cj.framework.context.*

//Query 路由断言实现
public class AddQueryPredicate <: RoutePredicate {

    private var queryConfig: HashMap<String, ArrayList<String>>  

    init(configLine: JsonValue) {
        //解析配置数据
        super(configLine)

        //获取共享列表
        this.queryConfig = HashMap<String, ArrayList<String>>()
        let parsedList = QueryPredicateParser().QueryDataMatch(configLine)
        for ((key, value) in parsedList) {
            this.queryConfig.add(key, value)
        }
    }
    
    //断言标识
    public mut prop patternKey: String {
        get() {
            return "query"
        }
        set(value) {

        }
    }

    public override func isMatch(context: Context): Bool {

        var domatch = false

        for ((paramName, allowedValues) in this.queryConfig) {
            //调用断言工厂
            let predicateFunc = QueryRoutePredicateFactory.QueryRoutePredicate(paramName, allowedValues)
            let rqs = context.httpContext.request
            let rsp = context.httpContext.responseBuilder
            let exchange = ServerWebExchange(rqs, rsp)
            let matchresult = predicateFunc(exchange)
            if (matchresult) {
                domatch = true
                //由于query断言匹配采用“或”逻辑，匹配一个即可返回
                break
            } 
        }

        return domatch
    }

}
