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