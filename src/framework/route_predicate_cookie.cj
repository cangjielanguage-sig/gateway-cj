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