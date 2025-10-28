package gateway_cj.framework.context

import stdx.net.http.*
import stdx.encoding.url.*
import std.io.InputStream
import std.io.*

public class Request{
    //private static let logger:Logger = Logger.getLogger()
    private var _url:URL
    private var _body:InputStream
    private var _headers:HttpHeaders
    private var _trailers:HttpHeaders
    private var _form:Form
    private var _method:String
    private var _version:Protocol
    private var _bodySize:Option<Int64>
    private var _readTimeout:Option<Duration>
    private var _writeTimeout:Option<Duration>

    public init(httpRequest:HttpRequest){
    
        this._url = httpRequest.url
        this._body = httpRequest.body
        this._headers = httpRequest.headers
        this._form = httpRequest.form
        this._method = httpRequest.method
        this._version = httpRequest.version
        this._bodySize = httpRequest.bodySize
        this._trailers = httpRequest.trailers
        this._readTimeout = httpRequest.readTimeout
        this._writeTimeout = httpRequest.writeTimeout

        var f = this._form.toEncodeString()
        //logger.info(f)
    }


    public mut prop url:URL{
        get(){
            return this._url
        }
        set(value){
            this._url = value
        }
    }

    public mut prop body:InputStream{
        get(){
            return this._body
        }
        set(value){
            this._body = value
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
    public mut prop form:Form{
        get(){
            return this._form
        }
        set(value){
            this._form = value
        }
    }

    public mut prop method:String{
        get(){
            return this._method
        }
        set(value){
            this._method = value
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

    public mut prop readTimeout:Option<Duration>{
        get(){
            return this._readTimeout
        }
        set(value){
            this._readTimeout = value
        }
    }

    public mut prop writeTimeout:Option<Duration>{
        get(){
            return this._writeTimeout
        }
        set(value){
            this._writeTimeout = value
        }
    }

    public func setBody(context:String):Request{
        let byteBuffer = ByteBuffer()
        let array = context.toArray()
        byteBuffer.write(context.toArray())
        _body = BufferedInputStream(byteBuffer)
        _bodySize = array.size
        return this
    }

    public func setBody(inputStream:InputStream):Request{
        _body = inputStream
        return this
    }
    
    public func setBody(buffer: Array<UInt8>):Request{
        let byteBuffer = ByteBuffer()
        byteBuffer.write(buffer)
        _body = BufferedInputStream(byteBuffer)
        _bodySize = buffer.size
        return this
    }
}