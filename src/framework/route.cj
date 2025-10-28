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
