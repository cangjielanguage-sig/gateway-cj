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

 
package gateway_cj.framework.log

import stdx.log.Logger as SysLogger
import stdx.log.getGlobalLogger

/**
日志集中处理
*/
public open class Logger{
    private static let logger:SysLogger = getGlobalLogger()
    private static let ins:Logger = Logger()
    private static const prefix:String="gateway_cj :"

    private init(){

    }
    public static func getLogger():Logger{
        return ins
    }

    public func debug(message:String):Unit{
        logger.debug(prefix+message)
    }

    public func info(message:String):Unit{
        logger.info(prefix+message)
    }

    public func error(message:String):Unit{
        logger.error(prefix+message)
    }
    
    public func warn(message:String):Unit{
        logger.warn(prefix+message)
    }
}