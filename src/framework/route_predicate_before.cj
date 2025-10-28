package gateway_cj.framework

import std.collection.*
import stdx.encoding.json.*
import gateway_cj.framework.context.*

//Before 路由断言实现
public class AddBeforePredicate <: RoutePredicate {

    private var beforeConfig: ArrayList<String> 

    init(configLine: JsonValue) {
        //解析配置数据
        super(configLine)

        // 获取共享列表
        this.beforeConfig = ArrayList<String> ()

        // 解析配置
        let parsedList = BeforeDateMatcher().extractBeforeTimes(configLine)
        for (item in parsedList) {
            this.beforeConfig.add(item)
        }
    }
    
    // 断言标识
    public mut prop patternKey: String {
        get() {
            return "before"
        }
        set(value) {

        }
    }

    public override func isMatch(context: Context): Bool {

        var domatch = false

        for (timedata in this.beforeConfig) {
            // 调用断言工厂
            let predicateFunc = BeforeRoutePredicate.BeforeRoutePredicateFactory(timedata)
            if (predicateFunc) {
                domatch = true
                // 由于Before断言匹配采用“或”逻辑，匹配一个即可返回
                break
            } 
        }

        return domatch
    }

}