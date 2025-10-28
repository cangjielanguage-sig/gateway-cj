package gateway_cj.framework

import std.collection.*
import stdx.encoding.json.*
import gateway_cj.framework.context.*

//Between 路由断言实现
public class AddBetweenPredicate <: RoutePredicate {

    private var betweenConfig: HashMap<String, String> //指向共享列表

    init(configLine: JsonValue) {
        //解析配置数据
        super(configLine)

        // 获取共享列表
        this.betweenConfig = HashMap<String, String>()

        let parsedList = BetweenDateMatcher().extractBetweenTimes(configLine)
        for ((key, value) in parsedList) {
            this.betweenConfig.add(key, value)
        }
    }
    
    //断言标识
    public mut prop patternKey: String {
        get() {
            return "between"
        }
        set(value) {

        }
    }

    public override func isMatch(context: Context): Bool {

        var domatch = false
        for ((datetime1, datetime2) in this.betweenConfig) {
            //调用断言工厂
            let predicateFunc = BetweenRoutePredicate.apply(datetime1, datetime2)
            if (predicateFunc) {
                domatch = true
                //由于between断言匹配采用“或”逻辑，匹配一个即可返回
                break
            } 
        }
        return domatch
    }

}

