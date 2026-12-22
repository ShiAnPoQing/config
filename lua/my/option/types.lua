--- @alias my.option.Scope "global"|"buf"|"win"|"tab"

--- @class my.option.Spec
--- @field scope my.option.Scope[]
--- @field type string
--- @field values? any[]
--- @field default any
--- @field on_set? fun(name: string, value: any, ctx: table)
--- @field on_get? fun(name: string, value: any, ctx: table)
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
