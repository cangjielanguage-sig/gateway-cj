package gateway_cj.framework

import std.collection.*
import stdx.encoding.json.*
import gateway_cj.framework.context.*

//Header 路由断言实现
public class AddHeaderPredicate <: RoutePredicate {

    private var headerConfig: HashMap<String, String> 

    init(configLine: JsonValue) {
        //解析配置数据
        super(configLine)

        // 获取共享列表
        this.headerConfig = HashMap<String, String>()

        let parsedList = HeaderPredicateParser().HeaderDateMatch(configLine)
        for ((key, value) in parsedList) {
            this.headerConfig.add(key, value)
        }
    }
    
    //断言标识
    public mut prop patternKey: String {
        get() {
            return "header"
        }
        set(value) {

        }
    }

    public override func isMatch(context: Context): Bool {

        var domatch = false
        for ((headername, regex) in this.headerConfig) {
            //调用断言工厂
            let predicateFunc = HeaderRoutePredicate.HeaderRoutePredicateFactory(headername, regex)
            let rqs = context.httpContext.request
            let matchresult = predicateFunc(rqs)
            if (matchresult) {
                domatch = true
                //由于header断言匹配采用“或”逻辑，匹配一个即可返回
                break
            } 
        }
        return domatch
    }

}

