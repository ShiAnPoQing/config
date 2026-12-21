--- @alias my.option.Scope "global"|"buf"|"win"|"tab"

--- @class my.option.Spec
--- @field scope my.option.Scope[]
--- @field type string
--- @field values? any[]
--- @field default any
--- @field on_set? fun(a, b, c, d)
--- @field on_get? fun(a, b, c, d)
--- @field desc? string
--- @field immutable? boolean

--- @class my.option.set.Opts
--- @field buf? integer
--- @field win? integer
--- @field tab? integer
--- @field scope? "global"|"local"

--- @class my.option.get.Opts
--- @field buf? integer
--- @field win? integer
--- @field scope? "global"|"local"
