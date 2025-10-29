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
import stdx.encoding.url.*
import std.io.InputStream
import std.io.*
import std.collection.ArrayList

public class Response{

    private var _buffer: Array<Byte>
    private var _headers:HttpHeaders
    private var _trailers:HttpHeaders
    private var _version:Protocol
    private var _bodySize:Option<Int64>
    private var _request:Option<HttpRequest>
    private var _status:UInt16

    public init(httprequest:HttpRequest){
        this._buffer = []
        this._headers = HttpHeaders()
        this._trailers = HttpHeaders()
        this._version = Protocol.HTTP1_1
        this._bodySize = Option<Int64>.None
        this._status = 200
        this._request = httprequest
    }

    public init(httpResponse:HttpResponse){
    
        this._headers = httpResponse.headers
        this._version = httpResponse.version
        this._bodySize = httpResponse.bodySize
        this._trailers = httpResponse.trailers
        this._request= httpResponse.request
        this._status = httpResponse.status

        var buf:ArrayList<UInt8> = ArrayList<UInt8>()
        var array=Array<UInt8>(1024,repeat:0)
        var len = 0
        do{
            len = httpResponse.body.read(array)
            buf.add(all:array.slice(0, len))
        }while(len > 0)
        _buffer = buf.toArray()

    }

    public mut prop body:Array<Byte>{
        get(){
            return this._buffer
        }
        set(value){
            this._buffer = value
        }
    }

    public mut prop headers:HttpHeaders{
        get(){
            return this._headers
        }
        set(value){
            this._headers = value
        }
    }

    public mut prop trailers:HttpHeaders{
        get(){
            return this._trailers
        }
        set(value){
            this._trailers = value
        }
    }

    public mut prop version:Protocol{
        get(){
            return this._version
        }
        set(value){
            this._version = value
        }
    }

    public mut prop bodySize:Option<Int64>{
        get(){
            return this._bodySize
        }
        set(value){
            this._bodySize = value
        }
    }

    public mut prop status:UInt16{
        get(){
            return this._status
        }
        set(value){
            this._status = value
        }
    }

    public mut prop request:Option<HttpRequest>{
        get(){
            return this._request
        }
        set(value){
            this._request = value
        }
    }

    public func setBody(context:String):Response{
        let byteBuffer = ByteBuffer()

        _buffer = context.toArray()
        _bodySize = _buffer.size
        return this
    }

    public func setBody(inputStream:InputStream):Response{
        var buf:ArrayList<UInt8> = ArrayList<UInt8>()
        var array=Array<UInt8>(1024,repeat:0)
        while(inputStream.read(array) > 0){
            buf.add(all:array)
        }
        _buffer = buf.toArray()
        _bodySize = _buffer.size
        return this
    }
    
    public func setBody(buffer: Array<UInt8>):Response{
        this._buffer = buffer
        this._bodySize = buffer.size
        return this
    }

    public func getBodyArray():Array<Byte>{
        return _buffer
    }
}