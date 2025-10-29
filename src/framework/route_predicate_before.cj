/**
 * Copyright 2025 Beijing Baolande Software Corporation
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *    http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Runtime Library Exception to the Apache 2.0 License:
 *
 * As an exception, if you use this Software to compile your source code and
 * portions of this Software are embedded into the binary product as a result,
 * you may redistribute such product without providing attribution as would
 * otherwise be required by Sections 4(a), 4(b) and 4(d) of the License.
 */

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