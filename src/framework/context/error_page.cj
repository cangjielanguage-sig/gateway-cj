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

public class ErrorPage{
    private var code:String="200"
    private var message:String=""
    private var headers:HttpHeaders

    public init(code:String,message:String){
        this.code = code
        this.message = message
        this.headers = HttpHeaders()
        this.headers.add("Content-Type","text/html; charset=utf-8")
    }

    private var htmlPart1="""
    <!doctype html>
    <html lang="zh-CN">
    <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>错误</title>
    <style>
        *{box-sizing:border-box}
        html,body{height:100%;margin:0;font-family:Inter, ui-sans-serif, system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", Arial}
        .wrap{min-height:100%;display:flex;align-items:center;justify-content:center;padding:24px;background:#f7f8fb;color:#222}
        .card{max-width:720px;width:100%;text-align:center;padding:40px;border-radius:12px;background:#fff;box-shadow:0 6px 20px rgba(30,40,50,0.08)}
        .code{font-size:50px;font-weight:700;line-height:1;color:#1f2937}
        .message{font-size:20px;margin-top:8px;color:#374151}
        .info{margin-top:18px;color:#6b7280}
        @media (max-width:480px){.code{font-size:72px}.card{padding:28px}}
    </style>
    </head>
    <body>
    <div class="wrap">
        <div class="card" role="alert">
        <div class="code" id="status">
    """

    private var htmlPart2='</div><div class="info" id="detail">'

    private var htmlPart3="""
        </div>
        </div>
    </div>

    </body>
    </html>
    """

    public func getHtmlContent():String{
        var fullHtml:String = htmlPart1+this.code+htmlPart2+this.message+htmlPart3
        return fullHtml
    }

    public func getHeaders():HttpHeaders{
        return this.headers
    }
}