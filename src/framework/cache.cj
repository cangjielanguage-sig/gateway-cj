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
import std.time.*
import std.core.*
import gateway_cj.framework.log.*


public class Cache<T> {
    private static let logger:Logger = Logger.getLogger()
    
    private var _ttl: Duration = Duration.minute*30
    private let _map: Map<String, CacheEntity<T>> = HashMap<String, CacheEntity<T>>()

    public mut prop ttl: Duration {
        get() {
            return _ttl
        }
        set(value) {
            this._ttl = value
        }
    }

    public func put(key: String, value: T) {
        var now: DateTime = DateTime.now()

        if (_map.contains(key)) {
            var cachedEntity = _map.get(key).getOrThrow()
            cachedEntity.refreshTime = now
            cachedEntity._entity = Some(value)
        } else {
            var cachedEntity = CacheEntity<T>()
            cachedEntity.creationTime = now
            cachedEntity.refreshTime = now
            cachedEntity.entity = Some(value)
            _map.add(key, cachedEntity)
        }
    }

    public func get(key: String): Option<T> {
        var now: DateTime = DateTime.now()

        if (_map.contains(key)) {
            var cachedEntity = _map.get(key).getOrThrow()
            var refreshTime = cachedEntity.refreshTime
            var exptime =refreshTime + ttl   //过期时间
            
            if(now < exptime){
                return cachedEntity.entity.getOrThrow()
            }else{
                _map.remove(key)
                return Option<T>.None
            }
        } else {
            return Option<T>.None
        }
    }

    private func clearExpiredean():Unit{

    }

    public func printDatetime(dateTime:DateTime):Unit{
        let pattern = "yyyy/MM/dd HH:mm:ssSSS"
        var dt =dateTime.format(pattern)
        logger.info(dt)
    }
}

class CacheEntity<T> {
    private var _creationTime: DateTime = DateTime.now()
    public var _refreshTime: DateTime = DateTime.now()
    public var _entity: Option<T> = Option<T>.None

    public mut prop creationTime: DateTime {
        get() {
            return _creationTime
        }
        set(value) {
            this._creationTime = value
        }
    }

    public mut prop refreshTime: DateTime {
        get() {
            return _refreshTime
        }
        set(value) {
            this._refreshTime = value
        }
    }
    public mut prop entity: Option<T> {
        get() {
            return _entity
        }
        set(value) {
            this._entity = value
        }
    }
}
