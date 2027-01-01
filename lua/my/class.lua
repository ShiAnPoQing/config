--- @return boolean
local function is_subclass(class1, class2)
  local static = getmetatable(class1.static).__index

  while static do
    if static == class2.static then
      return true
    end
    local mt = getmetatable(static)
    static = mt and mt.__index
  end

  return false
end

--- @return boolean
local function is_instance(instance, class)
  local prototype = getmetatable(instance).__index

  while prototype do
    if prototype == class.__prototype__ then
      return true
    end
    local mt = getmetatable(prototype)
    prototype = mt and mt.__index
  end

  return false
end

local create_class

--- @param name string
local function extend(base, name)
  return create_class(name, base)
end

--- @param name string
function create_class(name, base)
  local class = {
    name = name,
    __prototype__ = setmetatable({ is_instance_of = is_instance }, { __index = base and base.__prototype__ or {} }),
    static = setmetatable({
      is_subclass_of = is_subclass,
      extend = extend,
    }, { __index = base and base.static or {} }),
  }

  local super_mt = base
      and {
        __index = function(self, _k)
          local value = base.__prototype__[_k]
          if type(value) == "function" then
            return function(_, ...)
              return value(self.__instance__, ...)
            end
          end
          return value
        end,
        __call = function(self, ...)
          local init = rawget(base.__prototype__, "init")
          if type(init) == "function" then
            init(self.__instance__, ...)
          end
        end,
      }
    or nil

  setmetatable(class, {
    __index = class.static,
    __newindex = function(_, k, v)
      class.__prototype__[k] = v
    end,
    __call = function(_, ...)
      local instance = {}
      setmetatable(instance, { __index = class.__prototype__ })
      if super_mt then
        instance.super = setmetatable({ __instance__ = instance }, super_mt)
      end
      local init = rawget(class.__prototype__, "init")
      if type(init) == "function" then
        init(instance, ...)
      end
      return instance
    end,
  })
  return class
end

--- @class my.Class<T>
--- @field name string
--- @field is_subclass_of fun(self: T, class2): boolean
--- @field extend fun(self: T, name: string): T
--- @overload fun(...): my.Instance|T

--- @class my.Instance<T>
--- @field super T
--- @field is_instance_of fun(self: my.Instance<T>, class): boolean

--- @alias my.class fun(name: string): my.Class<string>

---@generic T
---@param name T
---@return my.Class<T>
return function(name)
  return create_class(name)
end
