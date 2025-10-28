package gateway_cj.framework.context

import stdx.net.http.*
import std.collection.*
import stdx.crypto.x509.*

public class Context{
    public var _httpContext:HttpContext

    public var _response:Response
    public var _request:Request

    public init(httpContext:HttpContext){
        let httpRequest:HttpRequest = httpContext.request
        var request:Request=Request(httpRequest)
        this._request = request
        this._response = Response(httpRequest)
        this._httpContext = httpContext
    }

    public mut prop httpContext:HttpContext{
        get(){
            this._httpContext
        }
        set(value){
            this._httpContext = value
        }
    }

    public mut prop response:Response{
        get(){
            this._response
        }
        set(value){
            this._response = value
        }
    }

    public mut prop request:Request{
        get(){
            this._request
        }
        set(value){
            this._request = value
        }
    }
}