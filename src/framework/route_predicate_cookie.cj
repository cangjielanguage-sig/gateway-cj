package gateway_cj.framework

import std.collection.*
import stdx.encoding.json.*
import gateway_cj.framework.context.*

//Cookie 路由断言实现
public class AddCookiePredicate <: RoutePredicate {

    private var cookieConfig: HashMap<String, String> 

    init(configLine: JsonValue) {
        //解析配置数据
        super(configLine)

        // 获取共享列表
        this.cookieConfig = HashMap<String, String>()
        let parsedList = CookiePredicateParser().CookieDateMatch(configLine)
        for ((key, value) in parsedList) {
            this.cookieConfig.add(key, value)
        } 
    }
    
    //断言标识
    public mut prop patternKey: String {
        get() {
            return "cookie"
        }
        set(value) {

        }
    }

    public override func isMatch(context: Context): Bool {

        var domatch = false
        for ((cookieName, regex) in this.cookieConfig) {
            //调用断言工厂
            let predicateFunc = CookieRoutePredicate.CookieRoutePredicateFactory(cookieName, regex)
            let rqs = context.httpContext.request
            let matchresult = predicateFunc(rqs)
            if (matchresult) {
                domatch = true
                //由于cookie断言匹配采用“或”逻辑，匹配一个即可返回
                break
            } 
        }
        return domatch
    }

}