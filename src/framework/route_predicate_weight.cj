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

//weight 路由断言实现
public class AddWeightPredicate <: RoutePredicate {

    private var weightConfig: Bool

    init(configLine: JsonValue) {
        //解析配置数据
        super(configLine)

        this.weightConfig = true
    }
    
    //断言标识
    public mut prop patternKey: String {
        get() {
            return "weight"
        }
        set(value) {

        }
    }
    
    //恒返回true，仅作为标识使用
    public override func isMatch(context: Context): Bool {
        var domatch = true
        return domatch
    }

}