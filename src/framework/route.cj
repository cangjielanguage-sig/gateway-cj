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

public class Route {
    private var _id: String = ""
    private var _uri: String = ""
    private var _trustAll: Bool = false
    private var _crtFilepath: String = ""
    //private var _order: Int32 = 1
    private var _predicates: List<RoutePredicate> = ArrayList<RoutePredicate>()   //断言
    private var _filters: List<RouteFilter> = ArrayList<RouteFilter>()           //过滤器
    private var _metadata: HashMap<String, String> = HashMap<String, String>()   //元数据

    private var _innerMetadata: HashMap<String, Any> = HashMap<String, Any>()   //内部使用的元数据

    public mut prop id: String {
        get() {
            return _id
        }
        set(value) {
            _id = value
        }
    }
    public mut prop url: String {
        get() {
            return _uri
        }
        set(value) {
            _uri = value
        }
    }

    public mut prop trustAll: Bool {
        get() {
            return _trustAll
        }
        set(value) {
            _trustAll = value
        }
    }

    public mut prop crtFilepath: String {
        get() {
            return _crtFilepath
        }
        set(value) {
            _crtFilepath = value
        }
    }

    public mut prop predicates: List<RoutePredicate> {
        get() {
            return _predicates
        }
        set(value) {
            _predicates = value
        }
    }

    public mut prop filters: List<RouteFilter> {
        get() {
            return _filters
        }
        set(value) {
            _filters = value
        }
    }

    public mut prop metadata: HashMap<String, String> {
        get() {
            return _metadata
        }
        set(value) {
            _metadata = value
        }
    }

    public mut prop innerMetadata: HashMap<String, Any> {
        get() {
            return _innerMetadata
        }
        set(value) {
            _innerMetadata = value
        }
    }
}
