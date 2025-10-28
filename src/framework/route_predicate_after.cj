package gateway_cj.framework

import std.collection.*
import stdx.encoding.json.*
import gateway_cj.framework.context.*

//After 路由断言实现
public class AddAfterPredicate <: RoutePredicate {

    private var afterConfig: ArrayList<String>

    init(configLine: JsonValue) {
        //解析配置数据
        super(configLine)

        // 获取共享列表
        this.afterConfig = ArrayList<String>()

        // 解析配置
        let parsedList = AfterDateMatcher().extractAfterTimes(configLine)
        for (item in parsedList) {
            this.afterConfig.add(item)
        }
    }
    
    // 断言标识
    public mut prop patternKey: String {
        get() {
            return "after"
        }
        set(value) {

        }
    }

    public override func isMatch(context: Context): Bool {

        var domatch = false

        for (timedata in this.afterConfig) {
            // 调用断言工厂
            let predicateFunc = AfterRoutePredicate.AfterRoutePredicateFactory(timedata)
            if (predicateFunc) {
                domatch = true
                // 由于after断言匹配采用“或”逻辑，匹配一个即可返回
                break
            } 
        }

        return domatch
    }

}